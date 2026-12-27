"""Generate self-contained HTML pages from the Swift inventory and integration guides."""

import argparse
import json
import re
import shutil
import subprocess
from collections import defaultdict
from html import escape, unescape
from pathlib import Path

from project import ARCHIVED, PACKAGE, SITE, package_revision
from reference import REPO, export_reference, extra_summary, load_reference, markdown, read_json

OUTPUT = SITE / "dist"
VERSION = "5.0.0"
REVISION = package_revision()
SOURCE = f"{REPO}/blob/{REVISION}"
SAMPLE_REVISION = package_revision(ARCHIVED)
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
    html = html.replace("@samples", "@rootSampleApps.zip")
    if PREVIEW:
        html = html.replace("@archive", "@rootQualiaKit.zip")
        html = re.sub(r'@sampleSource/([^"]+\.swift)"', r'@rootcode/\1/"', html)
        html = re.sub(r'@example/([^"]+\.swift)"', r'@rootrelease-code/\1/"', html)
    else:
        html = html.replace("@sampleSource", f"{REPO}/blob/{SAMPLE_REVISION}/Examples")
        html = html.replace("@archive", f"{REPO}/archive/{REVISION}.zip")
        html = html.replace("@example", SOURCE + "/Examples")
    return (html.replace("@source", SOURCE).replace("@repo", REPO)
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
    html = html.replace("@pageClass", "docs" if path else "home")
    html = html.replace("@description", escape(description or plain(body)[:155]))
    html = expand(html.replace("@body", body))
    html = html.replace("@root", "../" * len(Path(path).parts) or "./")
    folder = OUTPUT / path
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "index.html").write_text(html + "\n")


def swift_line(line):
    indent = len(line) - len(line.lstrip()) + 2
    return f'<span class="swift-line" style="--indent:{indent}ch">{line}</span>'


def code(text, label="Swift", *, example=False):
    marker = " data-example" if example else ""
    tokens = r'("[^"\n]*"|\b(?:try|catch|do|let|var|private|public|func|struct|class|enum|switch|throws|throw|init|if|else|guard|return|in|import|some|case|static|async|await|true|false|nil|actor|typealias|protocol|extension)\b|\b[A-Z]\w*\b)'
    chunks = re.split(tokens, text.strip())
    for i, chunk in enumerate(chunks):
        value = escape(chunk, quote=False)
        if i % 2:
            role = "str" if chunk.startswith('"') else "type" if chunk[0].isupper() else "keyword"
            value = f'<span class="{role}">{value}</span>'
        chunks[i] = value
    highlighted = "".join(chunks)
    if label == "Package URL":
        highlighted = escape(text).replace("github.com/", "github.com/<wbr>")
        marker = ' class="package-url"'
    if example:
        label += f' <span>{len(text.strip().splitlines())} lines</span>'
        highlighted = "\n".join(swift_line(line) for line in highlighted.splitlines())
    return (f'<div class="snippet"><div>{label}<button class="copy">@copyicon<span>Copy</span></button></div>'
            f'<pre tabindex="0"{marker}><code>{highlighted}</code></pre></div>')


def snippet(name):
    if name == "Package":
        return code(f'.package(url: "{REPO}.git", from: "{VERSION}")', "Package.swift")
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


def source_link(symbol):
    return f'<a class="source" href="{symbol["source"]}">View source</a>'


def swift_details(symbol, *, member=False):
    label = "Swift declaration"
    if member:
        label += " for " + escape(symbol["name"])
    return (f'<details class="declaration"><summary title="{label}"><span>{label}</span></summary>'
            + code(symbol["declaration"]) + summary(extra_summary(symbol))
            + (source_link(symbol) if member else "") + '</details>')


def example_panel(keys, catalog):
    controls, panels = [], []
    for key in keys:
        example = catalog[key]
        anchor = f"example-{key}"
        if len(keys) > 1:
            controls.append(f'<button aria-controls="{anchor}">{escape(example["tab"])}</button>')
        notes = summary(example["outcome"])
        if "fixture" in example:
            notes += f'<p><a href="{example["fixture"]}">Open test fixture on GitHub ↗</a></p>'
        panels.append(f'<section id="{anchor}" class="workflow"><h2>{escape(example["title"])}</h2>'
                      + code(example["swift"], example=True)
                      + '<h3>Expected result</h3>' + notes + '</section>')
    switcher = ('<div class="workflows" role="group" aria-label="Swift examples" hidden>'
                + "".join(controls) + '</div>') if controls else ""
    label = "Swift examples" if controls else "Swift example"
    return (f'<details class="samples" open><summary>{label}</summary>'
            + switcher + "".join(panels) + '</details>')


def type_links(detail, types):
    def link(match):
        name = match[0]
        if name in types:
            return f'<a href="../{name}/">{breakable_name(name)}</a>'
        return breakable_name(name)

    return re.sub(r"\b[A-Z]\w*(?:\.[A-Z]\w*)*", link, escape(detail))


def member_heading(member, key, types):
    name = member["name"]
    declaration = member["declaration"]
    detail = ""
    if member["kind"] == "property":
        detail = declaration.partition(":")[2].split("{")[0].strip()
    elif member["kind"] == "case" and "(" in declaration:
        name = name.partition("(")[0]
        detail = declaration.partition("(")[2].removesuffix(")").strip()
    title = escape(name).replace(":", ":<wbr>") if ":" in name else breakable_name(name)
    metadata = f' <span>{type_links(detail, types)}</span>' if detail else ""
    return f'<h3><a href="#{key}">{title}</a>{metadata}</h3>'


def member_list(symbol, route, types):
    grouped = defaultdict(list)
    for member in symbol["members"].values():
        grouped[member["kind"]].append(member)
    headings = {"init": "Initializers", "case": "Cases", "property": "Properties", "method": "Methods"}
    rows = []
    for kind, members in grouped.items():
        rows.append(f'<h2 id="{kind}">{headings[kind]}</h2>')
        for member in members:
            key = member["url"].split("#")[-1]
            name = f'{symbol["name"]}.{member["name"]}'
            module = symbol["module"]
            SEARCH.append([name, module, route + "#" + key,
                           f"{module}.{name} " + member["usage"] + " " + extra_summary(member)])
            rows.append(f'<section class="member" id="{key}">' + member_heading(member, key, types)
                        + summary(member["usage"]) + swift_details(member, member=True) + '</section>')
    return '<div class="members">' + "".join(rows) + '</div>'


def api_sidebar(module, current, groups):
    nav = [f'<h3>{module}</h3>']
    for group, names in sorted(groups.items()):
        if len(groups) > 1:
            state = " open" if current in names else ""
            nav.append(f'<details{state}><summary>{group}</summary>')
        for name in names:
            active = ' aria-current="page"' if current == name else ""
            nav.append(f'<a href="@rootapi/{module}/{name}/"{active}>{breakable_name(name)}</a>')
        if len(groups) > 1:
            nav.append('</details>')
    return ('<aside><details open><summary>Browse API</summary><nav aria-label="Types in this module">'
            + "".join(nav) + '</nav></details></aside>')


def reference(symbol, catalog, groups):
    name, module = symbol["name"], symbol["module"]
    route = f"api/{module}/{name}/"
    examples = symbol["examples"]
    keywords = " ".join(catalog[key]["title"] + " " + catalog[key]["outcome"] for key in examples)
    SEARCH.append([name, module, route, " ".join([symbol["usage"], symbol["summary"], f"{module}.{name}", keywords])])
    document = escape(markdown(symbol, catalog, REVISION))
    compact = ('<button class="compact" role="switch" aria-checked="false" hidden>Compact mode</button>'
               if symbol["members"] else "")
    tools = (f'<div class="api-tools"><div class="trail"><a href="@rootapi/">API reference</a> / '
             f'<a href="@rootapi/#{module}">{module}</a></div>'
             '<nav aria-label="Reference formats">'
             f'<button class="copy" data-copy="{document}">@copyicon<span>Copy for LLM</span></button>'
             '<a href="index.md">Markdown</a><a href="@rootapi/reference.json">API JSON</a>'
             f'{compact}</nav></div>')
    intro = (f'<div class="api-intro"><h1>{breakable_name(name)}</h1>'
             + summary(symbol["usage"]) + '<div class="type-links">'
             + swift_details(symbol) + source_link(symbol) + '</div></div>')
    types = {item for names in groups.values() for item in names if item != name}
    body = (tools + '<div class="reference-grid">' + intro + example_panel(examples, catalog)
            + member_list(symbol, route, types) + '</div>')
    nav = api_sidebar(module, name, groups)
    page(route, name, f'<div class="api-reader">{nav}<article class="reference">{body}</article></div>',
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
    groups = defaultdict(lambda: defaultdict(list))
    topics = {"Analyzer": "Analysis", "Language": "Input", "Observation": "Signals",
              "Preparation": "Language and context", "Reaction": "Reaction policies",
              "Scene": "Scenes", "Session": "Sessions", "Qualia": "Core"}
    for entry in read_json(SITE / "data/api.json"):
        folder = Path(entry["path"]).parent.name
        topic = topics.get(folder, folder)
        groups[entry["module"]][topic].append(entry["name"])
    for module, description in MODULES.items():
        entries = [item for item in symbols if item["module"] == module]
        index.append(f'<section id="{module}"><h2>{module}</h2><p>{description}</p><div class="symbols">')
        for entry in entries:
            reference(entry, data["examples"], groups[module])
            name = entry["name"]
            index.append(f'<a href="@rootapi/{module}/{name}/">{breakable_name(name)}</a>')
        index.append("</div></section>")
    page("api", "API reference", "".join(index) + "</div>")
    export_reference(OUTPUT, data)


def archive(package, revision, filename, paths):
    subprocess.run([
        "git", "archive", "--format=zip", "--prefix=QualiaKit/",
        "--output", OUTPUT / filename, revision, *paths,
    ], cwd=package, check=True)


def preview_sources(package, route, apps):
    for app in apps:
        for source in (package / "Examples" / app).glob("*/*.swift"):
            page(f'{route}/{source.relative_to(package / "Examples")}', source.name,
                 f'<div class="listing"><h1>{source.name}</h1>{code(source.read_text())}</div>')


def build():
    SEARCH.clear()
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    shutil.copytree(SITE / "assets", OUTPUT / "assets")
    apps = EXAMPLES["Sample apps"].values()
    archive(ARCHIVED, SAMPLE_REVISION, "SampleApps.zip", [
        "Package.swift", "LICENSE", "Sources", "Packages/QualiaCoreML/Sources",
        "Packages/QualiaCoreML/Tests", "Tests/QualiaKitTests", "Examples/Package.swift",
        "Examples/README.md", "Examples/Previews", "Examples/Tests", *(f"Examples/{app}" for app in apps),
    ])
    if PREVIEW:
        archive(PACKAGE, REVISION, "QualiaKit.zip", [
            "Package.swift", "Sources", "Packages", "Tests", "Models", "LICENSE", "README.md",
            "CHANGELOG.md", "Tools", "CONTRIBUTING.md", "SUPPORT.md", "SECURITY.md",
            "CODE_OF_CONDUCT.md", "GOVERNANCE.md", "Examples/QualiaExample",
        ])
        preview_sources(PACKAGE, "release-code", ["QualiaExample"])
        preview_sources(ARCHIVED, "code", apps)
    page("", "Developer documentation", template("home"),
         description="Add haptic feedback to Swift apps with QualiaKit. Get started with Swift Package Manager, integration guides and the API reference.")
    for group, sections in [("guides", GUIDES), ("examples", EXAMPLES)]:
        for section, entries in sections.items():
            for slug, title in entries.items():
                article(group, sections, slug, title, section)
    page("examples", "Sample apps", template("examples"), "Examples",
         description="Browse Signal, Postmark and QualiaExample. Download the three SwiftUI apps with their artwork and the QualiaKit 4 package they use.")
    page("releases", "Releases", template("releases"), "Releases")
    api()
    (OUTPUT / "search.json").write_text(json.dumps(SEARCH, ensure_ascii=False))
    print(f"Built {len(list(OUTPUT.rglob('index.html')))} pages and {len(SEARCH)} search entries")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", action="store_true", help="Bundle the package and Swift examples for offline use")
    PREVIEW = parser.parse_args().preview
    build()
