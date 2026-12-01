"""Pin the complete framed-call object and canonical platform target."""
from pathlib import Path
from unittest.mock import patch
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_FRAME_CALL_TEMPLATE,VOICE_FRAME_CALL_PUBLIC,voice_frame_call_record_shape,fade_record_shape,
                     extract_mixed_leaf,extract_leaf,mixed32_bindings,Mixed32Fragment,Mixed32Binding)
from qualify_c import mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/music_operation_320a8.asm'];BINDING=ENTRY['mixed32']
SHAPE=voice_frame_call_record_shape(ENTRY['symbol'],BINDING[0]['symbol'])
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class VoiceFrameModuleTests(unittest.TestCase):
    def test_whole_module_and_fixed_flat_call_context(self):
        f=extract_mixed_leaf(module(),VOICE_FRAME_CALL_PUBLIC,BINDING)
        self.assertEqual(len(SHAPE),25);self.assertEqual(f.data,VOICE_FRAME_CALL_TEMPLATE);self.assertEqual(len(f),12)
        self.assertEqual(int.from_bytes(f.bind({'FUNCTION_37378':21200})[4:8],'little',signed=True)+8,21200)
        with self.assertRaises(ValueError):extract_leaf(module(),VOICE_FRAME_CALL_PUBLIC)

    def test_every_fixed_record_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),VOICE_FRAME_CALL_PUBLIC,BINDING)

    def test_missing_duplicate_extra_corrupt_and_other_public_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),VOICE_FRAME_CALL_PUBLIC,BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),VOICE_FRAME_CALL_PUBLIC,BINDING)
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,VOICE_FRAME_CALL_PUBLIC,BINDING)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(),'other_',BINDING)

    def test_five_segment_sibling_is_rejected(self):
        shape=fade_record_shape(VOICE_FRAME_CALL_PUBLIC,BINDING[0]['symbol'])
        shape[8]=(0x99,bytes.fromhex('690c000000070201'))
        shape[21]=(0xa1,b'\1'+bytes(4)+VOICE_FRAME_CALL_TEMPLATE)
        shape[22]=(0x9d,bytes.fromhex('a404160201'))
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),VOICE_FRAME_CALL_PUBLIC,BINDING)

    def test_canonical_platform_symbol_source_and_call_definition(self):
        b=mixed32_bindings(BINDING)[0];row=dict(source='music_operation_320a8',fields=[])
        target=dict(source='runtime_platform_37378',offset=256,size=106,fields=[],editions=[dict(version='unit',name='voice.exe')])
        mapping=(0,0,0,0x40c4,0,0,0)
        with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[target]):
            out=mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(b,)),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_37378':192})
            self.assertEqual(out[2][0]['code_offset'],256)
            for key,value in (('symbol','other'),('target_source','src/game/other.asm'),('define','OTHER')):
                d=vars(b).copy();d[key]=value
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(Mixed32Binding(**d),)),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_37378':192})
            with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(b,)),row,{},mapping,64,'unit','voice.exe',{'FUNCTION_37378':256})
