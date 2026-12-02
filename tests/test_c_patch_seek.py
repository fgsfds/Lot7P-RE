"""Pin the complete framed seek/error wrapper and unplaced companion."""
from pathlib import Path
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (PATCH_SEEK_PUBLIC,PATCH_SEEK_END_PUBLIC,PATCH_SEEK_TEMPLATE,
                     patch_seek_record_shape,extract_relocatable_leaf,extract_leaf)
from build_c import REPLACEMENTS
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/patch_file_seek.asm'];BINDING=ENTRY['rel32']
SHAPE=patch_seek_record_shape()

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class PatchSeekTests(unittest.TestCase):
    def test_complete_module_returns_only_28_byte_entry(self):
        self.assertEqual(len(SHAPE),27);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        self.assertEqual(len(SHAPE[21][1])-5,37)
        f=extract_relocatable_leaf(module(),PATCH_SEEK_PUBLIC,BINDING)
        self.assertEqual(f.data,PATCH_SEEK_TEMPLATE);self.assertEqual(len(f),28)
        self.assertEqual(int.from_bytes(f.bind({'SEEK_HANDLE':100})[4:8],'little',signed=True),92)
        with self.assertRaises(ValueError):extract_leaf(module(),PATCH_SEEK_PUBLIC)

    def test_every_fixed_record_byte_including_companion_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_relocatable_leaf(module(shape),PATCH_SEEK_PUBLIC,BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_relocatable_leaf(module(shape),PATCH_SEEK_PUBLIC,BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),PATCH_SEEK_PUBLIC,BINDING)
        b=bytearray(module());b[-1]^=1
        for blob in (bytes(b),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_relocatable_leaf(blob,PATCH_SEEK_PUBLIC,BINDING)

    def test_canonical_public_binding_and_primary_extent_required(self):
        for symbol in ('other_',PATCH_SEEK_END_PUBLIC):
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(),symbol,BINDING)
        for key,value in (('offset',3),('offset',5),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')):
            b=copy.deepcopy(BINDING);b[0][key]=value
            with self.subTest(key=key),self.assertRaises(ValueError):extract_relocatable_leaf(module(),PATCH_SEEK_PUBLIC,b)
        with self.assertRaises(ValueError):extract_relocatable_leaf(module(),PATCH_SEEK_PUBLIC,BINDING+BINDING)
