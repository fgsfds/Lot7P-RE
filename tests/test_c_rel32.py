"""Qualified external relative leaves must bind exactly or remain rejected."""

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_leaf, extract_relocatable_leaf
from test_c_leaf_omf import record

BINDING = [dict(offset=1, symbol="target_", define="TARGET", target_source="src/game/target.asm")]


def forward(fixup=bytes.fromhex("a401160201"), code=b"\xe9\0\0\0\0",
            between=b"", extra=b"", frame_members=b"", external="target_", public_type=b"\0"):
    names = b"\0\x04CODE\x04DATA\x03BSS\x04FLAT\x06DGROUP\x05_TEXT"
    segment = b"\x29"+len(code).to_bytes(4, "little")+b"\x07\x02\x01"
    public = b"\x02\x01\x08forward_\0\0\0\0"+public_type
    ext = bytes([len(external)])+external.encode("ascii")+b"\0"
    return (record(0x80, b"\x06LEAF.C") + record(0x96, names) + record(0x99, segment) +
            record(0x9a, b"\x06") + record(0x9a, b"\x05"+frame_members) +
            record(0x8c, ext) + record(0xa1, b"\x01\0\0\0\0"+code) + between +
            record(0x9d, fixup) + extra + record(0x91, public) + record(0x8a, b"\0"))


class RelativeTailJumpTests(unittest.TestCase):
    def test_exact_signed_binding_and_immutable_template(self):
        fragment = extract_relocatable_leaf(forward(), "forward_", BINDING)
        self.assertEqual(fragment.bind(["-DTARGET=650"]), bytes.fromhex("e985020000"))
        self.assertEqual(fragment.bind({"TARGET": -1}), bytes.fromhex("e9faffffff"))
        self.assertEqual(fragment.data, b"\xe9\0\0\0\0")

    def test_qualified_seed_call_and_rejected_variants(self):
        code = bytes.fromhex("5289c2e80000000085c0740289105ac3")
        binding = [dict(BINDING[0], offset=4)]
        blob = forward(code=code, fixup=bytes.fromhex("a404160201"))
        fragment = extract_relocatable_leaf(blob, "forward_", binding)
        self.assertEqual(fragment.bind({"TARGET": -42}),
                         bytes.fromhex("5289c2e8ceffffff85c0740289105ac3"))
        with self.assertRaises(ValueError):
            extract_leaf(blob, "forward_")
        for fixup in ("a405160201", "e404160201", "a404160202", "a404160201a404160201"):
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(code=code, fixup=bytes.fromhex(fixup)),
                                         "forward_", binding)
        for changed in (code[:4]+b"\x01"+code[5:], code[:3]+b"\xe9"+code[4:],
                        code[:-1], code+b"\x90"):
            with self.subTest(code=changed), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(code=changed, fixup=bytes.fromhex("a404160201")),
                                         "forward_", binding)
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(blob, "forward_", BINDING)

    def test_qualified_generator_and_rejected_variants(self):
        code = bytes.fromhex("52e80000000085c0741869106d4ec64181c239300000891089d0c1e81025ff7f00005ac3")
        binding = [dict(BINDING[0], offset=2)]
        blob = forward(code=code, fixup=bytes.fromhex("a402160201"))
        fragment = extract_relocatable_leaf(blob, "forward_", binding)
        self.assertEqual(fragment.bind({"TARGET": -6}),
                         code[:2]+bytes.fromhex("f4ffffff")+code[6:])
        self.assertEqual(fragment.data, code)
        with self.assertRaises(ValueError):
            extract_leaf(blob, "forward_")
        for fixup in ("a401160201", "e402160201", "a402160101", "a402160201a402160201"):
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(code=code, fixup=bytes.fromhex(fixup)),
                                         "forward_", binding)
        for changed in (code[:2]+b"\x01"+code[3:], code[:1]+b"\xe9"+code[2:],
                        code[:12]+b"\x00"+code[13:], code[:-1], code+b"\x90"):
            with self.subTest(code=changed), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(code=changed, fixup=bytes.fromhex("a402160201")),
                                         "forward_", binding)
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(blob, "forward_", [dict(binding[0], offset=3)])

    def test_reject_undeclared_public_types_in_qualified_modules(self):
        for public_type in (b"\x01", b"\x80\x81", b"\x80", b""):
            with self.subTest(type=public_type), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(public_type=public_type), "forward_", BINDING)

    def test_default_leaf_still_rejects_external_fixups(self):
        with self.assertRaises(ValueError):
            extract_leaf(forward(), "forward_")

    def test_reject_unqualified_location_frame_target_and_threads(self):
        for payload in ("e401160201", "a001160201", "a40112020100000000",
                        "a401160101", "a401160202", "4401", "a404160201"):
            with self.subTest(payload=payload), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(fixup=bytes.fromhex(payload)), "forward_", BINDING)

    def test_reject_nonzero_addend_call_opcode_and_wrong_shape(self):
        for code in (b"\xe9\1\0\0\0", b"\xe8\0\0\0\0", b"\x90\xe9\0\0\0\0"):
            with self.subTest(code=code), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(code=code), "forward_", BINDING)

    def test_reject_missing_extra_nonimmediate_or_nonflat_fixups(self):
        cases = [forward(fixup=b""), forward(extra=record(0x9d, bytes.fromhex("a401160201"))),
                 forward(between=record(0x88, b"\0\0")), forward(frame_members=b"\xff\1")]
        for blob in cases:
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_relocatable_leaf(blob, "forward_", BINDING)

    def test_reject_wrong_external_site_and_duplicate_bindings(self):
        with self.assertRaises(ValueError):
            extract_relocatable_leaf(forward(external="wrong_"), "forward_", BINDING)
        for declarations in ([], BINDING+BINDING, [dict(BINDING[0], offset=0)]):
            with self.subTest(declarations=declarations), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(), "forward_", declarations)

    def test_reject_missing_ambiguous_and_out_of_range_definitions(self):
        fragment = extract_relocatable_leaf(forward(), "forward_", BINDING)
        for definitions in ([], ["-DTARGET=1", "-DTARGET=2"], {"TARGET": 1 << 40}):
            with self.subTest(definitions=definitions), self.assertRaises(ValueError):
                fragment.bind(definitions)

    def test_reject_duplicate_empty_external_and_public_records(self):
        for extra in (record(0x8c, b""), record(0x91, b"\x02\x01")):
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(extra=extra), "forward_", BINDING)

    def test_reject_missing_duplicate_and_malformed_module_headers(self):
        good = forward()
        header = record(0x80, b"\x06LEAF.C")
        for blob in (good[len(header):], header+good,
                     record(0x80, b"")+good[len(header):],
                     record(0x80, b"\x08short")+good[len(header):],
                     record(0x80, b"\0")+good[len(header):]):
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_relocatable_leaf(blob, "forward_", BINDING)

    def test_reject_malformed_comments_only_in_opt_in_mode(self):
        for payload in (b"", b"\0"):
            with self.subTest(payload=payload), self.assertRaises(ValueError):
                extract_relocatable_leaf(forward(extra=record(0x88, payload)), "forward_", BINDING)
        # Preserve the old no-fixup API rather than broadening this mode's scope.
        from test_c_leaf_omf import leaf
        self.assertEqual(extract_leaf(leaf(extra=record(0x88, b"\0")), "leaf_"), b"\x31\xc0\xc3")


if __name__ == "__main__":
    unittest.main()
