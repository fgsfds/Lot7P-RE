"""Close the repeated error dispatch, both CODE chunks and exact message roles."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_byte_kinds
from omf_leaf import (DISPATCH_ERROR_PUBLIC,DispatchErrorFragment,dispatch_error_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import dispatch_error_targets,DISPATCH_ERROR_MESSAGES
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/music_error_message.asm'];DECL=ENTRY['mixed32']


class DispatchErrorTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(dispatch_error_record_shape()),DISPATCH_ERROR_PUBLIC,DECL)

    def test_full_object_chunks_companion_and_eighteen_fixups(self):
        f=self.fragment();shape=dispatch_error_record_shape();self.assertIsInstance(f,DispatchErrorFragment)
        self.assertEqual((len(shape),len(f)),(28,112))
        self.assertEqual([len(data)-5 for tag,data in shape if tag==0xa1],[110,5])
        self.assertEqual(shape[23][1][-5:],bytes.fromhex('c39031c0c3'))
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        labels=c_byte_kinds(ENTRY);self.assertEqual((labels.count(1),labels.count(2)),(80,32))
        values={b['define']:700+40*i for i,b in enumerate(DECL)};values['CODE_BASE']=500
        bound=f.bind(values)
        for site,delta in f.internal_targets:self.assertEqual(int.from_bytes(bound[site:site+4],'little'),500+delta)
        for b in DECL:self.assertEqual(int.from_bytes(bound[b['offset']:b['offset']+4],'little'),values[b['define']])

    def test_every_fixed_object_byte_record_and_extra_input(self):
        shape=dispatch_error_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),DISPATCH_ERROR_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),DISPATCH_ERROR_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,DISPATCH_ERROR_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)

    def test_only_canonical_external_declarations(self):
        for i,b in enumerate(DECL):
            for key,value in [('offset',b['offset']+1),('symbol','other_'),('target_source','src/game/other.asm'),('define','OTHER'),('kind','rel32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        for bad in (DECL[:-1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(bad)

    def fixture(self):
        f=self.fragment();start=500;shared=100;parent=4096+shared
        blob=bytearray(12288)
        values=dict(MUSIC_ERROR=8000)
        for define,off,text in DISPATCH_ERROR_MESSAGES:
            blob[parent+off:parent+off+len(text)]=text;values[define]=shared+off
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='music_error_message')
        edition=dict(values=values)
        expected={site:(1,start+delta,4) for site,delta in f.internal_targets}
        expected.update({b['offset']:(2,values[b['define']],2) for b in DECL})
        records=[(start+site,*value) for site,value in expected.items()]
        manifest=dict(assemblies=[dict(source='src/game/music_error_message.asm',size=112),dict(source='src/game/shared_data.asm',size=4008)],images=[dict(version='unit',program='test',pieces=[dict(assembly=0,start=0,size=112,offset=start),dict(assembly=1,start=0,size=4008,offset=parent)])])
        def call(fragment=f,r=row,e=edition,d=None,b=bytes(blob),pages=None,m=manifest):
            with patch('qualify_c.json.loads',return_value=m),patch('qualify_c.runtime_error_text_targets'),patch('qualify_c.fade_state_targets',return_value=8000),patch('qualify_c.parse',return_value=(SimpleNamespace(code_pages=1,code_size=4096,data_size=8192),[records] if pages is None else pages,0)):
                return dispatch_error_targets(fragment,r,e,start,'unit','test',{'CODE_BASE':start} if d is None else d,b)
        return call,f,row,edition,bytes(blob),records,manifest

    def test_exact_data_code_roles_and_message_targets(self):
        # Parent identity/content and the error producer are existing anchors;
        # fixtures isolate the new binding logic. Full qualification proves them.
        call,f,row,e,blob,records,m=self.fixture();expected,absolute,relative=call()
        self.assertEqual((len(expected),len(absolute),relative),(18,18,[]))
        for b in DECL:self.assertEqual(expected[b['offset']],(2,e['values'][b['define']],2))
        for key in e['values']:
            bad=copy.deepcopy(e);bad['values'][key]+=1
            with self.assertRaises(ValueError):call(e=bad)
        for i in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][i]['width']=2 if bad['fields'][i]['width']==4 else 4
            with self.assertRaises(ValueError):call(r=bad)
        bad=copy.copy(f);object.__setattr__(bad,'internal_targets',((0,49),)+f.internal_targets[1:])
        with self.assertRaises(ValueError):call(fragment=bad)
        for _,offset,text in DISPATCH_ERROR_MESSAGES:
            bad=bytearray(blob);bad[4096+100+offset]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad))
        for d in ({'CODE_BASE':501},{'CODE_BASE':500,'MUSIC_ERROR_MESSAGE_TABLE':501},{'CODE_BASE':500,'MUSIC_ERROR':8004}):
            with self.assertRaises(ValueError):call(d=d)

    def test_missing_duplicate_and_physical_only_page_alias(self):
        call,_,_,_,_,records,_=self.fixture()
        for pages in ([records[1:]], [records+records[:1]], [records[1:],[(records[0][0]-4096,*records[0][1:])]]):
            with self.assertRaises(ValueError):call(pages=pages)
        for index in range(len(records)):
            wrong=list(records);s,obj,target,width=wrong[index];wrong[index]=(s,obj,target+1,width)
            with self.assertRaises(ValueError):call(pages=[wrong])

    def test_public_and_shared_parent_must_be_complete_unique_and_correctly_placed(self):
        call,_,_,_,_,_,manifest=self.fixture()
        for index in (0,1):
            for key,value in [('start',1),('size',111 if index==0 else 4007)]:
                bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][index][key]=value
                with self.assertRaises(ValueError):call(m=bad)
            bad=copy.deepcopy(manifest);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][index]))
            with self.assertRaises(ValueError):call(m=bad)
        bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][0]['offset']+=1
        with self.assertRaises(ValueError):call(m=bad)
