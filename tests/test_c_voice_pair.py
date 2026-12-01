"""Validate a complete conditional caller and its framed layout companion."""
from pathlib import Path
from unittest.mock import patch
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_PAIR_TEMPLATE,VOICE_PAIR_END_CODE,voice_pair_record_shape,
                     mixed32_bindings,extract_mixed_leaf,extract_leaf,Mixed32Fragment,Mixed32Binding)
from qualify_c import mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/music_operation_34000.asm'];BINDING=ENTRY['mixed32']
SHAPE=voice_pair_record_shape(ENTRY['symbol'],BINDING[0]['symbol'])
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class VoicePairObjectTests(unittest.TestCase):
    def test_full_module_and_identical_runtime_calls(self):
        f=extract_mixed_leaf(module(),ENTRY['symbol'],BINDING)
        self.assertEqual(len(SHAPE),27);self.assertEqual(len(f),32);self.assertEqual(f.data,VOICE_PAIR_TEMPLATE)
        self.assertEqual(SHAPE[21][1][5:],VOICE_PAIR_TEMPLATE+VOICE_PAIR_END_CODE)
        self.assertEqual(len(VOICE_PAIR_END_CODE),9)
        bound=f.bind({'FUNCTION_36EA4':11940})
        for at in (13,20):self.assertEqual(int.from_bytes(bound[at:at+4],'little',signed=True)+at+4,11940)
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_record_code_and_companion_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),ENTRY['symbol'],BINDING)
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,ENTRY['symbol'],BINDING)

    def test_both_calls_must_identify_the_same_helper(self):
        for key,value in (('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm')):
            b=copy.deepcopy(BINDING);b[1][key]=value
            with self.assertRaises(ValueError):mixed32_bindings(b)

    def test_canonical_platform_symbol_source_and_target(self):
        bindings=mixed32_bindings(BINDING);row=dict(source='music_operation_34000',fields=[])
        target=dict(source='runtime_platform_36ea4',offset=256,size=124,fields=[],editions=[dict(version='unit',name='voice.exe')])
        mapping=(0,0,0,0x40c4,0,0,0)
        with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[target]):
            out=mixed_leaf_targets(Mixed32Fragment(VOICE_PAIR_TEMPLATE,bindings),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_36EA4':192})
            self.assertEqual([x['code_offset'] for x in out[2]],[256,256])
            for index,key,value in ((0,'symbol','other'),(1,'target_source','src/game/other.asm'),(1,'define','OTHER')):
                b=list(bindings);d=vars(b[index]).copy();d[key]=value;b[index]=Mixed32Binding(**d)
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_PAIR_TEMPLATE,tuple(b)),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_36EA4':192})
            with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_PAIR_TEMPLATE,bindings),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_36EA4':256})
