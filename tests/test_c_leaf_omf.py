"""Reject unsafe object binding rather than silently discarding linker work."""

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from build_c import extract_leaf
from qualify_c import require_no_intersecting_fixups


def record(tag, data):
    header = bytes([tag]) + (len(data)+1).to_bytes(2, "little")
    return header + data + bytes([(-sum(header+data)) & 255])


def leaf(extra=b"", payload=b"\x31\xc0\xc3", offset=0, attributes=0x29, declared_size=3):
    names = b"\0\x05_TEXT\x04CODE"
    segment = bytes([attributes])+declared_size.to_bytes(4, "little")+b"\x02\x03\x01"
    public = b"\0\x01\x05leaf_\0\0\0\0\0"
    data = b"\x01" + offset.to_bytes(4, "little") + payload
    return (record(0x80, b"\x06LEAF.C") + record(0x96, names) +
            record(0x99, segment) + record(0x91, public) +
            record(0xa1, data) + extra + record(0x8a, b"\0"))


class LeafObjectTests(unittest.TestCase):
    def test_checked_complete_code(self):
        self.assertEqual(extract_leaf(leaf(), "leaf_"), b"\x31\xc0\xc3")

    def test_reject_oversized_initialized_segment_before_allocation(self):
        with self.assertRaises(ValueError):
            extract_leaf(leaf(declared_size=1 << 30), "leaf_")

    def test_reject_big_segment(self):
        # B denotes 4 GiB, not the explicit SEGDEF32 length field.
        with self.assertRaises(ValueError):
            extract_leaf(leaf(attributes=0x2b), "leaf_")
        # A second, apparently empty data segment must not hide 4 GiB.
        names = record(0x96, b"\x05_DATA\x04DATA")
        segment = record(0x99, b"\xab\0\0\0\0\x04\x05\x01")
        with self.assertRaises(ValueError):
            extract_leaf(leaf(extra=names+segment), "leaf_")

    def test_reject_relocations_starting_before_leaf(self):
        for address in range(97, 103):
            for width in (2, 4):
                with self.subTest(address=address, width=width), self.assertRaises(ValueError):
                    require_no_intersecting_fixups([[(address, 1, 0, width)]], 100, 3)
        require_no_intersecting_fixups([[(96, 1, 0, 4), (103, 1, 0, 2)]], 100, 3)

    def test_reject_relocations_and_externals(self):
        for tag in (0x9c, 0x9d, 0x8c, 0xb0, 0xa3, 0xc2):
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                extract_leaf(leaf(record(tag, b"\0")), "leaf_")

    def test_reject_corrupt_truncated_or_trailing_records(self):
        good = leaf()
        corrupt = bytearray(good)
        corrupt[5] ^= 1
        for blob in (bytes(corrupt), good[:-1], good+b"\0"):
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_leaf(blob, "leaf_")

    def test_reject_holes_overlaps_overrun_and_wrong_public(self):
        overlap = record(0xa1, b"\x01\0\0\0\0\x31")
        for blob in (leaf(payload=b"\x31"), leaf(extra=overlap), leaf(offset=1)):
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_leaf(blob, "leaf_")
        with self.assertRaises(ValueError):
            extract_leaf(leaf(), "wrong_")


if __name__ == "__main__":
    unittest.main()
