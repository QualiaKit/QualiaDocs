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
- For an offline copy, run `python3 tools/build.py --preview`. It includes a Swift package ZIP and local copies of the sample source pages. Each build replaces `dist/`.
- [GitHub Actions](https://github.com/QualiaKit/QualiaDocs/actions/workflows/pages.yml) builds and checks pull requests. A successful build on `main` publishes only `dist/` to GitHub Pages.

## Update the Swift reference

The [QualiaKit](QualiaKit) submodule pins the library and sample apps to one published commit. The generator uses that commit for package installation, downloads, source links and snippets from the consumer tests. A regular documentation build needs no Xcode installation.

To document another revision, fetch the published commit in the submodule and check it out there. On a Mac with Xcode selected, run the following commands from QualiaDocs.

```sh
python3 tools/api.py
python3 tools/api.py --check
python3 tools/build.py
python3 tools/check.py
```

Review [data/api.json](data/api.json) and update [data/descriptions.json](data/descriptions.json) for types without Swift documentation. Commit the new submodule pointer and reference data together. The current snapshot uses Xcode 27.3. Compiler versions can format signatures differently.

## Credits

The screenshots come from the iPhone 17 Pro simulator on iOS 26.5. See the [photography credits](https://github.com/QualiaKit/QualiaKit/blob/c33cb7556799d5af99b40acd8ccafb8127535a7e/Examples/README.md#photography) for the images in Signal and Postmark. The browser visualizes haptic cues. Physical playback requires a compatible iPhone.

[MIT license](LICENSE) · [Original QualiaKit license](LICENSE-QualiaKit)
