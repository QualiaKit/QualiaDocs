"""Generate self-contained HTML pages from the Swift inventory and integration guides."""

import argparse
import json
import re
import shutil
import subprocess
from collections import defaultdict
from html import escape, unescape
from pathlib import Path

from project import PACKAGE, SITE, package_revision
from reference import REPO, export_reference, extra_summary, load_reference

OUTPUT = SITE / "dist"
VERSION = "4.0.0-rc.1"
REVISION = package_revision()
SOURCE = f"{REPO}/blob/{REVISION}"
ARCHIVE = f"{REPO}/archive/{REVISION}.zip"
PREVIEW = False
COPY = '<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.7" viewBox="0 0 24 24" aria-hidden="true"><rect x="8" y="8" width="13" height="13" rx="3"/><path d="M5 16H4q-1 0-1-2V5q0-2 2-2h9q2 0 2 2v1"/></svg>'
NAV = {
    "guides/quick-start": "Guides",
    "api": "API reference",
    "examples": "Examples",
    "releases": "Releases",
}
GUIDES = {
    "Essentials": {
        "quick-start": "Quick start",
        "installation": "Installation",
        "sentiment": "Scores and pulses",
        "swiftui": "SwiftUI and UIKit",
    },
    "Build a session": {
        "sessions": "Session lifecycle",
        "context": "Language and context",
        "analyzers": "Custom analyzers",
        "policies": "Reaction policies",
        "narrative": "Narrative haptics",
        "core-ml": "Core ML and BERT",
    },
    "Ship your app": {
        "testing": "Testing and diagnostics",
        "accessibility": "Privacy and accessibility",
        "errors": "Troubleshooting",
        "migration": "Migration",
    },
}
EXAMPLES = {"Sample apps": {
    "signal": "Signal", "postmark": "Postmark", "qualia-example": "QualiaExample",
}}
MODULES = {
    "QualiaKit": "Text feedback, SwiftUI, sessions and haptics",
    "QualiaCoreML": "Adapters for your own Core ML models",
    "QualiaTesting": "Fixtures, recording renderers and a test clock",
    "Qualia": "Legacy sentiment and haptics",
    "QualiaBert": "Legacy BERT tokenizer and provider",
}
SEARCH = []


def template(file):
    return (SITE / "content" / f"{file}.html").read_text().strip()


def plain(html):
    return " ".join(unescape(re.sub(r"<[^>]+>", " ", expand(html))).split())


def expand(html):
    if "@covers" in html:
        html = html.replace("@covers", template("covers"))
    html = html.replace("@checkout", '<a href="@archive">Download the package</a> and unzip it.')
    html = html.replace("@archive", ARCHIVE)
    if PREVIEW:
        html = re.sub(r'@example/([^"]+\.swift)"', r'@rootcode/\1/"', html)
    else:
        html = html.replace("@example", SOURCE + "/Examples")
    return (html.replace("@source", SOURCE).replace("@repo", REPO)
            .replace("@requirement", "Commit")
            .replace("@pin", REVISION)
            .replace("@version", VERSION).replace("@copyicon", COPY))


def page(path, title, body, category="", description=""):
    nav = "".join(
        f'<a href="@root{route}/"'
        + (' aria-current="page"' if path.split("/")[0] == route.split("/")[0] else "")
        + f'>{name}</a>' for route, name in NAV.items()
    )
    if category:
        SEARCH.append([title, category, path + "/", plain(body)[:3200]])
    html = template("layout").replace("@title", escape(title)).replace("@nav", nav)
    modules = "".join(f'<a href="@rootapi/#{name}">{name}</a>' for name in MODULES)
    html = html.replace("@moduleLinks", modules)
    html = html.replace("@pageClass", "docs" if path else "home")
    html = html.replace("@description", escape(description or plain(body)[:155]))
    html = expand(html.replace("@body", body))
    html = html.replace("@root", "../" * len(Path(path).parts) or "./")
    folder = OUTPUT / path
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "index.html").write_text(html + "\n")


def code(text, label="Swift", *, example=False):
    marker = " data-example" if example else ""
    tokens = r'("[^"\n]*"|\b(?:try|catch|do|let|var|private|public|func|struct|class|enum|throws|throw|init|if|else|guard|return|in|import|some|case|static|async|await|true|false|nil|actor|typealias|protocol|extension)\b|\b[A-Z]\w*\b)'
    chunks = re.split(tokens, text.strip())
    for i, chunk in enumerate(chunks):
        value = escape(chunk, quote=False)
        if i % 2:
            role = "str" if chunk.startswith('"') else "type" if chunk[0].isupper() else "keyword"
            value = f'<span class="{role}">{value}</span>'
        chunks[i] = value
    return (f'<div class="snippet"><div>{label}<button class="copy">@copyicon<span>Copy</span></button></div>'
            f'<pre tabindex="0"{marker}><code>{"".join(chunks)}</code></pre></div>')


def snippet(name):
    if name == "Package":
        return code(f'.package(url: "{REPO}.git", revision: "{REVISION}")', "Package.swift")
    if name == "URL":
        return code(REPO + ".git", "Package URL")
    source = PACKAGE / "Tests/Consumer/Tests/ConsumerTests" / f"{name}.swift"
    swift = source.read_text().split("// snippet:end", 1)[0]
    swift = re.sub(r"^\s*//.*$", "", swift, flags=re.MULTILINE)
    return code(swift, source.name)


def breakable_name(name):
    return re.sub(r"(?<=[a-z.])(?=[A-Z])", "<wbr>", escape(name))


def sidebar(group, sections, current):
    nav = []
    for section, entries in sections.items():
        nav.append(f"<h3>{section}</h3>")
        for slug, title in entries.items():
            active = ' aria-current="page"' if current == slug else ""
            label = breakable_name(title)
            nav.append(f'<a href="@root{group}/{slug}/"{active}>{label}</a>')
    label = "API" if group == "api" else group
    return f'<aside><details open><summary>Browse {label}</summary><nav aria-label="{label}">{"".join(nav)}</nav></details></aside>'


def article(group, sections, slug, title, section):
    content = re.sub(r"@snippet\((\w+)\)", lambda match: snippet(match[1]), template(slug))
    if PREVIEW and slug in {"quick-start", "installation", "migration"}:
        content = template("preview") + content
    anchors = re.findall(r'<h2 id="([^"]+)">(.+?)</h2>', content)
    outline = "".join(f'<a href="#{key}">{text}</a>' for key, text in anchors)
    trail = f'<div class="trail">{group.title()} / {section}</div>'
    navigation = ""
    if group == "guides":
        guides = [(route, label) for entries in sections.values() for route, label in entries.items()]
        position = guides.index((slug, title))
        links = []
        for offset, direction in [(-1, "Previous"), (1, "Next")]:
            if 0 <= position + offset < len(guides):
                route, label = guides[position + offset]
                links.append(f'<a href="@rootguides/{route}/" class="{direction.lower()}">'
                             f'<small>{direction}</small>{label}</a>')
        navigation = '<nav class="adjacent" aria-label="More guides">' + "".join(links) + '</nav>'
    body = f'<article>{trail}<h1>{title}</h1>{content}{navigation}</article>'
    description = plain(content.split("</p>")[0])
    SEARCH.append([title, group.title(), f"{group}/{slug}/", plain(content)])
    page(f"{group}/{slug}", title,
         f'<div class="reader">{sidebar(group, sections, slug)}{body}'
         f'<nav class="outline-nav" aria-label="On this page"><h3>On this page</h3>{outline}</nav></div>',
         description=description)


def summary(text):
    return "".join("<p>" + re.sub(r"`([^`]+)`", r"<code>\1</code>", escape(line)) + "</p>"
                   for line in text.split("\n\n") if line)


def swift_details(symbol):
    return ('<details class="declaration"><summary>Swift declaration</summary><div>'
            + code(symbol["declaration"]) + summary(extra_summary(symbol)) + '</div></details>')


def example_notes(example):
    notes = summary(example["outcome"])
    if "fixture" in example:
        notes += f'<p><a href="{example["fixture"]}">Open test fixture on GitHub ↗</a></p>'
    return notes


def inline_example(example):
    return ('<details class="inline-example"><summary>Example</summary><div>'
            + code(example["swift"], escape(example["title"]), example=True)
            + example_notes(example) + '</div></details>')


def source_link(symbol):
    return f'<a class="source" href="{symbol["source"]}">View source</a>'


def reference(symbol, catalog, siblings):
    name, module = symbol["name"], symbol["module"]
    route = f"api/{module}/{name}/"
    examples = [catalog[key] for key in symbol["examples"]]
    keywords = " ".join(example["title"] + " " + example["outcome"] for example in examples)
    SEARCH.append([name, module, route, " ".join([symbol["usage"], symbol["summary"], f"{module}.{name}", keywords])])
    body = [f'<div class="trail"><a href="@rootapi/">API reference</a> / '
            f'<a href="@rootapi/#{module}">{module}</a> / {symbol["kind"]}</div>',
            f'<h1>{breakable_name(name)}</h1>', summary(symbol["usage"]),
            f'<nav class="reference-links" aria-label="Reference formats">{source_link(symbol)}'
            '<a href="index.md">Markdown</a><a href="@rootapi/reference.json">All APIs in JSON</a></nav>',
            swift_details(symbol)]
    outline = []
    for key in symbol["examples"]:
        anchor = f"example-{key}"
        example = catalog[key]
        title = escape(example["title"])
        outline.append(f'<a href="#{anchor}">{title}</a>')
        body.append(f'<h2 id="{anchor}">{title}</h2>')
        body.append(example_notes(example))
        body.append(code(example["swift"], "Swift example", example=True))

    grouped = defaultdict(list)
    for member in symbol["members"].values():
        grouped[member["kind"]].append(member)
    headings = {"init": "Initializers", "case": "Cases", "property": "Properties", "method": "Methods"}
    for kind, members in grouped.items():
        label = headings[kind]
        body.append(f'<h2 id="{kind}">{label}</h2>')
        outline.append(f'<a href="#{kind}">{label}</a>')
        for member in members:
            key = member["url"].split("#")[-1]
            title = member["name"]
            example = catalog[member["example"]]
            SEARCH.append([f"{name}.{title}", module, route + "#" + key,
                           f"{module}.{name}.{title} " + member["usage"] + " " + extra_summary(member)])
            body.append(f'<section class="member" id="{key}"><h3><a href="#{key}">{breakable_name(title)}</a></h3>'
                        + summary(member["usage"]) + '<div class="member-tools">'
                        + swift_details(member) + inline_example(example)
                        + source_link(member) + "</div></section>")
    links = f'<nav class="outline-nav" aria-label="On this page"><h3>On this page</h3>{"".join(outline)}</nav>'
    nav = sidebar("api", {module: {module + "/" + s: s for s in siblings}}, f"{module}/{name}")
    page(route, name, f'<div class="reader">{nav}<article class="reference">{"".join(body)}</article>{links}</div>',
         description=symbol["usage"].replace("`", "")[:155])


def api():
    data = load_reference(REVISION)
    symbols = data["symbols"].values()
    modules = "".join(f'<a href="#{module}">{module}</a>' for module in MODULES)
    index = ['<div class="listing catalog"><h1>API reference</h1>',
             '<p>Find the Swift API for a task, try an example, or look up a type or member.</p>',
             '<div class="catalog-tools"><button class="outline" id="browse-search">Search all symbols</button>'
             '<a href="@rootllms.txt">Index for agents</a><a href="reference.json">Full reference in JSON</a></div>',
             '<nav class="tasks" aria-label="Common tasks">']
    for label, module, name in [
        ("Score a message", "QualiaKit", "AppleSentimentAnalyzer"),
        ("Add feedback in SwiftUI", "QualiaKit", "View"),
        ("Play a heartbeat", "QualiaKit", "HeartbeatPatternFactory"),
        ("Build a reading session", "QualiaKit", "QualiaSession"),
        ("Diagnose model loading", "QualiaCoreML", "CoreMLRuntimeError"),
        ("Test without a device", "QualiaTesting", "QualiaSessionHarness"),
    ]:
        index.append(f'<a href="@rootapi/{module}/{name}/">{label} <span aria-hidden="true">→</span></a>')
    index.append(f'</nav><nav class="modules" aria-label="Products">{modules}</nav>')
    for module, description in MODULES.items():
        entries = [item for item in symbols if item["module"] == module]
        names = [entry["name"] for entry in entries]
        index.append(f'<section id="{module}"><h2>{module}</h2><p>{description}</p><div class="symbols">')
        for entry in entries:
            reference(entry, data["examples"], names)
            name = entry["name"]
            index.append(f'<a href="@rootapi/{module}/{name}/">{breakable_name(name)}</a>')
        index.append("</div></section>")
    page("api", "API reference", "".join(index) + "</div>")
    export_reference(OUTPUT, data)


def preview_package():
    subprocess.run([
        "git", "archive", "--format=zip", "--prefix=QualiaKit/",
        "--output", OUTPUT / "QualiaKit.zip", REVISION,
        "Package.swift", "Sources", "Packages", "Examples", "Tests", "Models",
        "LICENSE", "README.md", "CHANGELOG.md", "QualiaKeywords.plist",
        "CONTRIBUTING.md", "SUPPORT.md", "SECURITY.md", "CODE_OF_CONDUCT.md", "GOVERNANCE.md",
    ], cwd=PACKAGE, check=True)
    for source in (PACKAGE / "Examples").glob("*/*/*.swift"):
        page(f'code/{source.relative_to(PACKAGE / "Examples")}', source.name,
             f'<div class="listing"><h1>{source.name}</h1>{code(source.read_text())}</div>')


def build():
    SEARCH.clear()
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    shutil.copytree(SITE / "assets", OUTPUT / "assets")
    if PREVIEW:
        preview_package()
    page("", "Developer documentation", template("home"),
         description="Add haptic feedback to Swift apps with QualiaKit. Get started with Swift Package Manager, integration guides and the API reference.")
    for group, sections in [("guides", GUIDES), ("examples", EXAMPLES)]:
        for section, entries in sections.items():
            for slug, title in entries.items():
                article(group, sections, slug, title, section)
    page("examples", "Sample apps", template("examples"), "Examples")
    page("releases", "Releases", template("releases"), "Releases")
    api()
    (OUTPUT / "search.json").write_text(json.dumps(SEARCH, ensure_ascii=False))
    print(f"Built {len(list(OUTPUT.rglob('index.html')))} pages and {len(SEARCH)} search entries")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", action="store_true", help="Bundle the package and Swift examples for offline use")
    PREVIEW = parser.parse_args().preview
    if PREVIEW:
        ARCHIVE = "@rootQualiaKit.zip"
    build()
