"""Regression tests for the Swift shown in every reference format."""

import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from reference import visible_swift


class SnippetTests(unittest.TestCase):
    def render(self, source):
        with TemporaryDirectory() as directory:
            path = Path(directory) / "Example.swift"
            path.write_text(source)
            return visible_swift(path)

    def test_multiple_hidden_regions_keep_relative_indent_and_blank_lines(self):
        source = """// snippet.hide
import QualiaKit
func example() {
// snippet.show
    if enabled {
        play()
    }

// snippet.hide
    prepareFixture()
// snippet.show
    stop()
// snippet.hide
}
// snippet.show
"""
        self.assertEqual(self.render(source), "if enabled {\n    play()\n}\n\nstop()")

    def test_protocol_implementation_stays_visible(self):
        body = "struct Detector: Detecting {\n    func detect() {}\n}"
        self.assertEqual(self.render("// snippet.hide\nimport QualiaKit\n// snippet.show\n" + body), body)

    def test_rejects_malformed_visibility_and_exposed_wrappers(self):
        markers = "// snippet.hide\nimport QualiaKit\n// snippet.show\n"
        for source in (
            "play()", "// snippet.hide\nplay()", "// snippet.show\nplay()",
            "// snippet.hide\n// snippet.hide\n// snippet.show\nplay()",
            markers, markers + "// snippet.shwo\nplay()", markers + "import SwiftUI",
            markers + "@MainActor\nfunc call() {}", markers + "func example() {}",
            markers + "// phase\n" * 4 + "play()", markers + "play()\n" * 23,
        ):
            with self.subTest(source=source), self.assertRaises(SystemExit):
                self.render(source)

    def test_twenty_two_lines_are_allowed(self):
        source = "// snippet.hide\nimport QualiaKit\n// snippet.show\n" + "play()\n" * 22
        self.assertEqual(len(self.render(source).splitlines()), 22)
