"""Verify an already built documentation site without contacting GitHub."""

import argparse
import json
import posixpath
import re
import subprocess
from collections import Counter
from functools import lru_cache
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
from zipfile import ZipFile

from project import ARCHIVED, PACKAGE, SITE, package_revision
from reference import BASE, load_reference

ARCHIVED_REVISION = package_revision(ARCHIVED)
QUICK_START = PACKAGE / "Tests/Consumer/Tests/ConsumerTests/SentimentPreview.swift"
PLACEHOLDER = re.compile(
    r"@(?:root|source|repo|version|requirement|pin|snippet|title|nav|description|body|pageClass|copyicon|covers|sampleSource|archive|samples)"
)
CSS_URL = re.compile(r"""url\(\s*['"]?([^'")]+)['"]?\s*\)""")


class Page(HTMLParser):
    def __init__(self, path, html):
        super().__init__()
        self.path = path
        self.ids = set()
        self.links = set()
        self.targets = set()
        self.snippets = []
        self.examples = []
        self.member = None
        self.markdown = None
        self.pre = None
        self.content = []
        self.feed(html)
        self.close()

    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key == "id":
                if value in self.ids:
                    raise SystemExit(f"{self.path} contains duplicate ID {value!r}")
                self.ids.add(value)
            elif key == "aria-controls":
                self.links.update("#" + target for target in value.split())
            elif key in {"href", "src", "poster"}:
                if not value:
                    raise SystemExit(f"{self.path} contains an empty {key} attribute")
                self.links.add(value)
            elif key == "srcset" and not value.startswith("data:"):
                self.links.update(item.split()[0] for item in value.split(",") if item.strip())
            elif key == "style":
                self.links.update(CSS_URL.findall(value))
        attributes = dict(attrs)
        if tag == "button" and "data-copy" in attributes:
            self.markdown = attributes["data-copy"]
        if tag == "section" and attributes.get("class") == "member":
            self.member = attributes["id"]
        if tag == "pre":
            if self.member and "data-example" in attributes:
                raise SystemExit(f"Unexpected member example in {self.path} at {self.member}")
            self.pre = self.examples if "data-example" in attributes else self.snippets
            self.pre.append("")

    def handle_data(self, data):
        if self.pre is not None:
            self.pre[-1] += data
        else:
            self.content.append(data)

    def handle_endtag(self, tag):
        if tag == "section":
            self.member = None
        if tag == "pre":
            self.pre = None


def check_link(source, link, pages, files):
    url = urlsplit(link)
    if url.scheme or url.netloc:
        if source == "search.json":
            raise SystemExit(f"Search destination {link} must be local")
        if url.netloc == "github.com":
            asset = re.fullmatch(r"/QualiaKit/QualiaKit/(?:blob|tree)/([^/]+)/(.+)", unquote(url.path))
            if asset:
                package = ARCHIVED if asset[1] == ARCHIVED_REVISION else PACKAGE
                if not (package / asset[2]).exists():
                    raise SystemExit(f"{source} links to missing repository path {asset[2]}")
        return
    target = source
    if url.path:
        target = posixpath.normpath(posixpath.join(posixpath.dirname(source), unquote(url.path)))
        if target not in files:
            target = posixpath.normpath(posixpath.join(target, "index.html"))
    if target not in files or (source == "search.json" and target not in pages):
        raise SystemExit(f"{source} links to missing page or asset {link}")
    if url.fragment and target in pages and unquote(url.fragment) not in pages[target].ids:
        raise SystemExit(f"{source} links to missing anchor {link}")
    return target


@lru_cache(maxsize=None)
def source_lines(path):
    return (PACKAGE / path).read_text().splitlines()


def check_declarations(page, entry):
    symbols = [entry, *entry["members"]]
    if Counter(page.snippets) != Counter(symbol["declaration"] for symbol in symbols):
        raise SystemExit(f"Rendered declarations differ from api.json in {page.path}")
    for symbol in symbols:
        path, line = symbol["path"], symbol["line"]
        suffix = f"/{path}#L{line}"
        if not any(link.endswith(suffix) for link in page.links):
            raise SystemExit(f"{page.path} has no source link ending in {suffix}")
        lines = source_lines(path)
        identifier = symbol["name"].split("(")[0].split(".")[-1]
        if not 1 <= line <= len(lines) or identifier not in lines[line - 1]:
            raise SystemExit(f"Source link for {identifier} at {suffix} is stale. Regenerate api.json.")


def check_guidance(directory, page, symbol, catalog, agent_index, search_text):
    route = page.path.removesuffix("index.html")
    if symbol["url"] != BASE + route or symbol["markdown"] != BASE + route + "index.md" or symbol["markdown"] not in agent_index:
        raise SystemExit(f"Missing canonical destination in the agent index for {route}")
    markdown = (directory / route / "index.md").read_text()
    if page.markdown != markdown:
        raise SystemExit(f"Copy for LLM differs from Markdown in {route}")
    examples = [catalog[name] for name in symbol["examples"]]
    for key in symbol["examples"]:
        if f"example-{key}" not in page.ids:
            raise SystemExit(f"Missing example anchor for {key} in {route}")
    if page.examples != [item["swift"] for item in examples]:
        raise SystemExit(f"Rendered examples differ from the Swift files in {route}")
    content = "".join(page.content)
    for item in examples:
        if markdown.count(item["swift"]) != 1 or item["outcome"] not in markdown:
            raise SystemExit(f"Missing Markdown example in {route}")
        if item["outcome"].replace("`", "") not in content:
            raise SystemExit(f"Missing example outcome in {route}")
    for item in [symbol, *symbol["members"].values()]:
        destination = item["url"].removeprefix(BASE)
        if item["usage"].replace("`", "") not in content or item["usage"] not in search_text.get(destination, ""):
            raise SystemExit(f"Missing HTML or search guidance for {destination}")
        for field in ("usage", "url", "source", "declaration"):
            if item[field] not in markdown:
                raise SystemExit(f"Missing {field} in Markdown for {destination}")


def check_reference(directory, pages, search, search_text):
    data = load_reference(package_revision())
    if data != json.loads((directory / "api/reference.json").read_text()):
        raise SystemExit("JSON reference differs from the pinned API and guidance")
    agent_index = (directory / "llms.txt").read_text()
    entries = json.loads((SITE / "data/api.json").read_text())
    descriptions = json.loads((SITE / "data/descriptions.json").read_text())
    index = pages["api/index.html"]
    required = {f'{e["module"]}.{e["name"]}' for e in entries if not e["summary"]}
    optional = {f'{e["module"]}.{e["name"]}#{m["name"]}' for e in entries for m in e["members"] if not m["summary"]}
    if required - descriptions.keys() or descriptions.keys() - required - optional:
        raise SystemExit("Supplemental descriptions must match the API entries with no Swift summary")
    expected = {}
    for entry in entries:
        module, name = entry["module"], entry["name"]
        route = f"api/{module}/{name}/"
        if route in expected or route + "index.html" not in pages:
            raise SystemExit(f"Duplicate or missing API page for {module}.{name}")
        if route + "index.html" not in index.targets:
            raise SystemExit(f"The API index omits {module}.{name}")
        if not (entry["summary"] or descriptions.get(f"{module}.{name}")):
            raise SystemExit(f"Missing description for {module}.{name}")
        page = pages[route + "index.html"]
        check_declarations(page, entry)
        check_guidance(directory, page, data["symbols"][f"{module}.{name}"],
                       data["examples"], agent_index, search_text)
        expected[route] = (name, module)
        counts = Counter()
        for member in entry["members"]:
            kind = member["kind"]
            expected[f"{route}#{kind}-{counts[kind]}"] = (f'{name}.{member["name"]}', module)
            counts[kind] += 1
    for route, label in expected.items():
        if search.get(route) != label:
            raise SystemExit(f"Missing or incorrect search entry for {label[0]} at {route}")
    if not expected or any(route.startswith("api/") and route not in expected for route in search):
        raise SystemExit("API search index and public declarations disagree")


def check_samples(directory, pages):
    download = "SampleApps.zip"
    if download not in pages["examples/index.html"].targets:
        raise SystemExit("The sample gallery must link to the project ZIP")
    with ZipFile(directory / download) as archive:
        if archive.comment != ARCHIVED_REVISION.encode():
            raise SystemExit("The sample ZIP must come from the pinned ArchivedSamples commit")
        # Match the entire library shipped to readers against the release behind the API pages.
        paths = ("Package.swift", "Sources/", "Packages/QualiaCoreML/Package.swift", "Packages/QualiaCoreML/Sources/")
        files = subprocess.check_output(["git", "ls-files", "-z", "--", *paths], cwd=PACKAGE, text=True)
        expected = set(files.rstrip("\0").split("\0"))
        bundled = {entry.filename.removeprefix("QualiaKit/") for entry in archive.infolist() if not entry.is_dir()}
        if {path for path in bundled if path.startswith(paths)} != expected:
            raise SystemExit("The sample ZIP and documented release have different package files")
        for path in sorted(expected):
            if archive.read(f"QualiaKit/{path}") != (PACKAGE / path).read_bytes():
                raise SystemExit(f"The bundled package differs from the documented release at {path}")
        apps = {"signal": "Signal", "postmark": "Postmark"}
        projects = {path for path in archive.namelist() if path.endswith(".xcodeproj/project.pbxproj")}
        if projects != {f"QualiaKit/Examples/{app}/{app}.xcodeproj/project.pbxproj" for app in apps.values()}:
            raise SystemExit("The sample ZIP must contain exactly the projects in the gallery")
        for slug, app in apps.items():
            page = pages[f"examples/{slug}/index.html"]
            if download not in page.targets or f"assets/{slug}.webp" not in page.targets:
                raise SystemExit(f"Missing download or screenshot on the {app} page")
            preview = archive.read(f"QualiaKit/Examples/Previews/{slug}.webp")
            if preview != (directory / "assets" / f"{slug}.webp").read_bytes():
                raise SystemExit(f"The {app} screenshot differs from the sample commit")


def check(directory):
    files = {path.relative_to(directory).as_posix() for path in directory.rglob("*")
             if path.is_file() and path.stat().st_size}
    if not {"index.html", "guides/quick-start/index.html", "api/index.html", "search.json"} <= files:
        raise SystemExit(f"Missing site output in {directory}. Run python3 tools/build.py first.")
    pages = {}
    for path in sorted(files):
        if path.endswith(".html"):
            html = (directory / path).read_text()
            unresolved = PLACEHOLDER.search(html)
            if unresolved:
                raise SystemExit(f"Unresolved template token {unresolved[0]} in {path}")
            pages[path] = Page(path, html)
    for path, page in pages.items():
        page.targets = {check_link(path, link, pages, files) for link in sorted(page.links)}
    for path in sorted(files):
        if path.endswith(".css"):
            for link in CSS_URL.findall((directory / path).read_text()):
                check_link(path, link, pages, files)

    search = {}
    search_text = {}
    index = (directory / "search.json").read_text()
    if PLACEHOLDER.search(index):
        raise SystemExit("Unresolved template token in search.json")
    for title, group, route, body in json.loads(index):
        search_text[route] = body
        check_link("search.json", route, pages, files)
        if route in search:
            raise SystemExit(f"Duplicate search destination {route}")
        search[route] = (title, group)
    for path in pages:
        if path.startswith(("guides/", "examples/", "releases/")):
            if path.removesuffix("index.html") not in search:
                raise SystemExit(f"No search result for {path}")
    check_reference(directory, pages, search, search_text)
    check_samples(directory, pages)
    if QUICK_START.read_text().strip() not in pages["guides/quick-start/index.html"].snippets:
        raise SystemExit(f"Quick start must contain the SwiftUI screen from {QUICK_START}")
    print(f"Verified {len(pages)} pages, {len(search)} search destinations, declarations, guidance, Swift examples, Markdown, JSON and Quick start")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, default=SITE / "dist")
    check(parser.parse_args().directory)
