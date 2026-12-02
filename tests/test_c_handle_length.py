"""Pin the complete file-length module and its repeated seek binding."""
from pathlib import Path
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (HANDLE_LENGTH_PUBLIC,HANDLE_LENGTH_TEMPLATE,
                     handle_length_record_shape,extract_mixed_leaf,extract_leaf)
from build_c import REPLACEMENTS
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/handle_length.asm'];BINDING=ENTRY['mixed32']
SHAPE=handle_length_record_shape()

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class HandleLengthTests(unittest.TestCase):
    def test_full_module_and_all_three_signed_displacements(self):
        self.assertEqual(len(SHAPE),23);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        f=extract_mixed_leaf(module(),HANDLE_LENGTH_PUBLIC,BINDING)
        self.assertEqual(f.data,HANDLE_LENGTH_TEMPLATE);self.assertEqual(len(f),61)
        b=f.bind({'SEEK_HANDLE':116})
        for site in (15,36,49):self.assertEqual(int.from_bytes(b[site:site+4],'little',signed=True),116-site-4)
        with self.assertRaises(ValueError):extract_leaf(module(),HANDLE_LENGTH_PUBLIC)

    def test_every_fixed_record_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_mixed_leaf(module(shape),HANDLE_LENGTH_PUBLIC,BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),HANDLE_LENGTH_PUBLIC,BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),HANDLE_LENGTH_PUBLIC,BINDING)
        b=bytearray(module());b[-1]^=1
        for blob in (bytes(b),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,HANDLE_LENGTH_PUBLIC,BINDING)

    def test_canonical_public_and_each_repeated_binding_required(self):
        with self.assertRaises(ValueError):extract_mixed_leaf(module(),'other_',BINDING)
        for i in range(3):
            for key,value in (('kind','abs32'),('offset',BINDING[i]['offset']+1),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')):
                b=copy.deepcopy(BINDING);b[i][key]=value
                with self.subTest(binding=i,key=key),self.assertRaises(ValueError):extract_mixed_leaf(module(),HANDLE_LENGTH_PUBLIC,b)
        for i in range(3):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(),HANDLE_LENGTH_PUBLIC,BINDING[:i]+BINDING[i+1:])
