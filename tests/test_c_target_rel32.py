"""Qualify the observed Watcom 9.01 TARGET-frame relative wrapper."""
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c
from omf_leaf import (extract_leaf, extract_relocatable_leaf, Rel32Fragment, Rel32Binding)
from test_c_abs32 import absolute
from test_c_leaf_omf import record

CODE = bytes.fromhex("5189d183fb0a750a85c07d06f7d8c6022d42e80000000089c859c3")
BINDING = [dict(offset=19, symbol="unsigned_", define="UNSIGNED",
                target_source="src/game/unsigned.asm")]


def wrapper(**kwargs):
    return absolute(code=CODE, fixup=b"\xa4\x13\x56\x01", external="unsigned_", **kwargs)


def stream_object(**kwargs):
    blob = absolute(group=bytes.fromhex("0aff02ff03ff04"), **kwargs)
    records, cursor, segments = [], 0, 0
    while cursor < len(blob):
        length = int.from_bytes(blob[cursor+1:cursor+3], "little") + 3
        if blob[cursor] == 0x99:
            segments += 1
        if not (blob[cursor] == 0x99 and segments == 5):
            records.append(blob[cursor:cursor+length])
        cursor += length
    return b"".join(records)


class TargetFrameRelativeTests(unittest.TestCase):
    def test_stream_emitter_target_frame_and_rejections(self):
        code = bytes.fromhex("5389c389d08b13e800000000ff43105bc3")
        binding = [dict(offset=8, symbol="writer_", define="WRITER",
                        target_source="src/game/writer.asm")]
        blob = stream_object(code=code, fixup=bytes.fromhex("a4085601"), external="writer_")
        fragment = extract_relocatable_leaf(blob, "convert_", binding)
        self.assertEqual(fragment.data, code)
        with_bss = absolute(code=code, fixup=bytes.fromhex("a4085601"), external="writer_")
        self.assertEqual(extract_relocatable_leaf(with_bss, "convert_", binding).data, code)
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(absolute(code=code, fixup=bytes.fromhex("a4085601"),
                                              external="writer_", group=b"\x0a"), "convert_", binding)
        self.assertEqual(fragment.bind({"WRITER": 100})[8:12], (88).to_bytes(4, "little"))
        with self.assertRaises(ValueError):
            extract_leaf(blob, "convert_")
        for fixup in ("a4095601", "e4085601", "a4085602", "a408160201", "a4085601a4085601"):
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(stream_object(code=code, fixup=bytes.fromhex(fixup),
                                                  external="writer_"), "convert_", binding)
        for changed in (code+b"\x90", code[:8]+b"\x01"+code[9:], b"\x90"+code[1:]):
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                extract_relocatable_leaf(stream_object(code=changed, fixup=bytes.fromhex("a4085601"),
                                                  external="writer_"), "convert_", binding)

    def test_variadic_scanner_stack_wrapper(self):
        code = bytes.fromhex("53525589e583ec048b45108d5d18895dfc8b55148d5dfce80000000089ec5d5a5bc3")
        binding = [dict(offset=24, symbol="scanner_", define="SCANNER",
                        target_source="src/game/scanner.asm")]
        blob = absolute(code=code, fixup=bytes.fromhex("a4185601"), external="scanner_")
        fragment = extract_relocatable_leaf(blob, "convert_", binding)
        self.assertEqual(fragment.data, code)
        self.assertEqual(fragment.bind({"SCANNER": 100})[24:28], (72).to_bytes(4, "little"))
        for fixup in ("a4175601", "e4185601", "a4185602", "a4185601a4185601"):
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(absolute(code=code, fixup=bytes.fromhex(fixup),
                                                       external="scanner_"), "convert_", binding)
        for changed in (code+b"\x90", code[:24]+b"\x01"+code[25:]):
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                extract_relocatable_leaf(absolute(code=changed, fixup=bytes.fromhex("a4185601"),
                                                       external="scanner_"), "convert_", binding)

    def test_exact_wrapper_binding_and_immutable_template(self):
        fragment = extract_relocatable_leaf(wrapper(), "convert_", BINDING)
        self.assertEqual(len(fragment), 27)
        self.assertEqual(fragment.bind({"UNSIGNED": -79})[19:23], (-102).to_bytes(4, "little", signed=True))
        self.assertEqual(fragment.data, CODE)
        with self.assertRaises(ValueError):
            extract_leaf(wrapper(), "convert_")

    def test_reject_wrong_site_mode_frame_target_and_multiple_fixups(self):
        for fixup in (b"\xa4\x12\x56\x01", b"\xe4\x13\x56\x01",
                      b"\xa4\x13\x16\x02\x01", b"\xa4\x13\x56\x02",
                      b"\xa4\x13\x56\x01"*2):
            blob = absolute(code=CODE, fixup=fixup, external="unsigned_")
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(blob, "convert_", BINDING)
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(absolute(code=CODE, fixup=None, external="unsigned_"),
                                     "convert_", BINDING)

    def test_reject_changed_instructions_addends_symbols_and_linker_work(self):
        changed = bytearray(CODE)
        changed[19] = 1
        cases = [absolute(code=bytes(changed), fixup=b"\xa4\x13\x56\x01", external="unsigned_"),
                 absolute(code=CODE+b"\x90", fixup=b"\xa4\x13\x56\x01", external="unsigned_"),
                 absolute(code=CODE, fixup=b"\xa4\x13\x56\x01", external="wrong_"),
                 wrapper(group=b"\x0a"), wrapper(public_type=b"\x01")]
        cases += [wrapper(extra=record(tag, b"\0")) for tag in (0x8c, 0x9d, 0xb0, 0xa3)]
        for blob in cases:
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_relocatable_leaf(blob, "convert_", BINDING)

    def test_relative_operand_bounds_range_and_definition_validation(self):
        for offset in (-1, 24, True):
            fragment = Rel32Fragment(CODE, (Rel32Binding(offset, "unsigned_", "UNSIGNED", "src/game/unsigned.asm"),))
            with self.subTest(offset=offset), self.assertRaises(ValueError):
                fragment.bind({"UNSIGNED": -79})
        fragment = extract_relocatable_leaf(wrapper(), "convert_", BINDING)
        for definitions in ({}, {"UNSIGNED": True}, {"UNSIGNED": (1 << 31)+23},
                            [], ["-DUNSIGNED=-79", "-DUNSIGNED=-78"]):
            with self.subTest(definitions=definitions), self.assertRaises(ValueError):
                fragment.bind(definitions)


class RelativeTargetQualificationTests(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root/"release").mkdir()
        self.fragment = extract_relocatable_leaf(wrapper(), "convert_", BINDING)
        blob = bytes(100)+self.fragment.bind({"UNSIGNED": -79})
        (self.root/"release/game").write_bytes(blob)
        edition = dict(version="release", name="game", calls={"UNSIGNED": -79})
        rows = [dict(source="signed", size=27, offset=100, fields=[], editions=[edition]),
                dict(source="unsigned", size=79, offset=21, fields=[], editions=[edition]),
                dict(source="other_unsigned", size=79, offset=0, fields=[], editions=[edition])]
        entries = {"src/game/signed.asm": {},
                   "src/game/unsigned.asm": dict(symbol="unsigned_"),
                   "src/game/other_unsigned.asm": dict(symbol="unsigned_")}
        self.pages = [[]]
        values = {"ENGINE_HELPER_LAYOUTS": rows, "REPLACEMENTS": entries,
                  "MAP_LOAD_LAYOUT": {("release", "game"): (0, 0, 0, 0x40c4)},
                  "TARGETS": {("release", "game"): hashlib.sha256(blob).hexdigest()}}
        for name, value in values.items():
            patcher = patch.object(qualify_c, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = patch.object(qualify_c, "parse", side_effect=lambda blob: (None, self.pages, 0))
        patcher.start()
        self.addCleanup(patcher.stop)

    def qualify(self, fragment=None):
        return qualify_c.qualify(self.root, {"src/game/signed.asm": fragment or self.fragment})

    def test_correct_callee_recorded_without_le_relocations(self):
        row, = self.qualify()
        self.assertEqual(row["le_fixups"], [])
        self.assertEqual(row["omf_rel32_targets"][0]["code_offset"], 21)

    def test_wrong_source_identity_and_intersecting_loader_writes_rejected(self):
        binding = Rel32Binding(19, "unsigned_", "UNSIGNED", "src/game/other_unsigned.asm")
        with self.assertRaisesRegex(ValueError, "different routine"):
            self.qualify(Rel32Fragment(CODE, (binding,)))
        self.pages = [[(99, 1, 0, 2)]]
        with self.assertRaisesRegex(ValueError, "intersects"):
            self.qualify()


if __name__ == "__main__":
    unittest.main()
