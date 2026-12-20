"""Verify an already built documentation site without contacting GitHub."""

import argparse
import json
import posixpath
import re
from collections import Counter
from functools import lru_cache
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

from project import PACKAGE, SITE

QUICK_START = PACKAGE / "Tests/Consumer/Tests/ConsumerTests/SentimentPreview.swift"
PLACEHOLDER = re.compile(
    r"@(?:root|source|repo|version|requirement|pin|snippet|title|nav|description|body|pageClass|moduleLinks|copyicon|covers|checkout|example)"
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
        self.in_pre = False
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
        if tag == "pre":
            self.in_pre = True
            self.snippets.append("")

    def handle_data(self, data):
        if self.in_pre:
            self.snippets[-1] += data

    def handle_endtag(self, tag):
        if tag == "pre":
            self.in_pre = False


def check_link(source, link, pages, files):
    url = urlsplit(link)
    if url.scheme or url.netloc:
        if source == "search.json":
            raise SystemExit(f"Search destination {link} must be local")
        if url.netloc == "github.com":
            asset = re.fullmatch(r"/QualiaKit/QualiaKit/(?:blob|tree)/[^/]+/(.+)", unquote(url.path))
            if asset and not (PACKAGE / asset[1]).exists():
                raise SystemExit(f"{source} links to missing repository path {asset[1]}")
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


def check_reference(pages, search):
    entries = json.loads((SITE / "data/api.json").read_text())
    descriptions = json.loads((SITE / "data/descriptions.json").read_text())
    index = pages["api/index.html"]
    missing_descriptions = {entry["name"] for entry in entries if not entry["summary"]}
    if descriptions.keys() != missing_descriptions:
        raise SystemExit("Supplemental descriptions must match the API entries with no Swift summary")
    expected = {}
    for entry in entries:
        module, name = entry["module"], entry["name"]
        route = f"api/{module}/{name}/"
        if route in expected or route + "index.html" not in pages:
            raise SystemExit(f"Duplicate or missing API page for {module}.{name}")
        if route + "index.html" not in index.targets:
            raise SystemExit(f"The API index omits {module}.{name}")
        if not (entry["summary"] or descriptions.get(name)):
            raise SystemExit(f"Missing description for {module}.{name}")
        check_declarations(pages[route + "index.html"], entry)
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


def check(directory):
    files = {path.relative_to(directory).as_posix() for path in directory.rglob("*")
             if path.is_file() and path.stat().st_size}
    if not {"index.html", "guides/quick-start/index.html", "api/index.html", "search.json"} <= files:
        raise SystemExit(f"Missing site output in {directory}. Run python3 Website/tools/build.py first.")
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
    index = (directory / "search.json").read_text()
    if PLACEHOLDER.search(index):
        raise SystemExit("Unresolved template token in search.json")
    for title, group, route, _ in json.loads(index):
        check_link("search.json", route, pages, files)
        if route in search:
            raise SystemExit(f"Duplicate search destination {route}")
        search[route] = (title, group)
    for path in pages:
        if path.startswith(("guides/", "examples/", "releases/")):
            if path.removesuffix("index.html") not in search:
                raise SystemExit(f"No search result for {path}")
    check_reference(pages, search)
    if QUICK_START.read_text().strip() not in pages["guides/quick-start/index.html"].snippets:
        raise SystemExit(f"Quick start must contain the SwiftUI screen from {QUICK_START}")
    print(f"Verified {len(pages)} pages, {len(search)} search destinations, API declarations and Quick start")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, default=SITE / "dist")
    check(parser.parse_args().directory)
