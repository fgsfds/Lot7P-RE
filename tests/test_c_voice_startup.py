"""Pin the complete split486 object, byte-return roles and independent CODE anchors."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import VOICE_STARTUP_PUBLIC,VOICE_STARTUP_TEMPLATE,voice_startup_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import mixed_leaf_targets,voice_startup_targets
from test_c_note_field import module
from verify import ENGINE_HELPER_LAYOUTS
DECL=REPLACEMENTS['src/game/voice_support_35cbc.asm']['mixed32']
class VoiceStartupObjectTests(unittest.TestCase):
    def test_full_split_module_excludes_thirteen_unplaced_bytes(self):
        shape=voice_startup_record_shape();self.assertEqual(len(shape),30)
        self.assertEqual([len(d)-5 for t,d in shape if t==0xa1],[70,35])
        self.assertEqual([t for t,d in shape].count(0x8c),2)
        f=extract_mixed_leaf(module(shape),VOICE_STARTUP_PUBLIC,DECL)
        self.assertEqual(len(f),92);self.assertEqual(f.data,VOICE_STARTUP_TEMPLATE)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)
    def test_every_fixed_object_byte_and_missing_duplicate_records(self):
        shape=voice_startup_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                b=bytearray(data);b[j]^=1;changed=list(shape);changed[i]=(tag,bytes(b))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),VOICE_STARTUP_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),VOICE_STARTUP_PUBLIC,DECL)
    def test_only_canonical_bindings_accepted(self):
        for i in range(8):
            for key,value in [('offset',DECL[i]['offset']+1),('symbol','_other'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32' if DECL[i]['kind']=='abs32' else 'abs32')]:
                d=copy.deepcopy(DECL);d[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(d)
        for blob in (module(voice_startup_record_shape())+b'\0',module(voice_startup_record_shape())[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,VOICE_STARTUP_PUBLIC,DECL)
    def test_data_code_callback_and_calls_have_distinct_roles(self):
        f=extract_mixed_leaf(module(voice_startup_record_shape()),VOICE_STARTUP_PUBLIC,DECL)
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='voice_support_35cbc')
        data={'STATE_36EC':1148,'STATE_F5DA9':5621,'STATE_F5DAA':5622,'STATE_336C':264,'CODE_35EE4':552,'FUNCTION_35C70':1000,'FUNCTION_35C94':1200,'FUNCTION_355DC':1400}
        with patch('qualify_c.voice_startup_targets',return_value=data):
            out=mixed_leaf_targets(f,row,{'values':data},None,0,'unit','test',dict(data),b'')
            self.assertEqual(out[0],{5:(2,1148,2),13:(2,5621,4),38:(2,5622,4),61:(1,552,4),84:(2,264,2)})
            for key in data:
                wrong=dict(data);wrong[key]+=4
                with self.subTest(key=key),self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':wrong},None,0,'unit','test',wrong,b'')

def fixture():
    blob=bytearray(8192);anchors={};assemblies=[];pieces=[]
    for source,start,size in [('voice_support_35c70',256,36),('voice_support_35c94',320,40),('voice_support_35ee4',400,300),('voice_support_355dc',704,56)]:
        body=bytes(i%251 for i in range(size));blob[start:start+size]=body
        anchors[source]=(start,size,hashlib.sha256(body).hexdigest())
        pieces.append(dict(assembly=len(assemblies),start=0,size=size,offset=start));assemblies.append(dict(source='src/game/'+source+'.asm',size=size))
    m=dict(assemblies=assemblies,images=[dict(version='unit',program='test',pieces=pieces)])
    l=SimpleNamespace(code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    return bytes(blob),l,[[],[],[]],m,anchors
class VoiceStartupPlacementTests(unittest.TestCase):
    def call(self,b,l,p,m,a):
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32FC':152}),patch('qualify_c.music_note_record_base',return_value=5000),patch('qualify_c.VOICE_STARTUP_CODE_ANCHORS',{('unit','test'):a}):
            return voice_startup_targets(b,m,'unit','test')
    def test_all_complete_anchor_bytes_and_unsliced_unique_entries(self):
        b,l,p,m,a=fixture();out=self.call(b,l,p,m,a);self.assertEqual(out['CODE_35EE4'],400)
        self.assertEqual(out['STATE_F5DA9'],5621)
        for source,(start,size,sha) in a.items():
            for offset in range(size):
                blob=bytearray(b);blob[start+offset]^=1
                with self.subTest(source=source,byte=offset),self.assertRaises(ValueError):self.call(bytes(blob),l,p,m,a)
        for i in range(4):
            for key,value in [('start',1),('size',1),('offset',m['images'][0]['pieces'][i]['offset']+1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.copy(l);bad.code_size=500
        with self.assertRaises(ValueError):self.call(b,bad,p,m,a)
    def test_every_intersecting_data_and_bss_loader_write_rejected(self):
        b,l,p,m,a=fixture()
        for start,size in [(4096+1148,1),(4096+264,4),(4096+5621,1),(4096+5622,1)]:
            for address in range(start-3,start+size):
                pages=copy.deepcopy(p);pages[address//4096].append((address%4096,2,0,4))
                with self.assertRaises(ValueError):self.call(b,l,pages,m,a)
