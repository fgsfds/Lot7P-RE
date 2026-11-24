"""Writable DATA extraction is explicit and never drops linker work."""
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_leaf, extract_data_leaf
from build_c import compile_replacements
from test_c_leaf_omf import record, leaf


def data_leaf(payload=b"\x01\x02\x03", length=3, extra=b"", public_type=b"\0"):
    return (record(0x80, b"\x06LEAF.C") +
            record(0x96, b"\0\x05_DATA\x04DATA") +
            record(0x99, b"\x29"+length.to_bytes(4, "little")+b"\x02\x03\x01") +
            record(0x91, b"\0\x01\x05data_\0\0\0\0"+public_type) +
            record(0xa1, b"\x01\0\0\0\0"+payload) + extra + record(0x8a, b"\0"))


class WritableDataTests(unittest.TestCase):
    def test_explicit_data_mode_and_unchanged_code_mode(self):
        self.assertEqual(extract_data_leaf(data_leaf(), "data_"), b"\x01\x02\x03")
        with self.assertRaises(ValueError):
            extract_leaf(data_leaf(), "data_")
        with self.assertRaises(ValueError):
            extract_data_leaf(leaf(), "leaf_")

    def test_reject_holes_overlap_and_additional_nonempty_segments(self):
        extra_segment = (record(0x96, b"\x04_BSS\x03BSS") +
                         record(0x99, b"\x29\x01\0\0\0\x04\x05\x01"))
        overlap = record(0xa1, b"\x01\0\0\0\0\x04")
        for blob in (data_leaf(payload=b"\x01"), data_leaf(extra=overlap),
                     data_leaf(extra=extra_segment), data_leaf(length=0),
                     data_leaf(length=1 << 30)):
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_data_leaf(blob, "data_")

    def test_reject_externals_fixups_and_unqualified_public_types(self):
        for tag in (0x8c, 0x9c, 0x9d, 0xb0, 0xa3):
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                extract_data_leaf(data_leaf(extra=record(tag, b"\0")), "data_")
        with self.assertRaises(ValueError):
            extract_data_leaf(data_leaf(public_type=b"\x01"), "data_")
        with self.assertRaises(ValueError):
            extract_data_leaf(data_leaf(), "wrong_")

    def test_reject_corrupt_truncated_or_trailing_records(self):
        blob = data_leaf()
        bad = bytearray(blob)
        bad[5] ^= 1
        for value in (bytes(bad), blob[:-1], blob+b"\0"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                extract_data_leaf(value, "data_")

    def test_invalid_storage_rejected_before_any_tool_or_job(self):
        for entry in (dict(storage="unknown"), dict(storage="data"),
                      dict(storage="data", kind="code"),
                      dict(storage="data", kind="data", rel32=[{}]),
                      dict(storage="data", kind="data", size=0),
                      dict(storage="data", kind="data", size=True),
                      dict(storage="data", kind="data", size=1 << 30)):
            with TemporaryDirectory() as temporary:
                work = Path(temporary) / "jobs"
                with patch("build_c.subprocess.run") as run, self.assertRaises(ValueError):
                    compile_replacements(Path("missing"), Path("missing"), work,
                                         {"leaf.asm": entry})
                run.assert_not_called()
                self.assertFalse(work.exists())


if __name__ == "__main__":
    unittest.main()
