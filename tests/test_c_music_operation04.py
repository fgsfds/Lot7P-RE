"""Challenge the complete relocated dispatch object and native interior targets."""
import copy
import hashlib
import json
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_byte_kinds
from omf_leaf import (MusicOperation04Fragment,MUSIC_OPERATION04_PUBLIC,MUSIC_OPERATION04_TEMPLATE,
                      music_operation04_record_shape,mixed32_bindings,extract_mixed_leaf)
from qualify_c import music_operation04_targets,music_operation04_context
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module

ENTRY=REPLACEMENTS['src/game/music_operation_04.asm']
DECL=ENTRY['mixed32']


class MusicOperation04ObjectTests(unittest.TestCase):
    def fragment(self):
        return extract_mixed_leaf(module(music_operation04_record_shape()),MUSIC_OPERATION04_PUBLIC,DECL)

    def test_complete_object_entry_companion_and_all_fixups(self):
        shape=music_operation04_record_shape();f=self.fragment()
        self.assertEqual(len(shape),27)
        self.assertEqual(len(shape[21][1])-5,111)
        self.assertEqual(shape[21][1][-3:],bytes.fromhex('31c0c3'))
        self.assertIsInstance(f,MusicOperation04Fragment)
        self.assertEqual(len(f),108)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        labels=c_byte_kinds(ENTRY)
        self.assertEqual((labels.count(1),labels.count(2)),(76,32))
        values=dict(CODE_BASE=1000,MUSIC_DEVICE=500,MUSIC_ERROR=504,FUNCTION_2BB60=2000,FUNCTION_2BBB8=2088)
        code=f.bind(values)
        for site,delta in f.internal_targets:
            self.assertEqual(int.from_bytes(code[site:site+4],'little'),1000+delta)
        for b in DECL:
            v=int.from_bytes(code[b['offset']:b['offset']+4],'little',signed=b['kind']=='rel32')
            self.assertEqual(v+(b['offset']+4 if b['kind']=='rel32' else 0),values[b['define']])

    def test_every_fixed_object_byte_and_record_is_closed(self):
        shape=music_operation04_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_mixed_leaf(module(bad),MUSIC_OPERATION04_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),MUSIC_OPERATION04_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,MUSIC_OPERATION04_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)

    def test_only_exact_external_roles(self):
        for i,b in enumerate(DECL):
            for key,value in [('offset',b['offset']+1),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','abs32' if b['kind']=='rel32' else 'rel32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        for bad in (DECL[:-1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(bad)

    def test_target_roles_reject_table_data_and_native_interior_drift(self):
        f=self.fragment();row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='music_operation_04')
        state=dict(MUSIC_DEVICE=500,MUSIC_ERROR=504,FUNCTION_2BB60=2000,FUNCTION_2BBB8=2088)
        edition=dict(values=dict(MUSIC_DEVICE=500,MUSIC_ERROR=504),calls=dict(FUNCTION_2BB60=1000,FUNCTION_2BBB8=1088))
        records=[(1000+s,1,1000+d,4) for s,d in f.internal_targets]+[(1036,2,500,2),(1081,2,504,2),(1099,2,504,2)]
        def call(fragment=f,r=row,e=edition,d=None,pages=None):
            with patch('qualify_c.music_operation04_context',return_value=state),patch('qualify_c.parse',return_value=(None,[records] if pages is None else pages,0)):
                return music_operation04_targets(fragment,r,e,1000,'unit','test',dict(CODE_BASE=1000,**e['calls']) if d is None else d,b'')
        expected,absolute,relative=call()
        self.assertEqual(len(expected),12);self.assertEqual(len(absolute),12)
        self.assertEqual([r['interior_offset'] for r in relative],[0x558,0x5b0])
        for site,delta in f.internal_targets:self.assertEqual(expected[site],(1,1000+delta,4))
        for binding in DECL:
            if binding['kind']=='abs32':self.assertEqual(expected[binding['offset']],(2,state[binding['define']],2))
        for key in state:
            bad=copy.deepcopy(edition)
            section='calls' if key.startswith('FUNCTION') else 'values';bad[section][key]+=1
            with self.assertRaises(ValueError):call(e=bad)
        for i in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][i]['width']=2 if bad['fields'][i]['width']==4 else 4
            with self.assertRaises(ValueError):call(r=bad)
        bad=copy.copy(f);object.__setattr__(bad,'internal_targets',((0,54),)+f.internal_targets[1:])
        with self.assertRaises(ValueError):call(fragment=bad)
        for d in ({'CODE_BASE':1001},{'CODE_BASE':1000,'MUSIC_OPERATION_04_TABLE':1001},dict(CODE_BASE=1000,**edition['calls'],MUSIC_ERROR=508)):
            with self.assertRaises(ValueError):call(d=d)
        saved=list(records);records[:]=saved[1:]
        with self.assertRaises(ValueError):call()
        records[:]=saved+[saved[0]]
        with self.assertRaises(ValueError):call()
        records[:]=saved
        alias=[saved[1:],[(saved[0][0]-4096,*saved[0][1:])]]
        with self.assertRaises(ValueError):call(pages=alias)

    def test_full_backend_hash_metadata_and_physical_records(self):
        from types import SimpleNamespace
        from qualify_c import MUSIC_OPERATION04_BACKEND_FIELDS
        key=('unit','test');parent=512;start=128
        code=bytearray(2365);expected={};values={}
        for index,field in enumerate(MUSIC_OPERATION04_BACKEND_FIELDS):
            target=100+4*index if field['delta'] is None else parent+field['delta']
            if field['delta'] is None:values[field['symbol']]=target
            for site in field['sites']:
                code[site:site+4]=target.to_bytes(4,'little')
                expected[parent+site]=(field['target'],target,field['width'])
        blob=bytearray(4096);blob[parent:parent+2365]=code;blob=bytes(blob)
        records=[(site,*value) for site,value in expected.items()]
        row=dict(source='audio_backend_dispatch_2b608',offset=parent,size=2365,fields=copy.deepcopy(MUSIC_OPERATION04_BACKEND_FIELDS),editions=[dict(version='unit',name='test',values=values)])
        manifest=dict(format=1,assemblies=[dict(source='src/game/music_operation_04.asm',size=108),dict(source='src/game/audio_backend_dispatch_2b608.asm',size=2365)],images=[dict(version='unit',program='test',size=4096,sha256=hashlib.sha256(blob).hexdigest(),pieces=[dict(assembly=0,start=0,size=108,offset=start),dict(assembly=1,start=0,size=2365,offset=parent)])])
        def call(b=blob,pages=None,m=manifest,r=row):
            # Whole-image identity is isolated so the independent parent hash
            # and exact physical projections must reject the mutations.
            identity=hashlib.sha256(b).hexdigest();m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            with patch('qualify_c.TARGETS',{key:identity}),patch('qualify_c.MUSIC_OPERATION04_BACKEND_HASHES',{key:hashlib.sha256(code).hexdigest()}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[r]),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=4096,data_size=4096),[records] if pages is None else pages,0)),patch('qualify_c.music_query_or_error_target',return_value=parent+0x558),patch('qualify_c.music_backend_control_target',return_value=700),patch('qualify_c.fade_state_targets',return_value=704):
                return music_operation04_context(b,m,*key,start)
        self.assertEqual(call()['FUNCTION_2BBB8'],parent+0x5b0)
        changed=bytearray(blob);changed[parent+50]^=1
        with self.assertRaisesRegex(ValueError,'bytes differ'):call(b=bytes(changed))
        bad=copy.deepcopy(row);bad['fields'][0]['width']=4
        with self.assertRaises(ValueError):call(r=bad)
        for pages in ([records[1:]], [records+records[:1]], [records[1:],[(records[0][0]-4096,*records[0][1:])]]):
            with self.assertRaises(ValueError):call(pages=pages)
        for field,value in [('start',1),('size',2364),('offset',parent+1)]:
            bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][1][field]=value
            with self.assertRaises(ValueError):call(m=bad)

    def test_real_manifest_placement_rejected_before_parent_hash(self):
        # An empty synthetic image isolates placement checks. Real pinned parent
        # bytes and physical LE records are exercised by full qualification.
        from types import SimpleNamespace
        blob=bytes(4096);key=('unit','test');identity=hashlib.sha256(blob).hexdigest()
        manifest=dict(format=1,assemblies=[dict(source='src/game/music_operation_04.asm',size=108),dict(source='src/game/audio_backend_dispatch_2b608.asm',size=2365)],images=[dict(version='unit',program='test',size=len(blob),sha256=identity,pieces=[dict(assembly=0,start=1,size=108,offset=0),dict(assembly=1,start=0,size=2365,offset=500)])])
        with patch('qualify_c.TARGETS',{key:identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=4096),[],0)):
            with self.assertRaisesRegex(ValueError,'Sliced'):music_operation04_context(blob,manifest,*key,0)
            bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][0]['start']=0;bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][0])
            with self.assertRaisesRegex(ValueError,'unique'):music_operation04_context(blob,bad,*key,0)
