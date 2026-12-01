"""Strict temporary-name OMF contracts; fixtures do not execute DOS runtime code."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import TEMP_NAME_TEMPLATE, extract_mixed_leaf, mixed32_bindings
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals

BINDINGS = [dict(kind="rel32", offset=site, symbol="seed_" if i == 0 else "hex_",
                 define="SEED" if i == 0 else "HEX",
                 target_source="src/game/seed.asm" if i == 0 else "src/game/hex.asm")
            for i, site in enumerate((9, 38, 62, 75))]
FIXUP = bytes.fromhex("a4095601a4265602a43e5602a44b5602")


def leaf(code=TEMP_NAME_TEMPLATE, fixup=FIXUP, names=("seed_", "hex_")):
    base = absolute(code=code, fixup=fixup, external="placeholder_")
    return base.replace(externals(("placeholder_",)), externals(names))


class TempNameObjectTests(unittest.TestCase):
    def test_complete_leaf_and_all_calls(self):
        fragment = extract_mixed_leaf(leaf(), "convert_", BINDINGS)
        self.assertEqual(fragment.data, TEMP_NAME_TEMPLATE)
        bound = fragment.bind({"SEED": 35569, "HEX": -12})
        for i, site in enumerate((9, 38, 62, 75)):
            target = 35569 if i == 0 else -12
            self.assertEqual(site+4+int.from_bytes(bound[site:site+4], "little", signed=True), target)

    def test_every_code_and_fixup_byte_is_pinned(self):
        for i in range(len(TEMP_NAME_TEMPLATE)):
            changed = bytearray(TEMP_NAME_TEMPLATE); changed[i] ^= 1
            with self.subTest(code=i), self.assertRaises(ValueError):
                extract_mixed_leaf(leaf(code=bytes(changed)), "convert_", BINDINGS)
        for i in range(len(FIXUP)):
            changed = bytearray(FIXUP); changed[i] ^= 1
            with self.subTest(fixup=i), self.assertRaises(ValueError):
                extract_mixed_leaf(leaf(fixup=bytes(changed)), "convert_", BINDINGS)
        for bad in (b"", FIXUP[:-4], FIXUP+FIXUP[:4]):
            with self.subTest(fixup=bad), self.assertRaises(ValueError):
                extract_mixed_leaf(leaf(fixup=bad), "convert_", BINDINGS)

    def test_identity_groups_and_operand_schema_are_pinned(self):
        for key in ("symbol", "define", "target_source"):
            for index in range(1, 4):
                changed = [dict(item) for item in BINDINGS]
                changed[index][key] = "different"
                with self.subTest(index=index, key=key), self.assertRaises(ValueError):
                    mixed32_bindings(changed)
            changed = [dict(item) for item in BINDINGS]
            changed[0][key] = changed[1][key]
            with self.subTest(alias=key), self.assertRaises(ValueError):
                mixed32_bindings(changed)
        for index in range(4):
            for key, value in (("kind", "abs32"), ("offset", BINDINGS[index]["offset"]+1)):
                changed = [dict(item) for item in BINDINGS]; changed[index][key] = value
                with self.subTest(index=index, key=key), self.assertRaises(ValueError):
                    mixed32_bindings(changed)
        for names in (("hex_", "seed_"), ("seed_", "other_"), ("seed_", "hex_", "extra_")):
            with self.subTest(externals=names), self.assertRaises(ValueError):
                extract_mixed_leaf(leaf(names=names), "convert_", BINDINGS)


if __name__ == "__main__":
    unittest.main()
