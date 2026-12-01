"""Reject changed whole objects and independent music query/error anchors."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import START_FADE_TEMPLATE,start_fade_record_shape,mixed32_bindings,extract_mixed_leaf,extract_leaf
from qualify_c import music_query_or_error_target,fade_tick_pointer_target
from test_c_leaf_omf import record
from test_c_cancel_fade import tick_fixture
ENTRY=REPLACEMENTS['src/game/start_music_fade.asm'];BINDING=ENTRY['mixed32']
SHAPE=start_fade_record_shape(ENTRY['symbol'],mixed32_bindings(BINDING))
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class StartFadeObjectTests(unittest.TestCase):
    def test_entire_split_module_and_all_operands(self):
        f=extract_mixed_leaf(module(),ENTRY['symbol'],BINDING)
        self.assertEqual(f.data,START_FADE_TEMPLATE);self.assertEqual(len(f.data),200)
        self.assertEqual(len(SHAPE),30)
        self.assertEqual([len(d)-5 for t,d in SHAPE if t==0xa1],[151,49])
        values={b['define']:4096+i*256 for i,b in enumerate(BINDING)};bound=f.bind(values)
        for b in BINDING:
            at=b['offset'];value=int.from_bytes(bound[at:at+4],'little',signed=b['kind']=='rel32')
            self.assertEqual(value+(at+4 if b['kind']=='rel32' else 0),values[b['define']])
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_record_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)

    def test_missing_extra_reordered_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)
        shape=list(SHAPE);shape[21],shape[24]=shape[24],shape[21]
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),ENTRY['symbol'],BINDING)
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,ENTRY['symbol'],BINDING)

    def test_repeated_and_distinct_binding_identities(self):
        for at in (2,12):
            for key,value in (('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm')):
                b=copy.deepcopy(BINDING);b[at][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(b)
        for key in ('symbol','define'):
            b=copy.deepcopy(BINDING);b[4][key]=b[1][key]
            with self.assertRaises(ValueError):mixed32_bindings(b)


def fixture(error):
    key=('unit','music.exe');start=64;target=128+(0x558 if error else 0x4e4)
    site=12 if error else 2;size=20 if error else 16;field='MUSIC_ERROR' if error else 'MUSIC_DEVICE'
    e=dict(version=key[0],name=key[1],values={field:32},calls={('FUNCTION_2BB60' if error else 'FUNCTION_2BAEC'):target-start})
    row=dict(source='reset_music_error' if error else 'get_music_control',size=size,offset=start,fields=[dict(symbol=field,target=2,width=2,delta=None,sites=[site])],editions=[e])
    container=dict(source='audio_backend_dispatch_2b608',size=2365,offset=128,editions=[dict(version=key[0],name=key[1])])
    code=bytearray.fromhex('52e80000000031d231c08915000000005ac38bc0' if error else '833d00000000ff0f850000000031c0c3');operand=2 if error else 9
    code[site:site+4]=(32).to_bytes(4,'little');code[operand:operand+4]=(target-start-operand-4).to_bytes(4,'little',signed=True)
    blob=bytearray(8192);blob[start:start+size]=code;blob[target:target+2]=bytes.fromhex('5357' if error else '5352')
    return key,bytes(blob),SimpleNamespace(code_size=4096,data_size=8192),[[(start+site,2,32,2)],[]],[row,container],target

class StartFadeAnchorTests(unittest.TestCase):
    def resolve(self,error,blob,layout,pages,rows,key=('unit','music.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch('qualify_c.parse',return_value=(layout,pages,0)):
            return music_query_or_error_target(blob,*key,error=error)

    def test_getter_and_error_independently_anchored(self):
        for error in (False,True):
            key,blob,layout,pages,rows,target=fixture(error)
            self.assertEqual(self.resolve(error,blob,layout,pages,rows,key),32 if error else target)

    def test_all_wrapper_bytes_entries_and_metadata_rejected(self):
        for error in (False,True):
            key,blob,layout,pages,rows,target=fixture(error)
            for at in list(range(64,64+rows[0]['size']))+[target,target+1]:
                b=bytearray(blob);b[at]^=1
                with self.subTest(error=error,byte=at),self.assertRaises(ValueError):self.resolve(error,bytes(b),layout,pages,rows,key)
            for change in ('call','slot','fields','size','container'):
                r=copy.deepcopy(rows);e=r[0]['editions'][0]
                if change=='call':e['calls'][next(iter(e['calls']))]+=4
                elif change=='slot':e['values'][next(iter(e['values']))]=33
                elif change=='fields':r[0]['fields'][0]['width']=4
                elif change=='size':e['size']=r[0]['size']-1
                else:r[1]['offset']+=4
                with self.assertRaises(ValueError):self.resolve(error,blob,layout,pages,r,key)

    def test_relocation_width_object_duplicates_overlaps_and_missing_rejected(self):
        for error in (False,True):
            key,blob,layout,pages,rows,target=fixture(error);at=pages[0][0][0]
            for p in ([[(at,2,32,4)],[]],[[(at,1,32,2)],[]],[pages[0]*2,[]],[pages[0]+[(63,2,32,2)],[]],[[],[]]):
                with self.assertRaises(ValueError):self.resolve(error,blob,layout,p,rows,key)

    def test_tick_exposes_independent_state_targets(self):
        key,blob,layout,pages,row=tick_fixture()
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.parse',return_value=(layout,pages,0)):
            state=fade_tick_pointer_target(blob,*key,return_state=True)
            self.assertEqual(state['FADE_STEP'],(4596,4));self.assertEqual(len(state),5)
