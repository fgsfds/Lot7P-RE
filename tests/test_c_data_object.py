"""Object-two C qualification must cover whole stored manifest placements."""
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c
from omf_leaf import Rel32Fragment


class DataObjectQualificationTests(unittest.TestCase):
    def setUp(self):
        temporary = TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        (self.root/"release").mkdir()
        self.blob = b"H"*8 + b"C"*4096 + b"PADabcZZ"
        self.path = self.root/"release/game"
        self.path.write_bytes(self.blob)
        self.digest = hashlib.sha256(self.blob).hexdigest()
        self.piece = dict(assembly=0, start=0, size=3, offset=4107)
        self.image = dict(version="release", program="game", size=len(self.blob),
                          sha256=self.digest, pieces=[self.piece])
        self.manifest = dict(format=1, assemblies=[dict(source="leaf.asm", size=3)],
                             images=[self.image])
        self.layout = SimpleNamespace(code_pages=1, data_size=8, data_pages=1, final_page_size=8)
        self.pages = [[], []]
        for name, value in (("REPLACEMENTS", {"leaf.asm": dict(kind="data", le_object=2)}),
                            ("TARGETS", {("release", "game"): self.digest})):
            patcher = patch.object(qualify_c, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = patch.object(qualify_c, "parse",
                               side_effect=lambda blob: (self.layout, self.pages, 8))
        patcher.start()
        self.addCleanup(patcher.stop)

    def qualify(self, fragment=b"abc"):
        return qualify_c.qualify_data_object(self.root, "leaf.asm", fragment, self.manifest)

    def test_complete_stored_data_placement_records_object_offsets(self):
        row, = self.qualify()
        self.assertEqual((row["le_object"], row["object_offset"], row["page_offset"],
                          row["file_offset"], row["size"]), (2, 3, 4099, 4107, 3))
        self.assertNotIn("code_offset", row)

    def test_reject_wrong_reference_manifest_identity_and_bytes(self):
        self.path.write_bytes(self.blob[:-1]+b"X")
        with self.assertRaises(ValueError):
            self.qualify()
        self.path.write_bytes(self.blob)
        self.image["sha256"] = "0"*64
        with self.assertRaises(ValueError):
            self.qualify()
        self.image["sha256"] = self.digest
        self.image["size"] -= 1
        with self.assertRaises(ValueError):
            self.qualify()
        self.image["size"] += 1
        with self.assertRaisesRegex(ValueError, "C data differs"):
            self.qualify(b"abd")

    def test_reject_slices_duplicates_and_no_placements(self):
        for changes in (dict(start=1), dict(size=2)):
            saved = dict(self.piece)
            self.piece.update(changes)
            with self.assertRaisesRegex(ValueError, "unsliced"):
                self.qualify()
            self.piece.update(saved)
        self.image["pieces"].append(dict(self.piece))
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            self.qualify()
        self.image["pieces"] = []
        with self.assertRaisesRegex(ValueError, "no complete"):
            self.qualify()

    def test_reject_code_object_virtual_only_and_past_file_ranges(self):
        for offset in (8, 4103, 4110):
            self.piece["offset"] = offset
            with self.subTest(offset=offset), self.assertRaisesRegex(ValueError, "outside"):
                self.qualify()
        self.piece["offset"] = 4107
        self.layout.data_size = 5
        with self.assertRaisesRegex(ValueError, "outside"):
            self.qualify()

    def test_reject_trailing_bytes_beyond_declared_stored_page(self):
        self.layout.final_page_size = 4
        with self.assertRaisesRegex(ValueError, "outside"):
            self.qualify()

    def test_reject_unsupported_stored_page_extents(self):
        for pages, final in ((0, 8), (-1, 8), (1, 0), (1, 4097)):
            self.layout.data_pages, self.layout.final_page_size = pages, final
            with self.subTest(pages=pages, final=final), self.assertRaisesRegex(ValueError, "stored LE data pages"):
                self.qualify()

    def test_reject_fixup_crossing_start_even_with_short_target_record(self):
        for site in (0, 2, 3, 5):
            for width in (2, 4):
                self.pages[1] = [(site, 2, 0, width)]
                with self.subTest(site=site, width=width), self.assertRaises((ValueError, AssertionError)):
                    self.qualify()

    def test_reject_nondata_relative_or_empty_fragments(self):
        with self.assertRaises(ValueError):
            self.qualify(Rel32Fragment(b"abc", ()))
        with self.assertRaises(ValueError):
            self.qualify(b"")
        with patch.dict(qualify_c.REPLACEMENTS, {"leaf.asm": dict(kind="code")}):
            with self.assertRaises(ValueError):
                self.qualify()


if __name__ == "__main__":
    unittest.main()
