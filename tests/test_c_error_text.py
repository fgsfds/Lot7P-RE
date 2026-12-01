"""Reject malformed lookup modules and independently anchored errno data."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from tempfile import TemporaryDirectory
import copy,hashlib,json,os,shutil,subprocess,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (RUNTIME_ERROR_STRING_TEMPLATE,runtime_error_string_record_shape,mixed32_bindings,
                     extract_mixed_leaf,extract_leaf,Mixed32Fragment,Mixed32Binding)
from qualify_c import runtime_error_text_targets,RUNTIME_ERROR_TEXT_OFFSETS,mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/music_device_name.asm'];BINDING=ENTRY['mixed32']
SHAPE=runtime_error_string_record_shape(ENTRY['symbol'],mixed32_bindings(BINDING))
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)
NASM=os.environ.get('LOT7P_TEST_NASM') or shutil.which('nasm')

class RuntimeErrorTextObjectTests(unittest.TestCase):
    def test_complete_module_two_data_addresses(self):
        f=extract_mixed_leaf(module(),ENTRY['symbol'],BINDING)
        self.assertEqual(len(SHAPE),27);self.assertEqual(f.data,RUNTIME_ERROR_STRING_TEMPLATE);self.assertEqual(len(f),23)
        b=f.bind({'UNKNOWN_MUSIC_DEVICE_NAME':4935,'MUSIC_DEVICE_NAMES':12400})
        self.assertEqual(int.from_bytes(b[10:14],'little'),4935);self.assertEqual(int.from_bytes(b[18:22],'little'),12400)
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_record_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                changed=bytearray(data);changed[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(changed))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)

    def test_missing_duplicate_extra_corrupt_and_unknown_features_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),ENTRY['symbol'],BINDING)
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,ENTRY['symbol'],BINDING)

    def test_canonical_data_symbols_sources_and_edition_values(self):
        bindings=mixed32_bindings(BINDING);targets={'UNKNOWN_MUSIC_DEVICE_NAME':4935,'MUSIC_DEVICE_NAMES':12400}
        row=dict(source='music_device_name',fields=[dict(symbol=b.define,target=2,width=2,delta=None,sites=[b.offset]) for b in bindings])
        with patch('qualify_c.runtime_error_text_targets',return_value=targets):
            result=mixed_leaf_targets(Mixed32Fragment(RUNTIME_ERROR_STRING_TEMPLATE,bindings),row,{'values':targets},None,0,'unit','error.exe',{})
            self.assertEqual(result[0],{10:(2,4935,2),18:(2,12400,2)})
            for i in (0,1):
                for key,value in (('symbol','other'),('target_source','src/game/other.asm'),('offset',11),('kind','rel32')):
                    b=list(bindings);d=vars(b[i]).copy();d[key]=value;b[i]=Mixed32Binding(**d)
                    with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(RUNTIME_ERROR_STRING_TEMPLATE,tuple(b)),row,{'values':targets},None,0,'unit','error.exe',{})
            wrong=dict(targets);wrong['MUSIC_DEVICE_NAMES']+=4
            with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(RUNTIME_ERROR_STRING_TEMPLATE,bindings),row,{'values':wrong},None,0,'unit','error.exe',{})


@unittest.skipUnless(NASM,'set LOT7P_TEST_NASM for complete shared-data anchor tests')
class RuntimeErrorDataAnchorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with TemporaryDirectory(prefix='lot7p-error-text-') as temporary:
            output=Path(temporary)/'shared.bin'
            subprocess.run([NASM,'-f','bin',str(ROOT/'src/game/shared_data.asm'),'-o',str(output)],check=True,capture_output=True)
            cls.shared=output.read_bytes()
        assert len(cls.shared)==4008

    def fixture(self):
        blob=bytearray(12288);blob[4160:8168]=self.shared
        targets=[64+offset for offset in RUNTIME_ERROR_TEXT_OFFSETS]
        blob[11400:11468]=(15).to_bytes(4,'little')+b''.join(t.to_bytes(4,'little') for t in targets)
        pages=[[],[],[(3212+4*i,2,t,2) for i,t in enumerate(targets)]]
        layout=SimpleNamespace(code_pages=1,data_pages=2,final_page_size=4096,data_size=8192)
        manifest=dict(format=1,assemblies=[dict(source='src/game/shared_data.asm',size=4008),dict(source='src/game/runtime_file_and_opl_data.asm',size=2372)],images=[dict(version='unit',program='error.exe',size=len(blob),sha256=hashlib.sha256(blob).hexdigest(),pieces=[dict(assembly=0,start=0,size=4008,offset=4160),dict(assembly=1,start=0,size=2372,offset=9096)])])
        return bytes(blob),layout,pages,manifest

    def resolve(self,blob,layout,pages,manifest):
        m=copy.deepcopy(manifest);m['images'][0]['sha256']=hashlib.sha256(blob).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','error.exe'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.parse',return_value=(layout,pages,0)):
            return runtime_error_text_targets(blob,m,'unit','error.exe')

    def test_complete_shared_text_and_all_sixteen_pointer_targets(self):
        blob,layout,pages,m=self.fixture();self.assertEqual(self.resolve(blob,layout,pages,m),{'UNKNOWN_MUSIC_DEVICE_NAME':3447,'MUSIC_DEVICE_NAMES':7308})

    def test_table_limit_order_and_full_shared_text_are_checked(self):
        blob,layout,pages,m=self.fixture()
        for at in list(range(11400,11468))+[4160,4160+3080,4160+3383,4160+4007]:
            b=bytearray(blob);b[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(b),layout,pages,m)
        b=bytearray(blob);b[11404:11408]=b[11408:11412];p=copy.deepcopy(pages);site,_,_,_=p[2][0];p[2][0]=(site,2,p[2][1][2],2)
        with self.assertRaises(ValueError):self.resolve(bytes(b),layout,p,m)

    def test_width_object_duplicates_missing_and_all_intersections_rejected(self):
        blob,layout,pages,m=self.fixture();a=pages[2][0]
        for mode in ('width','object','duplicate','missing','limit','before','after','shared'):
            p=copy.deepcopy(pages)
            if mode=='width':p[2][0]=(a[0],2,a[2],4)
            elif mode=='object':p[2][0]=(a[0],1,a[2],2)
            elif mode=='duplicate':p[2].append(a)
            elif mode=='missing':p[2].pop(0)
            elif mode=='limit':p[2].append((3208,2,a[2],2))
            elif mode=='before':p[2].append((3207,2,a[2],2))
            elif mode=='after':p[2].append((3275,2,a[2],2))
            else:p[1].append((63,2,a[2],2))
            with self.subTest(mode=mode),self.assertRaises(ValueError):self.resolve(blob,layout,p,m)

    def test_unsliced_unique_stored_parent_and_object_bounds_required(self):
        blob,layout,pages,m=self.fixture()
        for mode in ('duplicate','slice','size','source','offset','missing'):
            bad=copy.deepcopy(m);pieces=bad['images'][0]['pieces']
            if mode=='duplicate':pieces.append(copy.deepcopy(pieces[1]))
            elif mode=='slice':pieces[1]['start']=1
            elif mode=='size':bad['assemblies'][1]['size']=2371
            elif mode=='source':bad['assemblies'][0]['source']='src/game/other.asm'
            elif mode=='offset':pieces[0]['offset']=0
            else:pieces.pop(1)
            with self.assertRaises(ValueError):self.resolve(blob,layout,pages,bad)
        for key,value in (('data_pages',0),('final_page_size',0),('data_size',8191)):
            small=copy.copy(layout);setattr(small,key,value)
            with self.assertRaises(ValueError):self.resolve(blob,small,pages,m)
