"""Keep reported C contribution distinct from declared or overlapping ranges."""

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from build_c import c_attribution

CODE = "src/game/runtime_zero_result.asm"
DATA = "src/game/extended_rounding_masks.asm"


def manifest(data_offset=5):
    return dict(assemblies=[dict(source=CODE), dict(source=DATA)], images=[dict(
        version="fixture", program="image", size=10, sha256="fixture",
        pieces=[dict(assembly=0, start=0, offset=0, size=2),
                dict(assembly=0, start=1, offset=1, size=2),
                dict(assembly=1, start=0, offset=data_offset, size=2)])])


class CAttributionTests(unittest.TestCase):
    def test_shared_bytes_count_once_and_data_is_separate(self):
        report = c_attribution(manifest(), {CODE: b"abc", DATA: b"xy"})
        self.assertEqual(report["c_code_bytes"], 3)
        self.assertEqual(report["c_data_bytes"], 2)
        self.assertEqual(report["c_total_bytes"], 5)
        self.assertEqual(report["c_percent"], 50)

    def test_declared_but_unused_c_is_not_counted(self):
        report = c_attribution(manifest(), {})
        self.assertEqual(report["mode"], "assembly")
        self.assertEqual(report["c_total_bytes"], 0)

    def test_only_compiled_profiles_are_reported(self):
        legacy = "src/game/compare_strings_ignore_case.asm"
        fixture = manifest()
        fixture["assemblies"][0]["source"] = legacy
        report = c_attribution(fixture, {legacy: b"abc"})
        self.assertEqual(report["compiler_profiles"], ["watcom-9.01"])
        self.assertEqual(c_attribution(fixture, {})["compiler_profiles"], [])

    def test_conflicting_instruction_and_data_claims_fail(self):
        with self.assertRaises(ValueError):
            c_attribution(manifest(data_offset=2), {CODE: b"abc", DATA: b"xy"})


if __name__ == "__main__":
    unittest.main()
