"""Only bounded initialized-DATA zero runs may expand LIDATA32."""
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_leaf, extract_data_leaf, DATA_LEAF_LIMIT
from test_c_leaf_omf import record
from test_c_data_leaf import data_leaf
from probe_c import diagnostic_fragment


def run(offset=3, repeat=2000, segment=1, blocks=0, literal=b"\0"):
    return record(0xa3, bytes([segment])+offset.to_bytes(4, "little")+
                  repeat.to_bytes(4, "little")+blocks.to_bytes(2, "little")+
                  bytes([len(literal)])+literal)


def module(records=None, size=2003, extra=b""):
    if records is None:
        records = run()
    return (record(0x80, b"\x06LEAF.C") +
            record(0x96, b"\0\x05_DATA\x04DATA") +
            record(0x99, b"\x29"+size.to_bytes(4, "little")+b"\x02\x03\x01") +
            record(0x91, b"\0\x01\x05data_\0\0\0\0\0") +
            record(0xa1, b"\x01\0\0\0\0abc") + records + extra + record(0x8a, b"\0"))


class IteratedDataTests(unittest.TestCase):
    def test_bounded_zero_expansion_can_exceed_compressed_object_size(self):
        blob = module()
        self.assertLess(len(blob), 2003)
        self.assertEqual(extract_data_leaf(blob, "data_", expected_size=2003),
                         b"abc"+bytes(2000))
        with self.assertRaises(ValueError):
            extract_data_leaf(blob, "data_")
        with self.assertRaises(ValueError):
            extract_leaf(blob, "data_")

    def test_size_bound_must_be_positive_integer_capped_and_match_segment(self):
        for size in (0, -1, True, "2003", DATA_LEAF_LIMIT+1, 2002, 2004):
            with self.subTest(size=size), self.assertRaises(ValueError):
                extract_data_leaf(module(), "data_", expected_size=size)

    def test_repeat_and_offset_bounds_fail_before_expansion_allocation(self):
        for record_data in (run(repeat=0xffffffff), run(offset=0xffffffff, repeat=1),
                            run(offset=2004, repeat=1), run(repeat=2001), run(repeat=0)):
            with self.subTest(record_data=record_data), \
                    patch("omf_leaf.bytes", side_effect=AssertionError("allocated"), create=True), \
                    self.assertRaises(ValueError):
                extract_data_leaf(module(record_data), "data_", expected_size=2003)

    def test_total_initialized_budget_prevents_repeated_overlapping_allocations(self):
        calls = []
        original_bytes = bytes
        def observed(value):
            if type(value) is int:
                calls.append(value)
            return original_bytes(value)
        with patch("omf_leaf.bytes", side_effect=observed, create=True), self.assertRaises(ValueError):
            extract_data_leaf(module(run()+run()), "data_", expected_size=2003)
        self.assertEqual(calls, [2000])

    def test_reject_nested_nonzero_multibyte_unknown_segment_and_truncated_records(self):
        malformed = record(0xa3, b"\x01\0\0")
        extra = record(0xa3, b"\x01"+bytes(4)+(2000).to_bytes(4, "little")+b"\0\0\x01\0X")
        cases = (run(blocks=1), run(literal=b"\x01"), run(literal=b"\0\0"),
                 run(literal=b""), run(segment=0), run(segment=2), malformed, extra)
        for encoded in cases:
            with self.subTest(encoded=encoded), self.assertRaises(ValueError):
                extract_data_leaf(module(encoded), "data_", expected_size=2003)

    def test_reject_gaps_overlap_and_fixups_after_iterated_data(self):
        for encoded in (run(offset=4, repeat=1999), run(offset=2, repeat=2000),
                        run(repeat=1999)):
            with self.subTest(encoded=encoded), self.assertRaises(ValueError):
                extract_data_leaf(module(encoded), "data_", expected_size=2003)
        for tag in (0x9c, 0x9d, 0x8c, 0xb0):
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                extract_data_leaf(module(extra=record(tag, b"\0")), "data_", expected_size=2003)

    def test_diagnostic_only_path_retains_raw_data_size_mismatches(self):
        blob = data_leaf()
        with self.assertRaises(ValueError):
            extract_data_leaf(blob, "data_", expected_size=2)
        self.assertEqual(diagnostic_fragment(blob, "data_", "data", 2), b"\x01\x02\x03")

    def test_diagnostic_path_cannot_expand_without_a_matching_bound(self):
        with self.assertRaises(ValueError):
            diagnostic_fragment(module(), "data_", "data", 2002)

    def test_reject_extra_nonempty_segments_and_corrupt_iterated_records(self):
        extra_segment = (record(0x96, b"\x04_BSS\x03BSS") +
                         record(0x99, b"\x29\x01\0\0\0\x04\x05\x01"))
        with self.assertRaises(ValueError):
            extract_data_leaf(module(extra=extra_segment), "data_", expected_size=2003)
        encoded = bytearray(run())
        encoded[-1] ^= 1
        with self.assertRaises(ValueError):
            extract_data_leaf(module(bytes(encoded)), "data_", expected_size=2003)


if __name__ == "__main__":
    unittest.main()
