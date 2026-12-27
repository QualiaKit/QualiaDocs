# QualiaDocs

[QualiaKit Developer](https://qualiakit.github.io/QualiaDocs/) hosts the Swift integration guides, searchable API reference and sample app walkthroughs for [QualiaKit](https://github.com/QualiaKit/QualiaKit).

## Run locally

Use Git and Python 3.10 or later. The build uses only the Python standard library.

```sh
git clone --recurse-submodules https://github.com/QualiaKit/QualiaDocs.git
cd QualiaDocs
python3 tools/build.py
python3 tools/check.py
python3 -m http.server 4371 --bind 127.0.0.1 --directory dist
```

Open [the local site](http://127.0.0.1:4371/). Use **⌘ K** or **Ctrl K** to search. If you already cloned the repository, run `git submodule update --init` before building.

## Edit and publish

- Edit guides in [content](content) and styles or interactions in [assets](assets). Navigation and guide ordering live in [tools/build.py](tools/build.py).
- Run `python3 tools/build.py` and `python3 tools/check.py` after edits. The checker verifies internal links, assets, search destinations, Swift declarations, source locations and the Quick start screen.
- Each build produces `dist/SampleApps.zip` from the pinned sample commit. For an offline copy, run `python3 tools/build.py --preview`. It also includes the QualiaKit release ZIP and local copies of the Swift source pages. Each build replaces `dist/`.
- [GitHub Actions](https://github.com/QualiaKit/QualiaDocs/actions/workflows/pages.yml) builds and checks pull requests. A successful build on `main` publishes only `dist/` to GitHub Pages.

## Read the API from a tool

The [agent index](https://qualiakit.github.io/QualiaDocs/llms.txt) links to a Markdown document for each type. Append `index.md` to a type URL to read its guidance, examples, member explanations, declarations and source links without navigation markup.

The [JSON export](https://qualiakit.github.io/QualiaDocs/api/reference.json) identifies the package commit in `revision`. Look up `symbols` by module-qualified type name, then `members` by Swift name, including argument labels for overloads. A member’s `example` selects an entry in the shared `examples` map. Its `swift` field contains the same call site readers see in HTML and Markdown. Its `source` field links to the standalone file in this repository. Related members can point to the same workflow.

For example, query the locally built reference for a model loading error.

```sh
python3 - <<'PYTHON'
import json
from pathlib import Path

api = json.loads(Path("dist/api/reference.json").read_text())
error = api["symbols"]["QualiaCoreML.CoreMLRuntimeError"]["members"]["missingAsset"]
example = api["examples"][error["example"]]
print(error["usage"], example["outcome"], example["swift"], sep="\n\n")
PYTHON
```

## Update the Swift reference

Set `VERSION` in [tools/build.py](tools/build.py) to the stable SwiftPM tag used in the installation guides and release notes.

The [QualiaKit](QualiaKit) submodule pins the API reference, source links, consumer snippets and the Quick start form to the release. [ArchivedSamples](ArchivedSamples) pins the three illustrated projects in the sample gallery and the QualiaKit 4 sources they use. Update this pin and the matching simulator screenshots together. Both checkouts contain a QualiaExample project, so the offline preview uses separate paths for their source pages. When updating the tag or submodule, check that the package manifest and library sources match the release. A regular documentation build needs no Xcode installation.

To document another revision, fetch the published commit in the submodule and check it out there. On a Mac with Xcode selected, run the following commands from QualiaDocs.

```sh
python3 tools/api.py
python3 tools/api.py --check
python3 tools/check_examples.py
python3 tools/build.py
python3 tools/check.py
```

Review [data/api.json](data/api.json) and update [data/descriptions.json](data/descriptions.json) for types without Swift documentation. Use module-qualified keys such as `QualiaKit.HapticEvent` and add `#member` for optional member summaries. Commit the new submodule pointer and reference data together. The current snapshot uses Xcode 27.3. Compiler versions can format signatures differently.

Write the decision a developer needs to make in [data/guidance](data/guidance). Each type needs a `use` paragraph, one or more example IDs and guidance for every member. Each workflow appears once per type, beside the member list on desktop and in an expandable section on smaller screens. For types with multiple workflows, give each example a short `tab` label. The JSON export uses the first example as the default member lookup. Use `memberExamples` to point a member to a different workflow.

### Write an API example

Keep one standalone Swift file in [snippets](snippets) per scenario. Store its title, expected outcome and optional fixture directory in [data/examples.json](data/examples.json). Use [PlayAccent.swift](snippets/PlayAccent.swift) and [ReaderBeat.swift](snippets/ReaderBeat.swift) as examples.

- Put imports, actor annotations, wrapper signatures, fixtures and closing wrapper braces between `// snippet.hide` and `// snippet.show` on separate lines. The renderer removes the common indentation from the remaining lines.
- Show a direct call site for one symbol. Aim for 5–16 visible lines, with a hard limit of 22. Use at most three comments for decisions or distinct phases.
- Use the same names and types for shared dependencies across tabs. Let Swift infer local types. Keep conformance declarations, view modifiers and lifecycle steps visible when they teach the API on that page.
- Propagate errors to the hidden throwing wrapper. Show a catch only when explaining errors or recovery. Keep setup and capability checks on the pages where they matter.

Run `python3 -m unittest discover -s tools` to test snippet visibility. The site checker compares HTML, Markdown and JSON with the package inventory, guidance and visible call sites.

Run `python3 tools/check_examples.py` with Xcode to compile each complete file separately for iOS and run the [macOS checks](tools/Smoke.swift). These exercise deterministic scenarios with recording renderers and a temporary copy of a Core ML test fixture. The Linux Pages workflow checks the generated site. Test the physical feel on a compatible iPhone.

## Credits

The screenshots come from the iPhone 17 Pro and iPhone 17 simulators on iOS 26.5. See the [photography credits](https://github.com/QualiaKit/QualiaKit/blob/cd12c359fe60097d7e4da5095f92d72a1dd00e45/Examples/README.md#photography) for the images in Signal and Postmark. The browser visualizes haptic cues. Physical playback requires a compatible iPhone.

[MIT license](LICENSE) · [Original QualiaKit license](LICENSE-QualiaKit)
