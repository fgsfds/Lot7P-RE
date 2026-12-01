"""Validate the complete arithmetic module before excluding its companion."""
from pathlib import Path
import sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (VOICE_ADDRESS_HALF_PUBLIC,VOICE_ADDRESS_HALF_TEMPLATE,
                     voice_address_half_record_shape,extract_leaf,extract_data_leaf)
from test_c_leaf_omf import record
SHAPE=voice_address_half_record_shape()

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class VoiceAddressHalfTests(unittest.TestCase):
    def test_whole_37_byte_module_returns_only_complete_28_byte_entry(self):
        self.assertEqual(len(SHAPE),25);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        self.assertEqual(len(SHAPE[20][1])-5,37)
        self.assertEqual(extract_leaf(module(),VOICE_ADDRESS_HALF_PUBLIC),VOICE_ADDRESS_HALF_TEMPLATE)
        self.assertEqual(len(VOICE_ADDRESS_HALF_TEMPLATE),28)
        self.assertFalse(any(t in (0x8c,0x9d) for t,d in SHAPE))

    def test_every_fixed_record_byte_including_unplaced_companion_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_leaf(module(shape),VOICE_ADDRESS_HALF_PUBLIC)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_leaf(module(shape),VOICE_ADDRESS_HALF_PUBLIC)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),VOICE_ADDRESS_HALF_PUBLIC)
        b=bytearray(module());b[-1]^=1
        for blob in (bytes(b),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_leaf(blob,VOICE_ADDRESS_HALF_PUBLIC)

    def test_unrecognized_public_and_data_extractor_do_not_accept_special_shape(self):
        for symbol in ('other_','lot7p_voice_address_half_end_'):
            with self.assertRaises(ValueError):extract_leaf(module(),symbol)
        with self.assertRaises(ValueError):extract_data_leaf(module(),VOICE_ADDRESS_HALF_PUBLIC)
