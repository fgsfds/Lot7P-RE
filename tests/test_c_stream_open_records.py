"""Opening/unlink OMF fixture contracts; no DOS stream execution."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import (OPEN_HANDLE_TEMPLATE, OPEN_SHARED_TEMPLATE, RELEASE_SLOT_TEMPLATE,
                      extract_mixed_leaf, mixed32_bindings)
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals
from test_c_stream_global_records import single_leaf

BINDINGS = [dict(kind="rel32", offset=site, symbol="call%d_"%i, define="CALL%d"%i,
                 target_source="src/game/call%d.asm"%i)
            for site, i in zip((10, 22, 65, 124, 154, 167, 189), (0, 1, 2, 2, 3, 4, 5))]
FIX1 = bytes.fromhex("a40a5601a4165602a4415603a47c5603a49a5604a4a75605")
FIX2 = bytes.fromhex("a4125606")


def opening(code=OPEN_HANDLE_TEMPLATE, first=FIX1, last=FIX2, cut=171, offset=171, order=None):
    base = absolute(code=code, fixup=None, external="placeholder_")
    old = externals(("placeholder_",))+record(0xa1, b"\1"+bytes(4)+code)
    parts = [externals(tuple("call%d_"%i for i in range(5))),
             record(0xa1, b"\1"+bytes(4)+code[:cut]), record(0x9d, first),
             externals(("call5_",)), record(0xa1, b"\1"+offset.to_bytes(4,"little")+code[cut:]),
             record(0x9d, last)]
    return base.replace(old, b"".join(parts[i] for i in (range(6) if order is None else order)))


class StreamOpenObjectTests(unittest.TestCase):
    def test_complete_opening_split_and_every_instruction_or_fixup_byte(self):
        f = extract_mixed_leaf(opening(), "convert_", BINDINGS)
        bound = f.bind({"CALL%d"%i:1000+i*100 for i in range(6)})
        for declaration in BINDINGS:
            site = declaration["offset"]
            expected = 1000+int(declaration["define"][4:])*100
            self.assertEqual(site+4+int.from_bytes(bound[site:site+4],"little",signed=True), expected)
        for i in range(len(OPEN_HANDLE_TEMPLATE)):
            changed = bytearray(OPEN_HANDLE_TEMPLATE); changed[i] ^= 1
            with self.subTest(code=i), self.assertRaises(ValueError):
                extract_mixed_leaf(opening(code=bytes(changed)), "convert_", BINDINGS)
        for key, fixup in (("first", FIX1), ("last", FIX2)):
            for i in range(len(fixup)):
                changed = bytearray(fixup); changed[i] ^= 1
                with self.subTest(record=key, byte=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(opening(**{key:bytes(changed)}), "convert_", BINDINGS)
        for options in ({"cut":170}, {"cut":172}, {"offset":170}, {"offset":172},
                        {"last":b""}, {"last":FIX2+FIX2}, {"first":FIX1[:-4]},
                        {"order":(0,1,3,2,4,5)}, {"order":(0,1,2,4,3,5)}):
            with self.subTest(options=options), self.assertRaises(ValueError):
                extract_mixed_leaf(opening(**options), "convert_", BINDINGS)

    def test_open_call_repetition_and_distinct_helper_identities(self):
        for key in ("symbol", "define", "target_source"):
            bad = [dict(item) for item in BINDINGS]; bad[3][key] = "different"
            with self.subTest(repeated=key), self.assertRaises(ValueError):mixed32_bindings(bad)
            for i in (0,1,4,5,6):
                bad = [dict(item) for item in BINDINGS]; bad[i][key] = bad[2][key]
                with self.subTest(index=i, alias=key), self.assertRaises(ValueError):mixed32_bindings(bad)
        for i in range(7):
            bad = [dict(item) for item in BINDINGS]; bad[i]["kind"] = "abs32"
            with self.subTest(kind=i), self.assertRaises(ValueError):mixed32_bindings(bad)

    def test_wrapper_and_unlink_complete_single_records(self):
        for code, sites in ((OPEN_SHARED_TEMPLATE, (("rel32",7),("rel32",20))),
                            (RELEASE_SLOT_TEMPLATE, (("abs32",5),("rel32",29)))):
            blob, bindings, fixup = single_leaf(code, sites)
            self.assertEqual(extract_mixed_leaf(blob,"convert_",bindings).data, code)
            for i in range(len(code)):
                changed = bytearray(code); changed[i] ^= 1
                bad, _, _ = single_leaf(bytes(changed), sites)
                with self.subTest(size=len(code), code=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(bad,"convert_",bindings)
            for i in range(len(fixup)):
                changed = bytearray(fixup); changed[i] ^= 1
                with self.subTest(size=len(code), fixup=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(blob.replace(record(0x9d,fixup),record(0x9d,bytes(changed))),"convert_",bindings)


if __name__ == "__main__":
    unittest.main()
