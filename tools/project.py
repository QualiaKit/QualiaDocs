"""Resolve the documentation checkout and its pinned Swift package."""

import subprocess
from pathlib import Path


SITE = Path(__file__).resolve().parents[1]
PACKAGE = SITE / "QualiaKit"


def package_revision():
    if not (PACKAGE / "Package.swift").is_file() or not (PACKAGE / ".git").exists():
        raise SystemExit("Run git submodule update --init from the QualiaDocs repository.")
    return subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=PACKAGE, text=True).strip()
