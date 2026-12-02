"""Pin complete voice initializer objects and independent data/BSS placement."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,json,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_INIT_PUBLIC,VOICE_INIT_TEMPLATE,voice_init_record_shape,
                     extract_mixed_leaf,mixed32_bindings)
from qualify_c import voice_initializer_targets,mixed_leaf_targets
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/initialize_voice_callbacks.asm'];DECL=ENTRY['mixed32']

class VoiceInitObjectTests(unittest.TestCase):
    def test_complete_module_and_physical_targets_include_addends_once(self):
        shape=voice_init_record_shape();self.assertEqual(len(shape),27)
        f=extract_mixed_leaf(module(shape),VOICE_INIT_PUBLIC,DECL)
        self.assertEqual(len(f),92);self.assertEqual(f.data,VOICE_INIT_TEMPLATE)
        values={b.define:1000+i*4 for i,b in enumerate(f.bindings)}
        bound=f.bind(values)
        for b in f.bindings:self.assertEqual(int.from_bytes(bound[b.offset:b.offset+4],'little'),values[b.define])
        self.assertEqual([b.symbol_addend for b in f.bindings],list(range(0,44,4))+[0,0])

    def test_every_fixed_record_byte_and_record_membership(self):
        shape=voice_init_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),VOICE_INIT_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),VOICE_INIT_PUBLIC,DECL)
        for blob in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,VOICE_INIT_PUBLIC,DECL)

    def test_canonical_declarations_and_public_only(self):
        for i in range(13):
            for k,v in [('symbol','_other'),('offset',DECL[i]['offset']+1),('symbol_addend',DECL[i]['symbol_addend']+4),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32')]:
                d=copy.deepcopy(DECL);d[i][k]=v
                with self.subTest(i=i,key=k),self.assertRaises(ValueError):mixed32_bindings(d)
            for k in ('offset','symbol_addend'):
                d=copy.deepcopy(DECL);d[i][k]=float(d[i][k])
                with self.assertRaises(ValueError):mixed32_bindings(d)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(voice_init_record_shape()),'_other',DECL)

    def test_independent_roles_and_record_widths(self):
        f=extract_mixed_leaf(module(voice_init_record_shape()),VOICE_INIT_PUBLIC,DECL)
        values={b.define:1000+i*4 for i,b in enumerate(f.bindings)};row={'source':'initialize_voice_callbacks','fields':[dict(symbol=b.define,target=2,width=4 if b.define=='STATE_F5DBC' else 2,delta=None,sites=[b.offset]) for b in f.bindings]}
        with patch('qualify_c.voice_initializer_targets',return_value=values):
            out=mixed_leaf_targets(f,row,{'values':values},None,0,'unit','test',{},b'')
            self.assertEqual(len(out[0]),13)
            self.assertEqual([x[2] for x in out[0].values()],[2]*11+[4,2])
            wrong=dict(values);wrong['STATE_32FC']+=4
            with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':wrong},None,0,'unit','test',{},b'')

def fixture():
    start=64;size=140;physical=4096+start
    blob=bytearray(8192);blob[physical:physical+size]=bytes(range(84))+bytes(52)+b'end!'
    layout=SimpleNamespace(code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    pages=[[] for _ in range(4)]
    m={'assemblies':[{'source':'src/game/runtime_voice_music_fpu_data.asm','size':size}],
       'images':[{'version':'unit','program':'test','pieces':[{'assembly':0,'start':0,'size':size,'offset':physical}]}]}
    anchor=(start,size,hashlib.sha256(blob[physical:physical+size]).hexdigest())
    return bytes(blob),layout,pages,m,anchor

class VoiceInitPlacementTests(unittest.TestCase):
    def call(self,blob,layout,pages,m,anchor,base=5000):
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{('unit','test'):anchor}),patch('qualify_c.parse',return_value=(layout,pages,0)),patch('qualify_c.music_note_record_base',return_value=base):
            return voice_initializer_targets(blob,m,'unit','test')

    def test_full_data_bounds_unique_manifest_and_hash(self):
        blob,l,p,m,a=fixture();v=self.call(blob,l,p,m,a)
        self.assertEqual(v['STATE_32FC'],152);self.assertEqual(v['STATE_3324'],192)
        self.assertEqual(v['STATE_32F8'],148);self.assertEqual(v['STATE_F5DBC'],5640)
        for i in range(a[1]):
            b=bytearray(blob);b[4096+a[0]+i]^=1
            with self.subTest(byte=i),self.assertRaises(ValueError):self.call(bytes(b),l,p,m,a)
        for field,value in [('start',1),('offset',4096+a[0]+4),('size',a[1]-1)]:
            bad=copy.deepcopy(m);bad['images'][0]['pieces'][0][field]=value
            with self.assertRaises(ValueError):self.call(blob,l,p,bad,a)
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):self.call(blob,l,p,bad,a)
        bad=copy.deepcopy(m);bad['assemblies'][0]['size']-=1
        with self.assertRaises(ValueError):self.call(blob,l,p,bad,a)
        for base in (5001,8192,0):
            with self.assertRaises(ValueError):self.call(blob,l,p,m,a,base)
        bad=copy.copy(l);bad.data_size=100
        with self.assertRaises(ValueError):self.call(blob,bad,p,m,a)

    def test_all_intersecting_loader_writes_rejected(self):
        blob,l,p,m,a=fixture()
        for start,size in [(4096+a[0]+84,52),(4096+5640,4)]:
            for address in range(start-3,start+size):
                pages=copy.deepcopy(p);page=address//4096;pages[page].append((address%4096,1,0,4))
                with self.subTest(address=address),self.assertRaises(ValueError):self.call(blob,l,pages,m,a)
