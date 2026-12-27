"""Resolve the documentation checkout and its pinned Swift package."""

import subprocess
from pathlib import Path


SITE = Path(__file__).resolve().parents[1]
PACKAGE = SITE / "QualiaKit"
ARCHIVED = SITE / "ArchivedSamples"


def package_revision(package=PACKAGE):
    if not (package / "Package.swift").is_file() or not (package / ".git").exists():
        raise SystemExit("Run git submodule update --init from the QualiaDocs repository.")
    return subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=package, text=True).strip()
