import copy
import hashlib
import json
from pathlib import Path
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_attribution
from omf_leaf import (CLOSE_STREAMS_BODY_PUBLIC,CLOSE_STREAMS_BODY_TEMPLATE,CLOSE_STREAMS_BODY_BINDINGS,
                      close_streams_body_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import mixed_leaf_targets,close_streams_entry_context
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT

NAME='src/game/close_runtime_streams_body.asm';ENTRY=REPLACEMENTS[NAME];DECL=ENTRY['mixed32']

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class CloseStreamsBodyTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(close_streams_body_record_shape()),CLOSE_STREAMS_BODY_PUBLIC,DECL)
    def test_complete_helper_module_and_three_operands(self):
        f=self.fragment();self.assertEqual(len(f),61);self.assertEqual(f.data,CLOSE_STREAMS_BODY_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256']);self.assertEqual(len(close_streams_body_record_shape()),23)
        raw=f.bind({'STANDARD_STREAMS':1000,'STREAM_LIST':5000,'FUNCTION_25284':1500})
        self.assertEqual([int.from_bytes(raw[o:o+4],'little') for o in (7,16)],[1000,5000])
        self.assertEqual(int.from_bytes(raw[44:48],'little',signed=True)+48,1500)
        self.assertEqual(raw[:6],bytes.fromhex('5351526bc01a'));self.assertEqual(raw[-4:],bytes.fromhex('5a595bc3'))
    def test_every_fixed_record_byte_and_boundary(self):
        shape=close_streams_body_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),CLOSE_STREAMS_BODY_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),CLOSE_STREAMS_BODY_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,CLOSE_STREAMS_BODY_PUBLIC,DECL)
    def test_only_canonical_binding_roles_and_public(self):
        self.assertEqual(mixed32_bindings(DECL),CLOSE_STREAMS_BODY_BINDINGS)
        for i in range(3):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32' if i<2 else 'abs32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):extract_mixed_leaf(module(close_streams_body_record_shape()),CLOSE_STREAMS_BODY_PUBLIC,bad)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(close_streams_body_record_shape()),'other_',DECL)
    def test_existing_global_and_close_target_roles(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='close_runtime_streams_body');edition=copy.deepcopy(row['editions'][0])
        key=edition['version'],edition['name'];mapping=MAP_LOAD_LAYOUT[key]
        start=mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
        standard=edition['values']['STANDARD_STREAMS'];root=edition['values']['STREAM_LIST']
        def call(e=edition,r=row,d=None):
            with patch('qualify_c.runtime_stream_global_targets',return_value={'STREAM_LIST':(root,4)}),\
                 patch('qualify_c.runtime_standard_stream_targets',return_value={'STANDARD_STREAMS':(standard,2),'STANDARD_STREAMS_END':(standard+520,2)}):
                return mixed_leaf_targets(self.fragment(),r,e,mapping,start,*key,dict(e['calls'],CODE_BASE=start) if d is None else d,b'')
        expected,absolute,relative=call();self.assertEqual(expected,{7:(2,standard,2),16:(2,root,4)})
        self.assertEqual(len(absolute),2);self.assertEqual([r['offset'] for r in relative],[44])
        for name in edition['values']:
            bad=copy.deepcopy(edition);bad['values'][name]+=4
            with self.assertRaises(ValueError):call(e=bad)
        bad=copy.deepcopy(edition);bad['calls']['FUNCTION_25284']+=1
        with self.assertRaises(ValueError):call(e=bad)
        for i in range(2):
            for field,value in [('target',1),('width',4 if i==0 else 2),('sites',[8]),('delta',0)]:
                bad=copy.deepcopy(row);bad['fields'][i][field]=value
                with self.assertRaises(ValueError):call(r=bad)

def fixture():
    b=bytearray(1024);b[128:137]=bytes.fromhex('31c0eb05b805000000')
    m=dict(format=1,assemblies=[dict(source='src/game/close_runtime_streams_entries.asm',size=9),dict(source=NAME,size=61)],images=[dict(version='unit',program='test',size=len(b),sha256=hashlib.sha256(b).hexdigest(),pieces=[dict(assembly=0,start=0,size=9,offset=128),dict(assembly=1,start=0,size=61,offset=137)])])
    row=dict(source='close_runtime_streams',size=70,offset=0x40c4+128,editions=[dict(version='unit',name='test')])
    return bytes(b),m,row

class CloseStreamsContextTests(unittest.TestCase):
    def call(self,b,m,row,pages=None,start=137,code_size=1024):
        m=copy.deepcopy(m);identity=hashlib.sha256(b).hexdigest();m['images'][0]['sha256']=identity
        with patch('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=code_size),[[]] if pages is None else pages,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]):
            return close_streams_entry_context(b,m,'unit','test',(0,0,0,0),start)
    def test_complete_context_keeps_both_entry_arguments(self):
        b,m,row=fixture();r=self.call(b,m,row)
        self.assertEqual(r,dict(code_offset=128,size=70,assembly_prefix_bytes=9,c_helper_bytes=61,entry_offsets=[0,4],helper_offset=9))
        for i in range(128,137):
            bad=bytearray(b);bad[i]^=1
            with self.subTest(byte=i),self.assertRaises(ValueError):self.call(bytes(bad),m,row)
    def test_unique_unsliced_contiguous_placements_and_original_bounds(self):
        b,m,row=fixture()
        for i in (0,1):
            for key,value in [('start',1),('size',m['images'][0]['pieces'][i]['size']-1),('offset',m['images'][0]['pieces'][i]['offset']+1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):self.call(b,bad,row)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):self.call(b,bad,row)
            bad=copy.deepcopy(m);bad['assemblies'][i]['size']-=1
            with self.assertRaises(ValueError):self.call(b,bad,row)
        for start in (128,136,138):
            with self.assertRaises(ValueError):self.call(b,m,row,start=start)
        with self.assertRaises(ValueError):self.call(b,m,row,code_size=197)
        bad=copy.deepcopy(row);bad['size']=69
        with self.assertRaises(ValueError):self.call(b,m,bad)
    def test_every_loader_write_intersecting_the_asm_prefix_fails(self):
        b,m,row=fixture()
        for address in range(125,137):
            with self.assertRaises(ValueError):self.call(b,m,row,pages=[[(address,2,0,4)]])
    def test_production_manifest_attributes_only_complete_c_helper(self):
        m=json.loads((ROOT/'tools/game_build_manifest.json').read_text())
        f=extract_mixed_leaf(module(close_streams_body_record_shape()),CLOSE_STREAMS_BODY_PUBLIC,DECL)
        report=c_attribution(m,{NAME:f});self.assertEqual(report['c_code_bytes'],244);self.assertEqual(report['c_data_bytes'],0)
        self.assertEqual(sorted(i['c_code_bytes'] for i in report['images']),[0,61,61,61,61])
        count=0
        for im in m['images']:
            if im['version']=='shared':continue
            prefix=[p for p in im['pieces'] if m['assemblies'][p['assembly']]['source']=='src/game/close_runtime_streams_entries.asm']
            helper=[p for p in im['pieces'] if m['assemblies'][p['assembly']]['source']==NAME]
            self.assertEqual(len(prefix),1);self.assertEqual(len(helper),1)
            self.assertEqual((prefix[0]['start'],prefix[0]['size'],helper[0]['start'],helper[0]['size']),(0,9,0,61))
            self.assertEqual(prefix[0]['offset']+9,helper[0]['offset']);count+=1
        self.assertEqual(count,4)

if __name__=='__main__':unittest.main()
