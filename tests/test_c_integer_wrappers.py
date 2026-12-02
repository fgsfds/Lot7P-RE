"""Pin both conversion entries and the shared call/return module in full."""
from pathlib import Path
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (INTEGER_WRAPPER_PUBLIC,INTEGER_WRAPPER_SIGNED_PUBLIC,
                     INTEGER_WRAPPER_TEMPLATE,integer_wrapper_record_shape,
                     extract_relocatable_leaf,extract_leaf)
from build_c import REPLACEMENTS
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/runtime_platform_3751e.asm'];BINDING=ENTRY['rel32']
SHAPE=integer_wrapper_record_shape()

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class IntegerWrapperTests(unittest.TestCase):
    def test_complete_two_public_module_and_shared_call_return(self):
        self.assertEqual(len(SHAPE),23);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        f=extract_relocatable_leaf(module(),INTEGER_WRAPPER_PUBLIC,BINDING)
        self.assertEqual(f.data,INTEGER_WRAPPER_TEMPLATE);self.assertEqual(len(f),18)
        self.assertEqual(int.from_bytes(f.bind({'FUNCTION_373F0':-302})[4:8],'little',signed=True),-310)
        self.assertEqual(f.data[10],0x51)
        self.assertEqual(18+int.from_bytes(f.data[17:18],'little',signed=True),3)
        with self.assertRaises(ValueError):extract_leaf(module(),INTEGER_WRAPPER_PUBLIC)

    def test_every_record_byte_including_both_publics_and_backward_jump_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_relocatable_leaf(module(shape),INTEGER_WRAPPER_PUBLIC,BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_relocatable_leaf(module(shape),INTEGER_WRAPPER_PUBLIC,BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),INTEGER_WRAPPER_PUBLIC,BINDING)
        b=bytearray(module());b[-1]^=1
        for blob in (bytes(b),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_relocatable_leaf(blob,INTEGER_WRAPPER_PUBLIC,BINDING)

    def test_special_shape_requires_canonical_primary_public_and_complete_binding(self):
        for symbol in ('other_',INTEGER_WRAPPER_SIGNED_PUBLIC):
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(),symbol,BINDING)
        for key,value in (('offset',3),('offset',5),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')):
            b=copy.deepcopy(BINDING);b[0][key]=value
            with self.subTest(key=key),self.assertRaises(ValueError):extract_relocatable_leaf(module(),INTEGER_WRAPPER_PUBLIC,b)
        with self.assertRaises(ValueError):extract_relocatable_leaf(module(),INTEGER_WRAPPER_PUBLIC,BINDING+BINDING)
