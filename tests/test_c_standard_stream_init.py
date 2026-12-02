import copy
import hashlib
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (STANDARD_INIT_PUBLIC,STANDARD_INIT_TEMPLATE,STANDARD_INIT_BINDINGS,
                      standard_init_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import mixed_leaf_targets,MIXED_ASSEMBLY_TARGETS
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT

ENTRY=REPLACEMENTS['src/game/initialize_standard_streams.asm'];DECL=ENTRY['mixed32']

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class StandardStreamInitTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(standard_init_record_shape()),STANDARD_INIT_PUBLIC,DECL)
    def test_complete_module_six_operands_and_two_flag_writes(self):
        f=self.fragment();self.assertEqual(len(f),61);self.assertEqual(f.data,STANDARD_INIT_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256']);self.assertEqual(len(standard_init_record_shape()),23)
        raw=f.bind({'STANDARD_STREAMS':1000,'STREAM_LIST':5000,'STANDARD_STREAM_BUFFER_FLAGS':1065,'FUNCTION_23658':1500})
        self.assertEqual([int.from_bytes(raw[o:o+4],'little') for o in (3,24,34,46,53)],[1000,5000,5000,1065,1065])
        self.assertEqual(int.from_bytes(raw[15:19],'little',signed=True)+19,1500)
        self.assertEqual(raw[44:46],bytes.fromhex('8025'));self.assertEqual(raw[50],0xf8)
        self.assertEqual(raw[51:53],bytes.fromhex('800d'));self.assertEqual(raw[57],4)
    def test_every_fixed_record_byte_and_module_boundary(self):
        shape=standard_init_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),STANDARD_INIT_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),STANDARD_INIT_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,STANDARD_INIT_PUBLIC,DECL)
    def test_only_canonical_six_binding_roles_and_public(self):
        self.assertEqual(mixed32_bindings(DECL),STANDARD_INIT_BINDINGS)
        for i in range(6):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32' if DECL[i]['kind']=='abs32' else 'abs32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):extract_mixed_leaf(module(standard_init_record_shape()),STANDARD_INIT_PUBLIC,bad)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(standard_init_record_shape()),'other_',DECL)
    def test_existing_roots_stderr_field_and_allocator_entry(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='initialize_standard_streams');edition=copy.deepcopy(row['editions'][0])
        key=edition['version'],edition['name'];mapping=MAP_LOAD_LAYOUT[key]
        start=mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
        standard=edition['values']['STANDARD_STREAMS'];root=edition['values']['STREAM_LIST']
        def call(e=edition,r=row,d=None):
            values=dict(e['calls'],CODE_BASE=start) if d is None else d
            with patch('qualify_c.runtime_stream_global_targets',return_value={'STREAM_LIST':(root,4)}),\
                 patch('qualify_c.runtime_standard_stream_targets',return_value={'STANDARD_STREAMS':(standard,2),'STANDARD_STREAMS_END':(standard+520,2)}):
                return mixed_leaf_targets(self.fragment(),r,e,mapping,start,*key,values,b'')
        expected,absolute,relative=call()
        self.assertEqual(expected,{3:(2,standard,2),24:(2,root,4),34:(2,root,4),46:(2,standard+65,2),53:(2,standard+65,2)})
        self.assertEqual(len(absolute),5);self.assertEqual([r['offset'] for r in relative],[15])
        for name in edition['values']:
            for shift in (1,26):
                bad=copy.deepcopy(edition);bad['values'][name]+=shift
                with self.assertRaises(ValueError):call(e=bad)
        d=dict(edition['calls'],CODE_BASE=start,STANDARD_STREAM_BUFFER_FLAGS=standard+64)
        with self.assertRaises(ValueError):call(d=d)
        bad=copy.deepcopy(edition);bad['calls']['FUNCTION_23658']+=1
        with self.assertRaises(ValueError):call(e=bad)
        for i in range(3):
            for field,value in [('target',1),('width',4 if i!=1 else 2),('sites',[4]),('delta',0)]:
                bad=copy.deepcopy(row);bad['fields'][i][field]=value
                with self.assertRaises(ValueError):call(r=bad)
        with patch.dict(MIXED_ASSEMBLY_TARGETS,{'src/game/allocate_memory.asm':'other_'}),self.assertRaises(ValueError):call()

if __name__=='__main__':unittest.main()
