"""Validate the whole compiler context before placing the complete IRQ callback."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (mixed32_bindings,tick_module_record_shape,extract_mixed_leaf,extract_leaf,
                     FADE_TICK_TEMPLATE,FADE_TICK_END_CODE)
from qualify_c import fade_state_targets,START_FADE_FIELDS,music_backend_control_target,mixed_leaf_targets
from omf_leaf import Mixed32Fragment
from test_c_leaf_omf import record

ROLES=[('abs32',8,'_lot7p_fade_step','FADE_STEP','start_music_fade'),
 ('abs32',14,'_lot7p_fade_accumulator','FADE_ACCUMULATOR','start_music_fade'),
 ('abs32',22,'_lot7p_fade_ticks','FADE_TICKS_REMAINING','start_music_fade'),
 ('abs32',28,'_lot7p_fade_accumulator','FADE_ACCUMULATOR','start_music_fade'),
 ('abs32',37,'_lot7p_fade_target','FADE_TARGET','start_music_fade'),
 ('rel32',42,'lot7p_backend_set_music_control_','SET_MUSIC_CONTROL','audio_backend_dispatch_2b608'),
 ('rel32',49,'lot7p_remove_task_','REMOVE_TASK','remove_task'),
 ('abs32',55,'_lot7p_music_fade_task','MUSIC_FADE_TASK','cancel_music_fade'),
 ('abs32',63,'_lot7p_fade_last','FADE_LAST_VALUE','start_music_fade'),
 ('abs32',77,'_lot7p_fade_ticks','FADE_TICKS_REMAINING','start_music_fade'),
 ('abs32',86,'_lot7p_fade_last','FADE_LAST_VALUE','start_music_fade'),
 ('rel32',91,'lot7p_backend_set_music_control_','SET_MUSIC_CONTROL','audio_backend_dispatch_2b608')]
BINDING=[dict(kind=k,offset=o,symbol=s,define=d,target_source='src/game/'+t+'.asm') for k,o,s,d,t in ROLES]
SHAPE=tick_module_record_shape('tick_',mixed32_bindings(BINDING))
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class FadeTickModuleTests(unittest.TestCase):
    def test_full_module_excludes_only_the_pinned_companion(self):
        self.assertEqual(SHAPE[21][1][5:],FADE_TICK_TEMPLATE+FADE_TICK_END_CODE)
        f=extract_mixed_leaf(module(),'tick_',BINDING)
        self.assertEqual(len(f.data),104);self.assertEqual(f.data,FADE_TICK_TEMPLATE)
        values={name:0x1000+256*i for i,name in enumerate(dict.fromkeys(b['define'] for b in BINDING))}
        bound=f.bind(values)
        for b in BINDING:
            actual=int.from_bytes(bound[b['offset']:b['offset']+4],'little',signed=b['kind']=='rel32')
            if b['kind']=='rel32':actual+=b['offset']+4
            self.assertEqual(actual,values[b['define']])
        with self.assertRaises(ValueError):extract_leaf(module(),'tick_')

    def test_every_fixed_record_byte_including_companion_is_pinned(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                d=bytearray(data);d[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(d))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'tick_',BINDING)
        shape=list(SHAPE);t,d=shape[22];shape[22]=(t,d+bytes.fromhex('e466160201'))
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'tick_',BINDING)

    def test_missing_duplicate_extra_or_reordered_records_fail(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.subTest(record=i),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'tick_',BINDING)
        for tag in (0x8c,0x9d,0x91,0xa1,0xa3,0xb0):
            with self.subTest(tag=tag),self.assertRaises(ValueError):
                extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),'tick_',BINDING)
        shape=list(SHAPE);shape[21],shape[22]=shape[22],shape[21]
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'tick_',BINDING)

    def test_timestamp_and_repeated_identity_contracts(self):
        shape=list(SHAPE);t,d=shape[4];shape[4]=(t,d[:2]+b'\xff'*4+d[6:])
        self.assertEqual(extract_mixed_leaf(module(shape),'tick_',BINDING).data,FADE_TICK_TEMPLATE)
        for i in (3,9,10,11):
            for key in ('symbol','define','target_source'):
                b=copy.deepcopy(BINDING);b[i][key]='other'
                with self.assertRaises(ValueError):mixed32_bindings(b)


PRODUCER_TEMPLATE=bytes.fromhex('535156575589c38b0d0000000085c97411740f89c831ffe800000000893d0000000085db7d0431c0eb0289d83dff0000007e05b8ff0000008b2d0000000089c183fdff750431dbeb07e80000000089c3be1900000089d0c1fa1ff7fe89ca29daa300000000c1e20789c689d0c1fa1ff7fe891d00000000890d00000000c1e30731c9891d00000000bb01000000ba28000000a300000000b800000000e800000000a30000000085c07511c7050000000004000000b8feffffffeb07e80000000031c05d5f5e595bc3')
def producer_fixture():
    key=('unit','fade.exe');start=256
    edition=dict(version=key[0],name=key[1],values={'MUSIC_FADE_TASK':16,'MUSIC_DEVICE':32,'MUSIC_ERROR':36},
                 calls={'REMOVE_TASK':500,'GET_MUSIC_CONTROL':600,'CREATE_TASK':700,'ACTIVATE_TASKS':800})
    row=dict(source='start_music_fade',offset=start,size=200,fields=copy.deepcopy(START_FADE_FIELDS),editions=[edition])
    code=bytearray(PRODUCER_TEMPLATE);fixups=[]
    for f in START_FADE_FIELDS:
        target=(edition['values'][f['symbol']] if f['delta'] is None else
                (start if f['target']==1 else 0)+f['delta'])
        for site in f['sites']:
            code[site:site+4]=target.to_bytes(4,'little');fixups.append((start+site,f['target'],target,f['width']))
    for name,site in (('REMOVE_TASK',24),('GET_MUSIC_CONTROL',74),('CREATE_TASK',157),('ACTIVATE_TASKS',188)):
        code[site:site+4]=(edition['calls'][name]-site-4).to_bytes(4,'little',signed=True)
    blob=bytearray(8192);blob[start:start+200]=code
    layout=SimpleNamespace(code_size=4096,data_size=8192)
    return key,bytes(blob),layout,[fixups,[]],row

class FadeProducerTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,row,key=('unit','fade.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}), \
             patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}), \
             patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]), \
             patch('qualify_c.parse',return_value=(layout,pages,0)), \
             patch('qualify_c.fade_task_target',return_value=16):
            return fade_state_targets(blob,*key)

    def test_complete_independent_producer(self):
        key,blob,layout,pages,row=producer_fixture();r=self.resolve(blob,layout,pages,row,key)
        self.assertEqual(r['FADE_STEP'],(4596,4));self.assertEqual(len(r),5)

    def test_every_producer_byte_is_checked(self):
        key,blob,layout,pages,row=producer_fixture()
        for at in range(256,456):
            changed=bytearray(blob);changed[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(changed),layout,pages,row,key)

    def test_joint_operand_and_relocation_change_and_duplicate_fail(self):
        key,blob,layout,pages,row=producer_fixture();changed=bytearray(blob);site=256+147
        changed[site:site+4]=(4600).to_bytes(4,'little');fixups=[(s,o,4600 if s==site else v,w) for s,o,v,w in pages[0]]
        with self.assertRaises(ValueError):self.resolve(bytes(changed),layout,[fixups,[]],row,key)
        for fixups in (pages[0]+[pages[0][0]],pages[0]+[(255,2,16,2)],[(s,o,v,4) if s==265 else (s,o,v,w) for s,o,v,w in pages[0]]):
            with self.assertRaises(ValueError):self.resolve(blob,layout,[fixups,[]],row,key)

    def test_metadata_and_object_bounds(self):
        key,blob,layout,pages,row=producer_fixture()
        for field in ('fields','size','calls'):
            r=copy.deepcopy(row)
            if field=='fields':r['fields'][6]['delta']+=4
            elif field=='size':r['editions'][0]['size']=199
            else:r['editions'][0]['calls'].pop('CREATE_TASK')
            with self.assertRaises(ValueError):self.resolve(blob,layout,pages,r,key)
        small=copy.copy(layout);small.data_size=4652
        with self.assertRaises(ValueError):self.resolve(blob,small,pages,row,key)


def backend_fixture():
    key=('unit','backend.exe');start=64;target=128+0x488
    e=dict(version=key[0],name=key[1],values={'MUSIC_DEVICE':32},calls={'FUNCTION_2BA90':target-start})
    wrapper=dict(source='set_music_control',size=32,offset=start,
                 fields=[dict(symbol='MUSIC_DEVICE',target=2,width=2,delta=None,sites=[20])],editions=[e])
    container=dict(source='audio_backend_dispatch_2b608',size=2365,offset=128,
                   editions=[dict(version=key[0],name=key[1])])
    code=bytearray.fromhex('85c07d0231c03dff0000007c05b8ff000000833d00000000ff0f8500000000c3')
    code[20:24]=(32).to_bytes(4,'little');code[27:31]=(target-start-31).to_bytes(4,'little',signed=True)
    blob=bytearray(8192);blob[start:start+32]=code;blob[target:target+3]=bytes.fromhex('535152')
    return key,bytes(blob),SimpleNamespace(code_size=4096,data_size=8192),[[(84,2,32,2)],[]],[wrapper,container],target

class MusicBackendTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,rows,key=('unit','backend.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}), \
             patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}), \
             patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows), \
             patch('qualify_c.parse',return_value=(layout,pages,0)):
            return music_backend_control_target(blob,*key)

    def test_backend_is_the_wrapper_tail_destination(self):
        key,blob,layout,pages,rows,target=backend_fixture()
        self.assertEqual(self.resolve(blob,layout,pages,rows,key),target)
        self.assertNotEqual(target,rows[0]['offset'])

    def test_wrapper_entry_metadata_and_fixup_mutations_fail(self):
        key,blob,layout,pages,rows,target=backend_fixture()
        for at in list(range(64,96))+list(range(target,target+3)):
            bad=bytearray(blob);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(bad),layout,pages,rows,key)
        for bad in ([[(84,2,32,4)],[]],[pages[0]*2,[]],[pages[0]+[(63,2,32,2)],[]]):
            with self.assertRaises(ValueError):self.resolve(blob,layout,bad,rows,key)
        for change in ('target','device','container'):
            r=copy.deepcopy(rows)
            if change=='target':r[0]['editions'][0]['calls']['FUNCTION_2BA90']+=4
            elif change=='device':r[0]['editions'][0]['values']['MUSIC_DEVICE']=33
            else:r[1]['offset']+=4
            with self.assertRaises(ValueError):self.resolve(blob,layout,pages,r,key)

    def test_call_binding_rejects_public_wrapper_and_wrong_destination(self):
        binding=mixed32_bindings(BINDING)[5]
        f=Mixed32Fragment(FADE_TICK_TEMPLATE,(binding,))
        row=dict(source='music_fade_tick',fields=[]);edition={}
        with patch('qualify_c.music_backend_control_target',return_value=1288):
            _,_,r=mixed_leaf_targets(f,row,edition,None,0,'unit','backend.exe',{'SET_MUSIC_CONTROL':1288})
            self.assertEqual(r[0]['code_offset'],1288)
            with self.assertRaises(ValueError):mixed_leaf_targets(f,row,edition,None,0,'unit','backend.exe',{'SET_MUSIC_CONTROL':64})
            bad=copy.deepcopy(BINDING);bad[5]['target_source']='src/game/set_music_control.asm'
            f=Mixed32Fragment(FADE_TICK_TEMPLATE,(type(binding)(**bad[5]),))
            with self.assertRaises(ValueError):mixed_leaf_targets(f,row,edition,None,0,'unit','backend.exe',{'SET_MUSIC_CONTROL':1288})
