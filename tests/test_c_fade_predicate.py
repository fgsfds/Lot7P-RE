"""Mutation checks for the complete legacy flat absolute leaf and its DATA anchor."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (FADE_PREDICATE_TEMPLATE,fade_record_shape,extract_absolute_leaf,
                     extract_leaf,Abs32Fragment,Abs32Binding)
from qualify_c import fade_task_target,absolute_leaf_targets
from test_c_leaf_omf import record

BINDING=[dict(offset=2,symbol='_lot7p_music_fade_task',define='MUSIC_FADE_TASK',
              target_source='src/game/cancel_music_fade.asm')]
SHAPE=fade_record_shape('predicate_',BINDING[0]['symbol'])
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class FadePredicateTests(unittest.TestCase):
    def test_exact_flat_absolute_leaf_and_variable_timestamp(self):
        f=extract_absolute_leaf(module(),'predicate_',BINDING)
        self.assertEqual(f.data,FADE_PREDICATE_TEMPLATE)
        self.assertEqual(f.bind({'MUSIC_FADE_TASK':7244})[2:6],(7244).to_bytes(4,'little'))
        shape=list(SHAPE);t,d=shape[4];shape[4]=(t,d[:2]+b'\xff'*4+d[6:])
        self.assertEqual(extract_absolute_leaf(module(shape),'predicate_',BINDING).data,f.data)
        with self.assertRaises(ValueError):extract_leaf(module(),'predicate_')

    def test_every_fixed_record_byte_is_pinned(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                changed=bytearray(data);changed[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(changed))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_absolute_leaf(module(shape),'predicate_',BINDING)

    def test_missing_duplicate_reordered_and_extra_records_fail(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.subTest(record=i),self.assertRaises(ValueError):
                    extract_absolute_leaf(module(shape),'predicate_',BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.subTest(extra=tag),self.assertRaises(ValueError):
                extract_absolute_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),'predicate_',BINDING)
        shape=list(SHAPE);shape[21],shape[22]=shape[22],shape[21]
        with self.assertRaises(ValueError):extract_absolute_leaf(module(shape),'predicate_',BINDING)

    def test_corrupt_truncated_trailing_and_wrong_binding_fail(self):
        blob=module();bad=bytearray(blob);bad[5]^=1
        for data in (bytes(bad),blob[:-1],blob+b'\0'):
            with self.assertRaises(ValueError):extract_absolute_leaf(data,'predicate_',BINDING)
        for binding in ([dict(BINDING[0],offset=1)],BINDING*2,[],[dict(BINDING[0],offset=36)]):
            with self.assertRaises(ValueError):extract_absolute_leaf(blob,'predicate_',binding)


def anchor_fixture(slot=16):
    key=('unit','unit.exe');start=64
    field=dict(symbol='MUSIC_FADE_TASK',target=2,width=2,delta=None,sites=[4,23])
    edition=dict(version=key[0],name=key[1],values={'MUSIC_FADE_TASK':slot},calls={'REMOVE_TASK':100})
    row=dict(source='cancel_music_fade',size=30,offset=start,fields=[field],editions=[edition])
    raw=bytearray.fromhex('53528b150000000085d2740f89d031dbe800000000891d000000005a5bc3')
    raw[4:8]=raw[23:27]=slot.to_bytes(4,'little');raw[17:21]=(79).to_bytes(4,'little')
    blob=bytearray(8192);blob[start:start+30]=raw
    layout=SimpleNamespace(code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    pages=[[(68,2,slot,2),(87,2,slot,2)],[]]
    return key,bytes(blob),layout,pages,row

class FadeAnchorTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,row,key=('unit','unit.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}), \
             patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4)}), \
             patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]), \
             patch('qualify_c.parse',return_value=(layout,pages,0)):
            return fade_task_target(blob,*key)

    def test_complete_writer_and_stored_or_bss_pointer(self):
        for slot in (16,4100):
            key,blob,layout,pages,row=anchor_fixture(slot)
            self.assertEqual(self.resolve(blob,layout,pages,row,key),slot)

    def test_reject_writer_opcode_operand_initial_state_and_slot_bounds(self):
        key,blob,layout,pages,row=anchor_fixture()
        for at in (64,68,87,4096+16):
            bad=bytearray(blob);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):
                self.resolve(bytes(bad),layout,pages,row,key)
        for slot in (17,8192):
            key,blob,layout,pages,row=anchor_fixture(slot)
            with self.subTest(slot=slot),self.assertRaises(ValueError):
                self.resolve(blob,layout,pages,row,key)

    def test_reject_wrong_duplicate_and_boundary_intersecting_fixups(self):
        key,blob,layout,pages,row=anchor_fixture()
        cases=[[[ (68,1,16,2),(87,2,16,2)],[]],
               [[(68,2,16,4),(87,2,16,2)],[]],
               [pages[0]+[pages[0][0]],[]],
               [pages[0]+[(63,2,16,2)],[]],
               [pages[0],[(15,2,16,2)]]]
        for bad in cases:
            with self.subTest(pages=bad),self.assertRaises(ValueError):
                self.resolve(blob,layout,bad,row,key)

    def test_predicate_requires_canonical_anchor_field_and_destination(self):
        binding=Abs32Binding(**BINDING[0]);f=Abs32Fragment(FADE_PREDICATE_TEMPLATE,(binding,))
        field=dict(symbol='MUSIC_FADE_TASK',target=2,width=2,delta=None,sites=[2])
        row=dict(fields=[field]);edition=dict(values={'MUSIC_FADE_TASK':16})
        with patch('qualify_c.fade_task_target',return_value=16):
            expected,evidence=absolute_leaf_targets(f,row,edition,None,0,'unit','unit.exe',{})
            self.assertEqual(expected,{2:(2,16,2)});self.assertEqual(evidence[0]['target_object'],2)
            for changed in (dict(field,width=4),dict(field,target=1),dict(field,sites=[3])):
                with self.assertRaises(ValueError):absolute_leaf_targets(f,dict(fields=[changed]),edition,None,0,'unit','unit.exe',{})
            with self.assertRaises(ValueError):absolute_leaf_targets(f,row,dict(values={'MUSIC_FADE_TASK':20}),None,0,'unit','unit.exe',{})
            with self.assertRaises(ValueError):absolute_leaf_targets(f,row,edition,None,0,'unit','unit.exe',{'MUSIC_FADE_TASK':20})
