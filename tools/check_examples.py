"""Compile the reference snippets for iOS and run deterministic examples on macOS."""

import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

from project import PACKAGE, SITE

SNIPPETS = sorted((SITE / "snippets").glob("*.swift"))
FIXTURE = PACKAGE / "Packages/QualiaCoreML/Tests/QualiaCoreMLTests/Resources/CoreML/exclusive-logits-v2"


def compile_package(scratch, *options):
    subprocess.run(["swift", "build", "--scratch-path", scratch, *options], cwd=PACKAGE, check=True)
    for module in scratch.rglob("QualiaKit.swiftmodule"):
        if (module.parent / "QualiaCoreML.swiftmodule").exists():
            return module.parent
    raise SystemExit(f"Cannot locate Swift modules under {scratch}")


def main():
    with TemporaryDirectory() as work:
        root = Path(work).resolve()
        sdk = subprocess.check_output(["xcrun", "--sdk", "iphoneos", "--show-sdk-path"], text=True).strip()
        target = "arm64-apple-ios16.0"
        ios = compile_package(root / "ios", "--sdk", sdk, "--triple", target)
        subprocess.run(["xcrun", "swiftc", "-typecheck", "-parse-as-library", "-sdk", sdk,
                        "-target", target, "-I", ios, *SNIPPETS], check=True)
        print(f"Checked {len(SNIPPETS)} iOS examples")
        mac = compile_package(root / "mac")
        libraries = ["QualiaCoreML", "QualiaTesting", "QualiaKit", "QualiaBert", "Qualia"]
        if (mac / "libQualiaKit.a").exists():
            objects = [mac / f"lib{name}.a" for name in libraries]
        else:
            objects = [obj for name in libraries for obj in (mac.parent / f"{name}.build").glob("*.swift.o")]
        binary = root / "verify"
        subprocess.run(["xcrun", "swiftc", "-parse-as-library", "-I", mac, *SNIPPETS,
                        SITE / "tools/Smoke.swift", *objects, "-o", binary], check=True)
        subprocess.run([binary, FIXTURE], check=True)


if __name__ == "__main__":
    main()
