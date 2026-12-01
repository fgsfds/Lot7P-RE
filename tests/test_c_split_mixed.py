"""Bound the observed interleaved OMF code, external batches and fixup contexts."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_mixed_leaf, extract_leaf, READ_ITEMS_TEMPLATE
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_mixed32 import wrapper, BINDINGS as LEGACY_BINDINGS, FIXUP as LEGACY_FIXUP
from omf_leaf import SCAN_WRAPPER_TEMPLATE

SITES = (17, 61, 112, 171, 209, 231)
NAMES = tuple("target%d_" % i for i in range(6))
BINDINGS = [dict(kind="rel32", offset=site, symbol=NAMES[i], define="TARGET%d" % i,
                 target_source="src/game/target%d.asm" % i) for i, site in enumerate(SITES)]
FIRST = bytes.fromhex("a4115601a43d5602a4705603a4ab5604")
SECOND = bytes.fromhex("a4225605a4385606")


def externals(names):
    return record(0x8c, b"".join(bytes([len(n)])+n.encode()+b"\0" for n in names))


def split_leaf(code=READ_ITEMS_TEMPLATE, cut=175, external_cut=4, offset=175,
               segment=1, first=FIRST, second=SECOND, extra=b"", order=None):
    base = absolute(code=code, fixup=None, external="placeholder_", extra=extra)
    old = externals(("placeholder_",))+record(0xa1, b"\1"+bytes(4)+code)
    parts = [externals(NAMES[:external_cut]),
             record(0xa1, b"\1"+bytes(4)+code[:cut]), record(0x9d, first),
             externals(NAMES[external_cut:]),
             record(0xa1, bytes([segment])+offset.to_bytes(4, "little")+code[cut:]),
             record(0x9d, second)]
    assert base.count(old) == 1
    return base.replace(old, b"".join(parts[i] for i in (order or range(6))))


class SplitMixedTests(unittest.TestCase):
    def test_exact_two_record_leaf_and_global_relative_binding(self):
        blob = split_leaf()
        fragment = extract_mixed_leaf(blob, "convert_", BINDINGS)
        self.assertEqual(fragment.data, READ_ITEMS_TEMPLATE)
        bound = fragment.bind({"TARGET%d" % i: -200+i*100 for i in range(6)})
        for i, site in enumerate(SITES):
            self.assertEqual(int.from_bytes(bound[site:site+4], "little", signed=True),
                             -200+i*100-site-4)
        with self.assertRaises(ValueError):
            extract_leaf(blob, "convert_")

    def test_existing_mixed_profile_still_rejects_otherwise_valid_split(self):
        code = SCAN_WRAPPER_TEMPLATE
        blob = wrapper()
        old = record(0xa1, b"\1"+bytes(4)+code)+record(0x9d, LEGACY_FIXUP)
        new = (record(0xa1, b"\1"+bytes(4)+code[:18])+
               record(0x9d, bytes.fromhex("e4095601"))+
               record(0xa1, b"\1"+(18).to_bytes(4, "little")+code[18:])+
               record(0x9d, bytes.fromhex("e4045602a4095603")))
        self.assertEqual(blob.count(old), 1)
        with self.assertRaisesRegex(ValueError, "Unexpected qualified external module shape"):
            extract_mixed_leaf(blob.replace(old, new), "convert_", LEGACY_BINDINGS)

    def test_every_code_and_context_fixup_byte_is_pinned(self):
        for i in range(len(READ_ITEMS_TEMPLATE)):
            changed = bytearray(READ_ITEMS_TEMPLATE)
            changed[i] ^= 1
            with self.subTest(code=i), self.assertRaises(ValueError):
                extract_mixed_leaf(split_leaf(code=bytes(changed)), "convert_", BINDINGS)
        for key, original in (("first", FIRST), ("second", SECOND)):
            for i in range(len(original)):
                changed = bytearray(original)
                changed[i] ^= 1
                with self.subTest(record=key, byte=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(split_leaf(**{key: bytes(changed)}), "convert_", BINDINGS)

    def test_reject_other_chunk_boundaries_holes_overlap_and_segments(self):
        for options in (dict(cut=174, offset=174), dict(cut=176, offset=176),
                        dict(offset=174), dict(offset=176), dict(segment=2),
                        dict(code=READ_ITEMS_TEMPLATE[:-1]),
                        dict(extra=record(0xa1, b"\1"+bytes(4))),
                        dict(extra=record(0xa1, b"\1"+bytes(4)+b"\x90"))):
            with self.subTest(options=options), self.assertRaises(ValueError):
                extract_mixed_leaf(split_leaf(**options), "convert_", BINDINGS)

    def test_reject_external_batch_and_context_changes(self):
        for options in (dict(external_cut=3), dict(external_cut=5), dict(external_cut=6),
                        dict(order=(0, 1, 3, 2, 4, 5)),
                        dict(order=(0, 1, 3, 4, 2, 5)),
                        dict(order=(0, 2, 1, 3, 4, 5)),
                        dict(order=(0, 1, 2, 3, 4)),
                        dict(extra=externals(("unused_",))),
                        dict(first=FIRST+FIRST[:4]), dict(second=SECOND+SECOND[:4]),
                        dict(second=bytes.fromhex("a4d15605a4e75606"))):
            with self.subTest(options=options), self.assertRaises(ValueError):
                extract_mixed_leaf(split_leaf(**options), "convert_", BINDINGS)

    def test_reject_wrong_public_and_undeclared_sites_or_symbols(self):
        for key in ("offset", "symbol", "define", "kind"):
            changed = [dict(item) for item in BINDINGS]
            changed[-1][key] = changed[-1][key]+1 if key == "offset" else changed[0][key]
            with self.subTest(key=key):
                if key == "kind":
                    changed[-1][key] = "abs32"
                with self.assertRaises(ValueError):
                    extract_mixed_leaf(split_leaf(), "convert_", changed)
        with self.assertRaises(ValueError):
            extract_mixed_leaf(split_leaf(), "other_", BINDINGS)


if __name__ == "__main__":
    unittest.main()
