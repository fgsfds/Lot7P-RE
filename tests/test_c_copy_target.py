"""Copy-target resolver primitives with a stubbed LE parser; no DOS execution."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c
from omf_leaf import Mixed32Binding, Mixed32Fragment

COPY = bytes.fromhex("51565789c789d689d9068cd88ec05789c8c1e902f2a58ac880e103f2a45f0789f85f5e59c3")
TARGETS = {("retail-1.00", "LAART000.DAT"):153025,
           ("retail-1.00", "LTART000.DAT"):120986,
           ("patched-1994-11-04", "LAART000.DAT"):152684,
           ("patched-1994-11-04", "LTART000.DAT"):120933}


def fixture(target):
    blob = bytearray(target+64)
    blob[target:target+len(COPY)] = COPY
    layout = SimpleNamespace(code_size=len(blob), code_pages=(len(blob)+4095)//4096)
    pages = [[] for _ in range(layout.code_pages)]
    return blob, layout, pages


class CopyTargetTests(unittest.TestCase):
    def test_independent_coordinates_and_complete_body(self):
        for edition, target in TARGETS.items():
            blob, layout, pages = fixture(target)
            with self.subTest(edition=edition), patch.object(qualify_c, "parse", return_value=(layout,pages,0)):
                self.assertEqual(qualify_c.copy_bytes_target(blob, *edition), target)
                for i in range(len(COPY)):
                    changed = bytearray(blob)
                    changed[target+i] ^= 1
                    with self.subTest(byte=i), self.assertRaises(ValueError):
                        qualify_c.copy_bytes_target(changed, *edition)

    def test_code_file_offset_does_not_change_the_logical_target(self):
        edition,target=next(iter(TARGETS.items()))
        blob,layout,pages=fixture(target)
        for file_offset in (1,4096,109056):
            shifted=bytes([0xcc])*file_offset+blob
            with self.subTest(file_offset=file_offset),patch.object(qualify_c,"parse",return_value=(layout,pages,file_offset)):
                self.assertEqual(qualify_c.copy_bytes_target(shifted,*edition),target)
        shifted=bytearray(bytes(4096)+blob)
        shifted[target:target+len(COPY)]=COPY
        shifted[4096+target:4096+target+len(COPY)]=bytes(len(COPY))
        with patch.object(qualify_c,"parse",return_value=(layout,pages,4096)),self.assertRaises(ValueError):
            qualify_c.copy_bytes_target(shifted,*edition)

    def test_bounds_and_every_intersecting_fixup(self):
        edition, target = next(iter(TARGETS.items()))
        blob, layout, pages = fixture(target)
        cases = [(blob,SimpleNamespace(code_size=target+36,code_pages=layout.code_pages)),
                 (blob,SimpleNamespace(code_size=layout.code_size,code_pages=target//4096)),
                 (blob[:target+36],layout)]
        for data, shape in cases:
            with self.subTest(shape=shape), patch.object(qualify_c,"parse",return_value=(shape,pages,0)), self.assertRaises(ValueError):
                qualify_c.copy_bytes_target(data,*edition)
        for relative in range(-3,len(COPY)):
            changed = [list(p) for p in pages]
            address = target+relative
            changed[address//4096].append((address%4096,2,10,2))
            with self.subTest(relative=relative), patch.object(qualify_c,"parse",return_value=(layout,changed,0)), self.assertRaises(ValueError):
                qualify_c.copy_bytes_target(blob,*edition)
        changed = [list(p) for p in pages]
        address=target+len(COPY)
        changed[address//4096].append((address%4096,2,10,4))
        with patch.object(qualify_c,"parse",return_value=(layout,changed,0)):
            self.assertEqual(qualify_c.copy_bytes_target(blob,*edition),target)
        with self.assertRaises(ValueError):
            qualify_c.copy_bytes_target(None,*edition)

    def test_canonical_call_identity_and_independent_definition(self):
        edition, target = next(iter(TARGETS.items()))
        blob,layout,pages=fixture(target)
        binding=dict(kind="rel32",offset=112,symbol="lot7p_copy_bytes_",define="COPY_BYTES",target_source="src/game/copy_bytes.asm")
        def resolve(item,definitions):
            fragment=Mixed32Fragment(bytes(120),(Mixed32Binding(**item),))
            return qualify_c.mixed_leaf_targets(fragment,{"fields":[]},{},None,target-100,*edition,definitions,blob)
        with patch.object(qualify_c,"parse",return_value=(layout,pages,0)):
            result=resolve(binding,{"COPY_BYTES":100})
            self.assertEqual(result[2][0]["code_offset"],target)
            for key,value in (("kind","abs32"),("symbol","other_"),("define","OTHER"),
                              ("target_source","src/game/../game/copy_bytes.asm")):
                with self.subTest(key=key),self.assertRaises(ValueError):
                    resolve(dict(binding,**{key:value}),{"COPY_BYTES":100,"OTHER":100})
            with self.assertRaises(ValueError):
                resolve(binding,{"COPY_BYTES":101})


if __name__ == "__main__":
    unittest.main()
