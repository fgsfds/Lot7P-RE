"""Pin the full reset module and independent error/backend targets."""
from pathlib import Path
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (reset_music_record_shape,mixed32_bindings,extract_mixed_leaf,extract_leaf,
                     RESET_MUSIC_TEMPLATE,Mixed32Fragment,Mixed32Binding)
from qualify_c import fade_state_targets,music_query_or_error_target,mixed_leaf_targets
from test_c_leaf_omf import record
from test_c_fade_tick_module import producer_fixture
from test_c_start_fade import fixture
ENTRY=REPLACEMENTS['src/game/reset_music_error.asm'];BINDING=ENTRY['mixed32']
SHAPE=reset_music_record_shape(ENTRY['symbol'],mixed32_bindings(BINDING))
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class ResetMusicObjectTests(unittest.TestCase):
    def test_whole_module_excludes_only_fixed_companion(self):
        f=extract_mixed_leaf(module(),ENTRY['symbol'],BINDING)
        self.assertEqual(len(SHAPE),27);self.assertEqual(f.data,RESET_MUSIC_TEMPLATE)
        self.assertEqual(SHAPE[21][1][5:],RESET_MUSIC_TEMPLATE+bytes.fromhex('31c0c3'))
        bound=f.bind({'FUNCTION_2BB60':30000,'MUSIC_ERROR':7240})
        self.assertEqual(int.from_bytes(bound[2:6],'little',signed=True)+6,30000)
        self.assertEqual(int.from_bytes(bound[12:16],'little'),7240)
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_record_and_companion_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                changed=bytearray(data);changed[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(changed))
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

class ResetMusicAnchorTests(unittest.TestCase):
    def test_error_target_comes_from_complete_producer(self):
        key,blob,layout,pages,row=producer_fixture()
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.parse',return_value=(layout,pages,0)),patch('qualify_c.fade_task_target',return_value=16):
            self.assertEqual(fade_state_targets(blob,*key,return_error=True),36)

    def test_stop_backend_result_is_canonical_interior(self):
        key,blob,layout,pages,rows,target=fixture(True)
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch('qualify_c.parse',return_value=(layout,pages,0)):
            self.assertEqual(music_query_or_error_target(blob,*key,error=True,return_backend=True),target)

    def test_canonical_binding_rejects_self_error_anchor_and_wrong_backend(self):
        bindings=mixed32_bindings(BINDING)
        row=dict(source='reset_music_error',fields=[dict(symbol='MUSIC_ERROR',target=2,width=2,delta=None,sites=[12])])
        with patch('qualify_c.fade_state_targets',return_value=7240),patch('qualify_c.music_query_or_error_target',return_value=30000):
            out=mixed_leaf_targets(Mixed32Fragment(RESET_MUSIC_TEMPLATE,bindings),row,{'values':{'MUSIC_ERROR':7240}},None,100,'unit','music.exe',{'FUNCTION_2BB60':29900})
            self.assertEqual(out[0],{12:(2,7240,2)});self.assertEqual(out[2][0]['code_offset'],30000)
            for index,key,value in ((0,'symbol','other'),(0,'target_source','src/game/reset_music_error.asm'),(1,'symbol','_other'),(1,'target_source','src/game/reset_music_error.asm'),(1,'kind','rel32')):
                bad=list(bindings);d=vars(bad[index]).copy();d[key]=value;bad[index]=Mixed32Binding(**d)
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(RESET_MUSIC_TEMPLATE,tuple(bad)),row,{'values':{'MUSIC_ERROR':7240}},None,100,'unit','music.exe',{'FUNCTION_2BB60':29900})
            for defines in ({'FUNCTION_2BB60':30000},{'FUNCTION_2BB60':29900,'MUSIC_ERROR':7244}):
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(RESET_MUSIC_TEMPLATE,bindings),row,{'values':{'MUSIC_ERROR':7240}},None,100,'unit','music.exe',defines)
