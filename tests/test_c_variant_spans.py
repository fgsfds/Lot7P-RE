"""Qualify present release variants without counting absent code as C."""
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c


class VariantSpanTests(unittest.TestCase):
    def setUp(self):
        temporary = TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.editions = [
            dict(version=version, name=program, **({"size": 0} if program == "prologue" else {}))
            for version in ("retail", "patch") for program in ("campaign", "prologue")]
        row = dict(source="leaf", fields=[], size=3, offset=0, editions=self.editions)
        targets, mappings = {}, {}
        for edition in self.editions:
            key = edition["version"], edition["name"]
            directory = self.root / key[0]
            directory.mkdir(exist_ok=True)
            (directory / key[1]).write_bytes(b"abc")
            targets[key] = hashlib.sha256(b"abc").hexdigest()
            mappings[key] = (0, 0, 0, 0x40c4)
            edition["calls"] = {}
        for name, value in (("ENGINE_HELPER_LAYOUTS", [row]), ("TARGETS", targets),
                            ("MAP_LOAD_LAYOUT", mappings), ("REPLACEMENTS", {"leaf.asm": {}})):
            patcher = patch.object(qualify_c, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = patch.object(qualify_c, "parse", return_value=(None, [], 0))
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_only_present_variants_earn_span_evidence(self):
        result = qualify_c.qualify(self.root, {"leaf.asm": b"abc"})
        self.assertEqual([(r["version"], r["program"], r["size"]) for r in result],
                         [("retail", "campaign", 3), ("patch", "campaign", 3)])

    def test_zero_default_uses_complete_present_edition_sizes(self):
        qualify_c.ENGINE_HELPER_LAYOUTS[0]["size"] = 0
        for edition in self.editions:
            if edition["name"] == "campaign":
                edition["size"] = 3
        result = qualify_c.qualify(self.root, {"leaf.asm": b"abc"})
        self.assertEqual(len(result), 2)
        self.editions[0]["size"] = 2
        with self.assertRaisesRegex(ValueError, "Edition-specific"):
            qualify_c.qualify(self.root, {"leaf.asm": b"abc"})
    def test_nonzero_variant_size_mismatch_is_rejected(self):
        self.editions[1]["size"] = 2
        with self.assertRaisesRegex(ValueError, "Edition-specific"):
            qualify_c.qualify(self.root, {"leaf.asm": b"abc"})

    def test_absent_variant_cannot_hide_relocation_fields(self):
        self.editions[1]["fields"] = ["unexpected"]
        with self.assertRaisesRegex(ValueError, "Absent C leaf"):
            qualify_c.qualify(self.root, {"leaf.asm": b"abc"})


if __name__ == "__main__":
    unittest.main()
