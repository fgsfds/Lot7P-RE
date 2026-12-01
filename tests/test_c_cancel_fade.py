"""Pin cancellation's flat mixed relocations and its independent complete tick."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (CANCEL_FADE_TEMPLATE,cancel_fade_record_shape,extract_mixed_leaf,
                     extract_leaf,mixed32_bindings)
from qualify_c import fade_tick_pointer_target,FADE_TICK_TEMPLATE,FADE_TICK_FIELDS
from test_c_leaf_omf import record

BINDING=[dict(kind='abs32',offset=4,symbol='_lot7p_music_fade_task',define='MUSIC_FADE_TASK',target_source='src/game/music_fade_tick.asm'),
         dict(kind='rel32',offset=17,symbol='lot7p_remove_task_',define='REMOVE_TASK',target_source='src/game/remove_task.asm'),
         dict(kind='abs32',offset=23,symbol='_lot7p_music_fade_task',define='MUSIC_FADE_TASK',target_source='src/game/music_fade_tick.asm')]
SHAPE=cancel_fade_record_shape('cancel_','_lot7p_music_fade_task','lot7p_remove_task_')
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class CancelFadeObjectTests(unittest.TestCase):
    def test_exact_three_operand_binding(self):
        f=extract_mixed_leaf(module(),'cancel_',BINDING)
        self.assertEqual(f.data,CANCEL_FADE_TEMPLATE)
        b=f.bind({'MUSIC_FADE_TASK':7244,'REMOVE_TASK':894})
        self.assertEqual(b[4:8],b[23:27]);self.assertEqual(int.from_bytes(b[4:8],'little'),7244)
        self.assertEqual(int.from_bytes(b[17:21],'little',signed=True)+21,894)
        with self.assertRaises(ValueError):extract_leaf(module(),'cancel_')

    def test_every_fixed_record_byte_and_frame_is_pinned(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                changed=bytearray(data);changed[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(changed))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_mixed_leaf(module(shape),'cancel_',BINDING)

    def test_missing_duplicate_extra_and_reordered_records_fail(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.subTest(record=i),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'cancel_',BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.subTest(tag=tag),self.assertRaises(ValueError):
                extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),'cancel_',BINDING)
        shape=list(SHAPE);shape[19],shape[20]=shape[20],shape[19]
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'cancel_',BINDING)

    def test_timestamp_corruption_and_binding_identities(self):
        shape=list(SHAPE);t,d=shape[4];shape[4]=(t,d[:2]+b'\xff'*4+d[6:])
        self.assertEqual(extract_mixed_leaf(module(shape),'cancel_',BINDING).data,CANCEL_FADE_TEMPLATE)
        b=module();bad=bytearray(b);bad[5]^=1
        for blob in (bytes(bad),b[:-1],b+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,'cancel_',BINDING)
        for key,value in (('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm')):
            binding=copy.deepcopy(BINDING);binding[2][key]=value
            with self.assertRaises(ValueError):mixed32_bindings(binding)


def tick_fixture():
    key=('unit','tick.exe');start=64;slot=16
    edition=dict(version=key[0],name=key[1],values={'MUSIC_FADE_TASK':slot},calls={'SET_MUSIC_CONTROL':400,'REMOVE_TASK':500})
    row=dict(source='music_fade_tick',offset=start,size=104,fields=copy.deepcopy(FADE_TICK_FIELDS),editions=[edition])
    code=bytearray(FADE_TICK_TEMPLATE);fixups=[]
    for f in FADE_TICK_FIELDS:
        target=slot if f['delta'] is None else f['delta']
        for site in f['sites']:
            code[site:site+4]=target.to_bytes(4,'little');fixups.append((start+site,2,target,f['width']))
    for target,sites in ((400,(42,91)),(500,(49,))):
        for site in sites:code[site:site+4]=(target-site-4).to_bytes(4,'little',signed=True)
    blob=bytearray(8192);blob[start:start+104]=code
    layout=SimpleNamespace(code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    return key,bytes(blob),layout,[fixups,[]],row

class CancelFadeTickAnchorTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,row,key=('unit','tick.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}), \
             patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}), \
             patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]), \
             patch('qualify_c.parse',return_value=(layout,pages,0)):
            return fade_tick_pointer_target(blob,*key)

    def test_complete_tick_pointer_anchor(self):
        key,blob,layout,pages,row=tick_fixture();self.assertEqual(self.resolve(blob,layout,pages,row,key),16)

    def test_reject_all_tick_bytes_calls_fields_and_initial_pointer(self):
        key,blob,layout,pages,row=tick_fixture()
        for at in list(range(64,168))+[4096+16]:
            changed=bytearray(blob);changed[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(changed),layout,pages,row,key)

    def test_reject_wrong_width_target_duplicates_and_overlaps(self):
        key,blob,layout,pages,row=tick_fixture();f=pages[0][0]
        cases=[[(f[0],1,f[2],f[3])]+pages[0][1:],[(f[0],f[1],f[2],2)]+pages[0][1:],pages[0]+[f],pages[0]+[(63,2,16,2)]]
        for fixups in cases:
            with self.assertRaises(ValueError):self.resolve(blob,layout,[fixups,[]],row,key)
        with self.assertRaises(ValueError):self.resolve(blob,layout,[pages[0],[(15,2,16,2)]],row,key)

    def test_reject_metadata_and_bounds_changes(self):
        key,blob,layout,pages,row=tick_fixture()
        for change in ('fields','slot','size','call'):
            r=copy.deepcopy(row)
            if change=='fields':r['fields'][0]['delta']+=4
            elif change=='slot':r['editions'][0]['values']['MUSIC_FADE_TASK']=17
            elif change=='size':r['editions'][0]['size']=103
            else:r['editions'][0]['calls'].pop('REMOVE_TASK')
            with self.subTest(change=change),self.assertRaises(ValueError):self.resolve(blob,layout,pages,r,key)
        small=copy.copy(layout);small.data_size=4652
        with self.assertRaises(ValueError):self.resolve(blob,small,pages,row,key)
