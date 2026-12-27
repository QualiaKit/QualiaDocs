"""Rebuild the public API reference with the iOS SDK from the active Xcode."""

import argparse
import json
import subprocess
from functools import lru_cache
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import unquote, urlsplit

from project import PACKAGE, SITE

OUTPUT = SITE / "data/api.json"
MODULES = ("QualiaKit", "QualiaCoreML", "QualiaTesting", "Qualia", "QualiaBert")
TYPE_KINDS = {"struct", "class", "actor", "enum", "protocol", "typealias", "extension"}


def build_graphs(directory):
    sdk = subprocess.check_output(["xcrun", "--sdk", "iphoneos", "--show-sdk-path"], text=True).strip()
    subprocess.run([
        "swift", "build", "--scratch-path", directory,
        "--sdk", sdk, "--triple", "arm64-apple-ios17.0",
        "-Xswiftc", "-emit-symbol-graph",
        "-Xswiftc", "-emit-symbol-graph-dir", "-Xswiftc", directory,
        "-Xswiftc", "-symbol-graph-skip-synthesized-members",
        "-Xswiftc", "-symbol-graph-skip-inherited-docs",
        "-Xswiftc", "-emit-extension-block-symbols",
    ], cwd=PACKAGE, check=True)


@lru_cache(maxsize=None)
def source_lines(path):
    return path.read_text(encoding="utf-8").splitlines()


def summary(symbol):
    paragraphs = [[]]
    for line in symbol.get("docComment", {}).get("lines", []):
        text = line["text"].strip()
        if text.startswith(("#", "- Parameter", "- Returns:", "- Throws:", "```")):
            break
        if not text:
            paragraphs.append([])
        elif text.startswith("- "):
            paragraphs.append(["•", text[2:]])
        else:
            paragraphs[-1].append(text)
    return "\n\n".join(" ".join(words) for words in paragraphs if words)


def signature(fragments):
    declaration = "".join(fragment["spelling"] for fragment in fragments).strip()
    if len(declaration) <= 96:
        return declaration
    lines = [""]
    for fragment in fragments:
        if fragment["kind"] == "externalParam":
            lines[-1] = lines[-1].rstrip()
            lines.append("    ")
        lines[-1] += fragment["spelling"]
    if len(lines) > 1:
        depth = 1
        for index, character in enumerate(lines[-1]):
            if character == "(":
                depth += 1
            elif character == ")":
                depth -= 1
                if depth == 0:
                    lines[-1] = lines[-1][:index] + "\n" + lines[-1][index:]
                    break
    return "\n".join(lines).strip()


def describe(symbol):
    location = symbol["location"]
    path = Path(unquote(urlsplit(location["uri"]).path)).resolve()
    index = location["position"]["line"]
    source = source_lines(path)[index].strip()
    kind = symbol["kind"]["identifier"].split(".")[-1]
    declaration = signature(symbol["declarationFragments"])
    if kind in {"struct", "class", "enum", "protocol"} and "{" in source:
        attributes = "@MainActor " if declaration.startswith("@MainActor ") else ""
        if index and source_lines(path)[index - 1].strip() == "@Observable":
            attributes += "@Observable "
        declaration = attributes + source.split("{", 1)[0].strip().removeprefix("public ")
        if declaration.startswith("actor "):
            kind = "actor"
    if "private(set)" in source:
        declaration = declaration.replace("{ get set }", "{ get }")
    return {
        "name": symbol["pathComponents"][-1],
        "kind": kind,
        "declaration": declaration.replace("`Self`", "Self"),
        "summary": summary(symbol),
        "path": path.relative_to(PACKAGE).as_posix(),
        "line": index + 1,
    }


def source_order(symbol):
    location = symbol["location"]
    position = location["position"]
    return location["uri"], position["line"], position["character"]


def module_entries(directory, module):
    main = directory / f"{module}.symbols.json"
    extensions = sorted(directory.glob(f"{module}@*.symbols.json"))
    types = {}
    members = []
    for path in [main, *extensions]:
        graph = json.loads(path.read_text(encoding="utf-8"))
        defaults = {
            edge["source"] for edge in graph["relationships"]
            if edge["kind"] == "defaultImplementationOf"
        }
        symbols = (
            symbol for symbol in graph["symbols"]
            if "location" in symbol and symbol["identifier"]["precise"] not in defaults
        )
        for symbol in sorted(symbols, key=source_order):
            item = describe(symbol)
            parts = symbol["pathComponents"]
            if len(parts) == 1 or item["kind"] in TYPE_KINDS:
                item["name"] = ".".join(parts)
                types.setdefault(item["name"], {"module": module, **item, "members": []})
            else:
                members.append((".".join(parts[:-1]), item))

    for parent, member in members:
        types[parent]["members"].append(member)
    for name in sorted(types):
        yield types[name]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Fail if the checked-in reference is stale")
    args = parser.parse_args()
    with TemporaryDirectory() as temp:
        directory = Path(temp).resolve()
        build_graphs(directory)
        entries = [entry for module in MODULES for entry in module_entries(directory, module)]
    content = json.dumps(entries, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_text(encoding="utf-8") != content:
            raise SystemExit("API reference is stale. Run python3 Website/tools/api.py to regenerate it.")
    else:
        OUTPUT.parent.mkdir(parents=True, exist_ok=True)
        OUTPUT.write_text(content, encoding="utf-8")
    print(f"{len(entries)} entries and {sum(len(e['members']) for e in entries)} members")


if __name__ == "__main__":
    main()
