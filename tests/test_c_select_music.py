"""Close the selector switch object, native contexts and full callback-record gap."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_byte_kinds
from omf_leaf import (SELECT_MUSIC_PUBLIC,SelectMusicFragment,select_music_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import select_music_targets,select_music_context,SELECT_MUSIC_HELPER_ROLES,SELECT_MUSIC_HELPER_ANCHORS
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/select_music_device.asm'];DECL=ENTRY['mixed32']


class SelectMusicObjectTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(select_music_record_shape()),SELECT_MUSIC_PUBLIC,DECL)

    def test_complete_module_entry_companion_and_all_fixups(self):
        shape=select_music_record_shape();f=self.fragment();self.assertIsInstance(f,SelectMusicFragment)
        self.assertEqual((len(shape),len(shape[22][1])-5,len(f)),(28,111,108))
        self.assertEqual(shape[22][1][-3:],bytes.fromhex('31c0c3'))
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        labels=c_byte_kinds(ENTRY);self.assertEqual((labels.count(1),labels.count(2)),(76,32))
        d={b['define']:500+100*i for i,b in enumerate(DECL)};d['CODE_BASE']=1000
        bound=f.bind(d)
        for site,delta in f.internal_targets:self.assertEqual(int.from_bytes(bound[site:site+4],'little'),1000+delta)
        for b in DECL:
            v=int.from_bytes(bound[b['offset']:b['offset']+4],'little',signed=b['kind']=='rel32')
            self.assertEqual(v+(b['offset']+4 if b['kind']=='rel32' else 0),d[b['define']])

    def test_every_fixed_object_byte_record_and_trailing_input(self):
        shape=select_music_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i in (4,5) and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),SELECT_MUSIC_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),SELECT_MUSIC_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,SELECT_MUSIC_PUBLIC,DECL)

    def test_only_canonical_external_roles(self):
        for i,b in enumerate(DECL):
            for k,v in [('offset',b['offset']+1),('symbol','other_'),('target_source','src/game/other.asm'),('define','OTHER'),('kind','abs32' if b['kind']=='rel32' else 'rel32')]:
                bad=copy.deepcopy(DECL);bad[i][k]=v
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        for d in (DECL[:-1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(d)

    def test_all_public_data_code_calls_and_wrong_page_alias(self):
        f=self.fragment();row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='select_music_device')
        state=dict(MUSIC_DEVICE=500,MUSIC_ERROR=504,MUSIC_CONFIGURATION=6000,FUNCTION_247BC=2000,FUNCTION_24870=2180,FUNCTION_24910=2340)
        e=dict(values=dict(MUSIC_DEVICE=500,MUSIC_ERROR=504),calls={k:v-1000 for k,v in state.items() if k.startswith('FUNCTION')})
        records=[(1000+s,1,1000+d,4) for s,d in f.internal_targets]+[(1036,2,500,2),(1054,2,6000,4),(1066,2,6000,4),(1078,2,6000,4),(1101,2,504,2)]
        def call(fragment=f,r=row,edition=e,d=None,pages=None):
            with patch('qualify_c.select_music_context',return_value=state),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0,0,0,1400)}),patch('qualify_c.parse',return_value=(None,[records] if pages is None else pages,0)):
                return select_music_targets(fragment,r,edition,1000,'unit','test',dict(CODE_BASE=1000,**edition['calls']) if d is None else d,b'')
        expected,absolute,relative=call();self.assertEqual((len(expected),len(absolute),len(relative)),(14,14,3))
        for b in DECL:
            if b['kind']=='abs32':self.assertEqual(expected[b['offset']],(2,state[b['define']],4 if b['define']=='MUSIC_CONFIGURATION' else 2))
        for k in ('MUSIC_DEVICE','MUSIC_ERROR','FUNCTION_247BC','FUNCTION_24870','FUNCTION_24910'):
            bad=copy.deepcopy(e);bad['calls' if k.startswith('FUNCTION') else 'values'][k]+=1
            with self.assertRaises(ValueError):call(edition=bad)
        for i in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][i]['width']=2 if bad['fields'][i]['width']==4 else 4
            with self.assertRaises(ValueError):call(r=bad)
        for pages in ([records[1:]], [records+records[:1]], [records[1:],[(records[0][0]-4096,*records[0][1:])]]):
            with self.assertRaises(ValueError):call(pages=pages)
        for d in ({'CODE_BASE':1001},dict(CODE_BASE=1000,**e['calls'],SELECT_MUSIC_DEVICE_TABLE=1001),dict(CODE_BASE=1000,**e['calls'],MUSIC_CONFIGURATION=6004)):
            with self.assertRaises(ValueError):call(d=d)

    def context_fixture(self):
        key=('unit','test');start=128;blob=bytearray(4096);records=[];anchors={};assemblies=[dict(source='src/game/select_music_device.asm',size=108)];pieces=[dict(assembly=0,start=0,size=108,offset=start)]
        for n,(source,(_,size,_)) in enumerate(next(iter(SELECT_MUSIC_HELPER_ANCHORS.values())).items()):
            at=512+256*n;code=bytearray(size)
            for site,obj,width in SELECT_MUSIC_HELPER_ROLES[source]:
                target=2048 if obj==1 else 100;code[site:site+4]=target.to_bytes(4,'little');records.append((at+site,obj,target,width))
            blob[at:at+size]=code;anchors[source]=(at,size,hashlib.sha256(code).hexdigest())
            assemblies.append(dict(source=source,size=size));pieces.append(dict(assembly=n+1,start=0,size=size,offset=at))
        blob=bytes(blob);manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',size=4096,sha256=hashlib.sha256(blob).hexdigest(),pieces=pieces)])
        state=dict(FADE_STEP=(5996,4),FADE_TICKS_REMAINING=(6044,4))
        def call(b=blob,pages=None,m=manifest,s=state,layout=None):
            identity=hashlib.sha256(b).hexdigest();m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            def fade(*args,**kwargs):return 504 if kwargs.get('return_error') else s
            with patch('qualify_c.TARGETS',{key:identity}),patch('qualify_c.SELECT_MUSIC_HELPER_ANCHORS',{key:anchors}),patch('qualify_c.parse',return_value=(layout or SimpleNamespace(code_size=4096,data_size=8192,data_pages=1,final_page_size=16),[records] if pages is None else pages,0)),patch('qualify_c.fade_state_targets',side_effect=fade),patch('qualify_c.music_backend_control_target',return_value=500):
                return select_music_context(b,m,*key,start)
        return call,blob,records,manifest,state

    def test_full_native_hashes_placements_and_physical_records(self):
        # Identity and independent state anchors are isolated; these fixtures
        # exercise the new context checks, not the original native semantics.
        call,blob,records,manifest,_=self.context_fixture();self.assertEqual(call()['FUNCTION_247BC'],512)
        for at in (512,768,1024):
            changed=bytearray(blob);changed[at]^=1
            with self.assertRaisesRegex(ValueError,'bytes differ'):call(b=bytes(changed))
        for pages in ([records[1:]], [records+records[:1]], [records[1:],[(records[0][0]-4096,*records[0][1:])]]):
            with self.assertRaises(ValueError):call(pages=pages)
        for field,value in [('start',1),('size',179),('offset',513)]:
            bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][1][field]=value
            with self.assertRaises(ValueError):call(m=bad)
        bad=copy.deepcopy(manifest);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][1]))
        with self.assertRaises(ValueError):call(m=bad)

    def test_configuration_requires_full_aligned_bss_gap(self):
        call,_,_,_,state=self.context_fixture();self.assertEqual(call()['MUSIC_CONFIGURATION'],6000)
        for s in (dict(state,FADE_STEP=(5997,4)),dict(state,FADE_TICKS_REMAINING=(6048,4)),dict(state,FADE_STEP=(5996,2))):
            with self.assertRaises(ValueError):call(s=s)
        with self.assertRaises(ValueError):call(layout=SimpleNamespace(code_size=4096,data_size=6039,data_pages=1,final_page_size=16))
        with self.assertRaises(ValueError):call(layout=SimpleNamespace(code_size=4096,data_size=8192,data_pages=2,final_page_size=2048))
