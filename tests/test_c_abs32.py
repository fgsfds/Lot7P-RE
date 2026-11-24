"""Pin the observed CS absolute lookup without accepting arbitrary fixups."""
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import (extract_absolute_leaf, extract_leaf, extract_relocatable_leaf,
                      UNSIGNED_TEXT_TEMPLATE, template_bytes, Abs32Binding, Abs32Fragment)
from build_c import compile_replacements
from test_c_leaf_omf import record

BINDING = [dict(offset=36, symbol="_digits", define="DIGITS",
                target_source="src/game/late_digits.asm")]


def absolute(code=UNSIGNED_TEXT_TEMPLATE, fixup=b"\xe4\x24\x56\x01",
             external="_digits", group=b"\x0a\xff\x02\xff\x03\xff\x04\xff\x05",
             extra=b"", public_type=b"\0"):
    names = ["", "_TEXT", "CODE", "CONST", "DATA", "CONST2",
             "_DATA", "_BSS", "BSS", "DGROUP"]
    lnames = b"".join(bytes([len(s)])+s.encode() for s in names)
    segments = [(len(code), 2, 3), (0, 4, 5), (0, 6, 5), (0, 7, 5), (0, 8, 9)]
    definitions = b"".join(record(0x99, b"\x29"+size.to_bytes(4, "little")+
                                  bytes([name, kind, 1])) for size, name, kind in segments)
    return (record(0x80, b"\x06LEAF.C") + record(0x96, lnames) + definitions +
            record(0x9a, group) + record(0x8c, bytes([len(external)])+external.encode()+b"\0") +
            record(0xa1, b"\x01\0\0\0\0"+code) +
            (record(0x9d, fixup) if fixup is not None else b"") +
            record(0x91, b"\0\x01\x08convert_\0\0\0\0"+public_type) +
            extra + record(0x8a, b"\0"))


class AbsoluteLookupTests(unittest.TestCase):
    def test_complete_absolute_binding_and_template_immutability(self):
        fragment = extract_absolute_leaf(absolute(), "convert_", BINDING)
        code = fragment.bind({"DIGITS": 215454})
        self.assertEqual(len(code), 79)
        self.assertEqual(code[36:40], (215454).to_bytes(4, "little"))
        self.assertEqual(code[:36]+code[40:], UNSIGNED_TEXT_TEMPLATE[:36]+UNSIGNED_TEXT_TEMPLATE[40:])
        self.assertEqual(fragment.bind(["-DDIGITS=0xffffffff"])[36:40], b"\xff"*4)
        self.assertEqual(template_bytes(fragment), UNSIGNED_TEXT_TEMPLATE)
        with self.assertRaises(ValueError):
            extract_leaf(absolute(), "convert_")
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(absolute(), "convert_", [dict(BINDING[0], offset=4)])

    def test_reject_wrong_fixup_location_mode_frame_target_addend_and_missing_record(self):
        for fixup in (None, b"\xe4\x23\x56\x01", b"\xa4\x24\x56\x01",
                      b"\xe4\x24\x16\x02\x01", b"\xe4\x24\x56\x02",
                      b"\xe4\x24\x52\x01\0\0\0\0", b"\xe4\x24\x56\x01"*2):
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_absolute_leaf(absolute(fixup=fixup), "convert_", BINDING)
        changed = bytearray(UNSIGNED_TEXT_TEMPLATE)
        changed[36] = 1
        with self.assertRaises(ValueError):
            extract_absolute_leaf(absolute(code=bytes(changed)), "convert_", BINDING)

    def test_reject_other_instructions_public_types_symbols_groups_and_extra_linker_work(self):
        code = bytearray(UNSIGNED_TEXT_TEMPLATE)
        code[33] = 0x26  # ES instead of the original CS override
        cases = [absolute(code=bytes(code)), absolute(code=UNSIGNED_TEXT_TEMPLATE+b"\x90"),
                 absolute(public_type=b"\x01"), absolute(external="_other"),
                 absolute(group=b"\x0a")]
        cases += [absolute(extra=record(tag, b"\0")) for tag in (0x8c, 0x9d, 0xb0, 0xa3)]
        for blob in cases:
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_absolute_leaf(blob, "convert_", BINDING)

    def test_reject_invalid_targets_missing_or_ambiguous_definitions(self):
        fragment = extract_absolute_leaf(absolute(), "convert_", BINDING)
        for defines in ({}, {"DIGITS": -1}, {"DIGITS": 1 << 32}, {"DIGITS": True},
                        [], ["-DDIGITS=1", "-DDIGITS=2"]):
            with self.subTest(defines=defines), self.assertRaises(ValueError):
                fragment.bind(defines)

    def test_direct_fragment_binding_rejects_invalid_operand_bounds(self):
        for offset in (-1, 76, True):
            fragment = Abs32Fragment(UNSIGNED_TEXT_TEMPLATE,
                (Abs32Binding(offset, "_digits", "DIGITS", "src/game/late_digits.asm"),))
            with self.subTest(offset=offset), self.assertRaises(ValueError):
                fragment.bind({"DIGITS": 63})

    def test_reject_corruption_truncation_and_bytes_after_module_end(self):
        blob = absolute()
        bad = bytearray(blob)
        bad[5] ^= 1
        for changed in (bytes(bad), blob[:-1], blob+b"\0"):
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                extract_absolute_leaf(changed, "convert_", BINDING)

    def test_invalid_modes_and_declarations_fail_before_tools(self):
        invalid = [dict(rel32=BINDING, abs32=BINDING),
                   dict(abs32=BINDING, kind="data"),
                   dict(abs32=BINDING, storage="data", kind="data"),
                   dict(abs32=[dict(BINDING[0], offset=35)]), dict(abs32=[])]
        for entry in invalid:
            with TemporaryDirectory() as temp, patch("build_c.subprocess.run") as run:
                work = Path(temp)/"jobs"
                with self.subTest(entry=entry), self.assertRaises(ValueError):
                    compile_replacements(Path("missing"), Path("missing"), work, {"leaf.asm": entry})
                run.assert_not_called()
                self.assertFalse(work.exists())


if __name__ == "__main__":
    unittest.main()
