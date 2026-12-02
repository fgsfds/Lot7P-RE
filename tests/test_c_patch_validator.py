"""Validate the complete split validator object and independent text/code roles."""
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
from unittest.mock import patch
import copy,json,os,shutil,subprocess,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (PATCH_VALIDATOR_PUBLIC,PATCH_VALIDATOR_TEMPLATE,
                     patch_validator_record_shape,extract_mixed_leaf,extract_leaf)
from qualify_c import patch_validator_targets,mixed_leaf_targets
from verify import ENGINE_HELPER_LAYOUTS
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/validate_patch_file.asm'];BS=ENTRY['mixed32'];SHAPE=patch_validator_record_shape()
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class ValidatorObjectTests(unittest.TestCase):
    def test_complete_split_module_bindings_and_independent_resolution(self):
        f=extract_mixed_leaf(module(),PATCH_VALIDATOR_PUBLIC,BS)
        self.assertEqual(f.data,PATCH_VALIDATOR_TEMPLATE);self.assertEqual(len(f),232)
        self.assertEqual(len(SHAPE),29)
        self.assertEqual([(int.from_bytes(d[1:5],'little'),len(d)-5) for t,d in SHAPE if t==0xa1],[(0,145),(145,96)])
        row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='validate_patch_file'))
        targets={b['define']:400 for b in BS};targets.update(PATCH_FILE_ERROR=6000,PATCH_FILE_SIGNATURE=1017,PATCH_FILE_VERSION=1029)
        edition=dict(values={k:targets[k] for k in ('PATCH_FILE_ERROR','PATCH_FILE_SIGNATURE','PATCH_FILE_VERSION')})
        with patch('qualify_c.patch_validator_targets',return_value=targets):
            out=mixed_leaf_targets(f,row,edition,None,0,'unit','v.exe',dict(targets))
            self.assertEqual(len(out[0]),3);self.assertEqual(len(out[2]),10)
            for key in targets:
                bad=dict(targets);bad[key]+=1
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,edition,None,0,'unit','v.exe',bad)
        with self.assertRaises(ValueError):extract_leaf(module(),PATCH_VALIDATOR_PUBLIC)
        for i in range(len(BS)):
            bad=copy.deepcopy(BS);bad[i]['target_source']='src/game/other.asm'
            with self.assertRaises(ValueError):extract_mixed_leaf(module(),PATCH_VALIDATOR_PUBLIC,bad)

    def test_every_fixed_record_byte_including_companion_and_contexts_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),PATCH_VALIDATOR_PUBLIC,BS)

    def test_missing_duplicate_extra_records_and_other_public_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),PATCH_VALIDATOR_PUBLIC,BS)
        with self.assertRaises(ValueError):extract_mixed_leaf(module()+b'\0',PATCH_VALIDATOR_PUBLIC,BS)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(),'other_',BS)

NASM=os.environ.get('LOT7P_TEST_NASM') or shutil.which('nasm')
@unittest.skipUnless(NASM,'set LOT7P_TEST_NASM for runtime-string block fixtures')
class ValidatorAnchorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with TemporaryDirectory() as tmp:
            out=Path(tmp)/'strings.bin';subprocess.run([NASM,'-f','bin',str(ROOT/'src/game/runtime_strings.asm'),'-o',str(out)],check=True,capture_output=True)
            cls.strings=out.read_bytes()

    def fixture(self):
        b=bytearray(12288);b[64:268]=self.strings;b[4096+1017:4096+1029]=b'GF1PATCH110\0';b[4096+1029:4096+1033]=b'110\0'
        layout=SimpleNamespace(code_pages=1,code_size=4096)
        sources=[('patch_file_open',44),('patch_file_close',28),('patch_file_read',48),('compare_strings_words',161)]
        rows=[dict(source=s,size=n,offset=512+i*200,editions=[dict(version='unit',name='v.exe')]) for i,(s,n) in enumerate(sources)]
        m=dict(images=[dict(version='unit',program='v.exe',pieces=[dict(assembly=0,start=0,size=204,offset=64)])],assemblies=[dict(source='src/game/runtime_strings.asm',size=204)])
        return bytes(b),layout,[[] for _ in range(3)],rows,m

    def resolve(self,b,l,p,r,m):
        # Existing complete DOS/BSS and shared-data/table anchors are stubbed;
        # this fixture exercises their new string offsets and CODE placement.
        with patch('qualify_c.patch_io_targets',return_value={'error':6000}),patch('qualify_c.runtime_error_text_targets',return_value={'UNKNOWN_MUSIC_DEVICE_NAME':1000}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',r),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','v.exe'):(0,0,0,0x40c4)}),patch('qualify_c.Path') as paths:
            paths.return_value.with_name.return_value.read_text.return_value=json.dumps(m)
            return patch_validator_targets(b,'unit','v.exe')

    def test_complete_string_block_and_both_full_text_objects(self):
        b,l,p,r,m=self.fixture();out=self.resolve(b,l,p,r,m)
        self.assertEqual(out['COMPARE_STRING_LIMIT'],95);self.assertEqual(out['PATCH_FILE_SIGNATURE'],1017);self.assertEqual(out['PATCH_FILE_VERSION'],1029)

    def test_every_code_and_text_byte_rejected(self):
        b,l,p,r,m=self.fixture()
        for at in list(range(64,268))+list(range(5113,5129)):
            bad=bytearray(b);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(bad),l,p,r,m)

    def test_placement_metadata_bounds_and_intersections_rejected(self):
        b,l,p,r,m=self.fixture()
        for mode in ('duplicate','slice','size','offset','source'):
            bad=copy.deepcopy(m);piece=bad['images'][0]['pieces'][0]
            if mode=='duplicate':bad['images'][0]['pieces'].append(copy.deepcopy(piece))
            elif mode=='slice':piece['start']=1
            elif mode=='size':piece['size']=203
            elif mode=='offset':piece['offset']=65
            else:bad['assemblies'][0]['source']='src/game/other.asm'
            with self.assertRaises(ValueError):self.resolve(b,l,p,r,bad)
        for site in (63,100,267):
            bad=copy.deepcopy(p);bad[0].append((site,2,0,2))
            with self.assertRaises(ValueError):self.resolve(b,l,bad,r,m)
        bad=copy.copy(l);bad.code_size=267
        with self.assertRaises(ValueError):self.resolve(b,bad,p,r,m)
        for row in r:
            bad=copy.deepcopy(r);bad[r.index(row)]['size']+=1
            with self.assertRaises(ValueError):self.resolve(b,l,p,bad,m)
