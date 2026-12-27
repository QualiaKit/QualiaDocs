"""Combine the public Swift inventory and editorial guidance for every output format."""

import json
import re
from collections import Counter
from pathlib import Path
from textwrap import dedent

from project import SITE

BASE = "https://qualiakit.github.io/QualiaDocs/"
REPO = "https://github.com/QualiaKit/QualiaKit"
FIXTURES = "Packages/QualiaCoreML/Tests/QualiaCoreMLTests/Resources"
DATA = SITE / "data"


def read_json(path):
    return json.loads(path.read_text())


def require_keys(entries, expected, label):
    missing = set(expected) - entries.keys()
    stale = entries.keys() - set(expected)
    if missing or stale:
        raise SystemExit(f"{label} mismatch. Missing {sorted(missing)}, stale {sorted(stale)}")


def visible_swift(path):
    lines = []
    hidden = False
    marked = False
    for number, line in enumerate(path.read_text().splitlines(), 1):
        marker = line.strip()
        if marker in {"// snippet.hide", "// snippet.show"}:
            hide = marker == "// snippet.hide"
            if hidden == hide:
                raise SystemExit(f"{path}:{number}: unexpected {marker}")
            marked = True
            hidden = hide
        elif marker.startswith("// snippet."):
            raise SystemExit(f"{path}:{number}: unknown visibility marker")
        elif not hidden:
            lines.append(line)

    if hidden or not marked:
        raise SystemExit(f"{path}: expected paired // snippet.hide and // snippet.show markers")
    swift = dedent("\n".join(lines)).strip()
    if not swift or len(swift.splitlines()) > 22:
        raise SystemExit(f"{path}: expected 1–22 visible Swift lines")
    if re.search(r"^(?:import |@MainActor\b|func )", swift, re.MULTILINE):
        raise SystemExit(f"{path}: hide imports, actor annotations and wrapper functions")
    if sum(line.lstrip().startswith("//") for line in swift.splitlines()) > 3:
        raise SystemExit(f"{path}: keep at most three comments in the example")
    return swift


def examples(revision):
    catalog = read_json(DATA / "examples.json")
    folder = SITE / "snippets"
    require_keys(catalog, [p.stem for p in folder.glob("*.swift")], "Swift example files")
    for name, item in catalog.items():
        item["swift"] = visible_swift(folder / f"{name}.swift")
        item["source"] = f"https://github.com/QualiaKit/QualiaDocs/blob/main/snippets/{name}.swift"
        if not all(item[field].strip() for field in ("title", "outcome", "swift")):
            raise SystemExit(f"Incomplete example {name}")
        if "fixture" in item:
            item["fixture"] = f'{REPO}/tree/{revision}/{FIXTURES}/{item["fixture"]}'
    return catalog


def documented(symbol, usage, url, revision, description):
    if not usage.strip():
        raise SystemExit(f"Empty guidance at {url}")
    return {
        "name": symbol["name"], "kind": symbol["kind"],
        "usage": usage, "summary": symbol["summary"] or description or usage, "declaration": symbol["declaration"],
        "url": url, "source": f'{REPO}/blob/{revision}/{symbol["path"]}#L{symbol["line"]}',
    }


def load_reference(revision):
    inventory = read_json(DATA / "api.json")
    descriptions = read_json(DATA / "descriptions.json")
    notes = {p.stem: read_json(p) for p in (DATA / "guidance").glob("*.json")}
    require_keys(notes, [t["module"] for t in inventory], "Modules")
    for module, content in notes.items():
        require_keys(content, [t["name"] for t in inventory if t["module"] == module], module)

    snippets = examples(revision)
    used = set()
    symbols = {}
    for entry in inventory:
        module, name = entry["module"], entry["name"]
        identifier = f"{module}.{name}"
        note = notes[module][name]
        names = [m["name"] for m in entry["members"]]
        require_keys(note["members"], names, identifier)
        if len(set(names)) != len(names):
            raise SystemExit(f"Ambiguous member names in {identifier}")
        selected = note["examples"]
        if not selected or len(set(selected)) != len(selected) or set(selected) - snippets.keys():
            raise SystemExit(f"Missing, duplicate or unknown example for {identifier}")
        if len(selected) > 1:
            labels = {snippets[key].get("tab", "").strip() for key in selected}
            if "" in labels or len(labels) != len(selected):
                raise SystemExit(f"Missing or duplicate example label for {identifier}")
        overrides = note.get("memberExamples", {})
        if overrides.keys() - set(names) or set(overrides.values()) - set(selected):
            raise SystemExit(f"Unknown member or example shortcut for {identifier}")
        used.update(selected)
        url = f"{BASE}api/{module}/{name}/"
        symbol = documented(entry, note["use"], url, revision, descriptions.get(identifier))
        symbol.update(module=module, markdown=url + "index.md", examples=selected, members={})
        counts = Counter()
        for member in entry["members"]:
            title, kind = member["name"], member["kind"]
            target = f"{url}#{kind}-{counts[kind]}"
            counts[kind] += 1
            item = documented(member, note["members"][title], target, revision,
                              descriptions.get(f"{identifier}#{title}"))
            item["example"] = overrides.get(title, selected[0])
            symbol["members"][title] = item
        symbols[identifier] = symbol
    require_keys(snippets, used, "Examples used by the reference")
    return {"schemaVersion": 1, "revision": revision, "symbols": symbols, "examples": snippets}


def extra_summary(symbol):
    return symbol["summary"] if symbol["summary"] != symbol["usage"] else ""


def declaration(symbol):
    return [extra_summary(symbol), f'```swift\n{symbol["declaration"]}\n```', f'[Source]({symbol["source"]})']


def markdown(symbol, catalog, revision):
    parts = [
        f'# {symbol["module"]}.{symbol["name"]}',
        f'[API reference]({symbol["url"]}) · QualiaKit revision `{revision}`',
        symbol["usage"], *declaration(symbol),
    ]
    for name in symbol["examples"]:
        example = catalog[name]
        parts += [f'## {example["title"]}', example["outcome"]]
        if "fixture" in example:
            parts.append(f'[Test fixture]({example["fixture"]})')
        parts.append(f'```swift\n{example["swift"]}\n```')
    for member in symbol["members"].values():
        parts += [f'## [`{member["name"]}`]({member["url"]})', member["usage"], *declaration(member)]
    return "\n\n".join(part for part in parts if part) + "\n"


def export_reference(output: Path, data):
    revision = data["revision"]
    index = [
        "# QualiaKit", "",
        f"> Swift API reference for package revision {revision}.",
        "> QualiaKit is the current API. Qualia and QualiaBert are legacy modules.", "",
        f"- [Quick start]({BASE}guides/quick-start/)",
        f"- [Full API as JSON]({BASE}api/reference.json)",
        "  Look up symbols by Module.Type, members by Swift name, and examples by ID.", "",
    ]
    current = None
    for symbol in data["symbols"].values():
        if current != symbol["module"]:
            current = symbol["module"]
            index.extend(["", f"## {current}", ""])
        index.append(f'- [{current}.{symbol["name"]}]({symbol["markdown"]}) — {symbol["usage"]}')
        path = output / "api" / current / symbol["name"] / "index.md"
        path.write_text(markdown(symbol, data["examples"], revision))
    (output / "llms.txt").write_text("\n".join(index) + "\n")
    (output / "api/reference.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
