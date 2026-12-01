"""Accept only the observed line-reader TARGET-frame call and complete body."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_leaf, extract_relocatable_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record

CODE = bytes.fromhex("51565589e583ec045089d68b530c83e23080630ccf8955fc89c24e85f67e1689d8e80000000089c183f8ff7408880a4280f90a75e583f9ff75143b55f87406f6430c207409c745f800000000eb03c602008b55fc8b45f809530c89ec5d5e59c3")
BINDING = [dict(offset=34, symbol="reader_", define="READER", target_source="src/game/reader.asm")]

def line_object(**changes):
    args = dict(code=CODE, fixup=bytes.fromhex("a4225601"), external="reader_")
    args.update(changes)
    blob = absolute(**args)
    result, at, segment = [], 0, 0
    while at < len(blob):
        length = int.from_bytes(blob[at+1:at+3], "little") + 3
        data = blob[at+3:at+length-1]
        if blob[at] == 0x99:
            segment += 1
            data = bytes([0x29 if segment == 1 else 0xa9]) + data[1:]
        result.append(record(blob[at], data))
        at += length
    return b"".join(result)

def changed_segment(number, *, attribute=None, overlay=None):
    blob = line_object()
    result, at, segment = [], 0, 0
    while at < len(blob):
        length = int.from_bytes(blob[at+1:at+3], "little") + 3
        data = bytearray(blob[at+3:at+length-1])
        if blob[at] == 0x99:
            segment += 1
            if segment == number:
                if attribute is not None:
                    data[0] = attribute
                if overlay is not None:
                    data[-1] = overlay
        result.append(record(blob[at], bytes(data)))
        at += length
    return b"".join(result)

class LineReaderRecordsTests(unittest.TestCase):
    def test_complete_template_and_bound_destination(self):
        fragment = extract_relocatable_leaf(line_object(), "convert_", BINDING)
        self.assertEqual(fragment.data, CODE)
        self.assertEqual(fragment.bind({"READER": -120})[34:38], (-158).to_bytes(4, "little", signed=True))
        self.assertEqual(fragment.data, CODE)
        with self.assertRaises(ValueError):
            extract_leaf(line_object(), "convert_")

    def test_every_instruction_byte_and_addend_are_pinned(self):
        for site in range(len(CODE)):
            changed = bytearray(CODE)
            changed[site] ^= 1
            with self.subTest(site=site), self.assertRaises(ValueError):
                extract_relocatable_leaf(line_object(code=bytes(changed)), "convert_", BINDING)
        for code in (CODE[:-1], CODE+b"\x90"):
            with self.assertRaises(ValueError):
                extract_relocatable_leaf(line_object(code=code), "convert_", BINDING)

    def test_each_segment_attribute_and_overlay_are_observed(self):
        for segment in range(1, 6):
            for attribute in ((0x49, 0xa9) if segment == 1 else (0x29, 0x89)):
                with self.subTest(segment=segment, attribute=attribute), self.assertRaises(ValueError):
                    extract_relocatable_leaf(changed_segment(segment, attribute=attribute), "convert_", BINDING)
            # Synthetic LNAMES index 10 names DGROUP; an overlay must be empty.
            with self.subTest(segment=segment, overlay=10), self.assertRaises(ValueError):
                extract_relocatable_leaf(changed_segment(segment, overlay=10), "convert_", BINDING)

    def test_fixup_site_class_frame_target_count_and_symbol(self):
        for fixup in (None, "a4215601", "e4225601", "a422160201", "a4225602", "a4225601a4225601"):
            value = bytes.fromhex(fixup) if fixup is not None else None
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(line_object(fixup=value), "convert_", BINDING)
        for changes in (dict(external="other_"), dict(group=b"\x0a"), dict(public_type=b"\x01"),
                        dict(extra=record(0xb0,b"\0")), dict(extra=record(0x8c,b"\0"))):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                extract_relocatable_leaf(line_object(**changes), "convert_", BINDING)
        for changes in (dict(offset=33), dict(symbol="other_")):
            with self.assertRaises(ValueError):
                extract_relocatable_leaf(line_object(), "convert_", [dict(BINDING[0], **changes)])

if __name__ == "__main__":
    unittest.main()
