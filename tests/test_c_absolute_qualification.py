"""Absolute code-object references must identify the right alphabet and LE tuple."""
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c
from omf_leaf import Abs32Fragment, abs32_bindings, UNSIGNED_TEXT_TEMPLATE

BINDING = [dict(offset=36, symbol="_digits", define="DIGITS",
                target_source="src/game/late_digits.asm")]


class AbsoluteQualificationTests(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root/"release").mkdir()
        self.fragment = Abs32Fragment(UNSIGNED_TEXT_TEMPLATE, abs32_bindings(BINDING))
        blob = bytearray(220)
        blob[100:179] = self.fragment.bind({"DIGITS": 63})
        (self.root/"release/game").write_bytes(blob)
        self.edition = dict(version="release", name="game", calls={})
        self.field = dict(symbol="DIGITS", target=1, width=4, delta=-37, sites=[36])
        self.row = dict(source="convert", offset=100, size=79,
                        fields=[self.field], editions=[self.edition])
        self.target = dict(source="late_digits", offset=63, size=37, fields=[],
                           editions=[dict(self.edition)])
        earlier = dict(self.target, source="earlier_digits", offset=10)
        entries = {"src/game/convert.asm": dict(kind="code"),
                   "src/game/late_digits.asm": dict(kind="data", symbol="_digits"),
                   "src/game/earlier_digits.asm": dict(kind="data", symbol="_digits")}
        self.pages = [[(136, 1, 63, 4)]]
        values = {"ENGINE_HELPER_LAYOUTS": [self.row, self.target, earlier],
                  "REPLACEMENTS": entries, "MAP_LOAD_LAYOUT": {("release", "game"): (0, 0, 0, 0x40c4)},
                  "TARGETS": {("release", "game"): hashlib.sha256(blob).hexdigest()}}
        for name, value in values.items():
            patcher = patch.object(qualify_c, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = patch.object(qualify_c, "parse", side_effect=lambda blob: (None, self.pages, 0))
        patcher.start()
        self.addCleanup(patcher.stop)

    def qualify(self, fragment=None):
        return qualify_c.qualify(self.root, {"src/game/convert.asm": fragment or self.fragment})

    def test_records_exact_reference_and_target_copy(self):
        result, = self.qualify()
        self.assertEqual(result["le_fixups"],
                         [dict(offset=36, target_object=1, target_offset=63, record_width=4)])
        self.assertEqual(result["omf_abs32_targets"][0]["target_source"], "src/game/late_digits.asm")

    def test_reject_identical_alphabet_at_the_wrong_address(self):
        fragment = Abs32Fragment(UNSIGNED_TEXT_TEMPLATE,
                                  abs32_bindings([dict(BINDING[0], target_source="src/game/earlier_digits.asm")]))
        with self.assertRaisesRegex(ValueError, "complete declared LE field"):
            self.qualify(fragment)

    def test_reject_wrong_le_site_object_target_width_and_missing_record(self):
        for pages in ([[]], [[(135, 1, 63, 4)]], [[(136, 2, 63, 4)]],
                      [[(136, 1, 64, 4)]], [[(136, 1, 63, 2)]]):
            self.pages = pages
            with self.subTest(pages=pages), self.assertRaises(ValueError):
                self.qualify()

    def test_reject_writes_crossing_start_and_conflicting_duplicate_page_entries(self):
        self.pages = [[(99, 1, 0, 2), (136, 1, 63, 4)]]
        with self.assertRaisesRegex(ValueError, "intersects"):
            self.qualify()
        self.pages = [[(136, 1, 64, 4)], [(136-4096, 1, 63, 4)]]
        with self.assertRaisesRegex(ValueError, "intersects"):
            self.qualify()

    def test_reject_field_drift_and_conflicting_definitions(self):
        self.field["width"] = 2
        with self.assertRaises(ValueError):
            self.qualify()
        self.field["width"] = 4
        self.edition["calls"]["DIGITS"] = 64
        with self.assertRaisesRegex(ValueError, "Conflicting"):
            self.qualify()


if __name__ == "__main__":
    unittest.main()
