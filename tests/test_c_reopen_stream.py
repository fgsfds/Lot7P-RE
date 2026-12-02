import copy
import hashlib
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (REOPEN_STREAM_PUBLIC,REOPEN_STREAM_TEMPLATE,REOPEN_STREAM_BINDINGS,
                      reopen_stream_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import mixed_leaf_targets
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT

ENTRY=REPLACEMENTS['src/game/reopen_stream.asm'];DECL=ENTRY['mixed32']

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class ReopenStreamTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(reopen_stream_record_shape()),REOPEN_STREAM_PUBLIC,DECL)
    def test_complete_module_four_operands_and_flags(self):
        f=self.fragment();self.assertEqual(len(f),71);self.assertEqual(f.data,REOPEN_STREAM_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        self.assertEqual(len(reopen_stream_record_shape()),23)
        raw=f.bind({'STREAM_LIST':128,'ERRNO_ADDRESS':200,'CLOSE_STREAM_INTERNAL':400,'OPEN_STREAM_HANDLE':500})
        self.assertEqual(int.from_bytes(raw[7:11],'little'),128)
        self.assertEqual([int.from_bytes(raw[o:o+4],'little',signed=True)+o+4 for o in (16,48,64)],[200,400,500])
        self.assertEqual(raw[56:63],bytes.fromhex('81610c00400000'))
    def test_every_fixed_record_byte_and_module_boundary(self):
        shape=reopen_stream_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),REOPEN_STREAM_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),REOPEN_STREAM_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,REOPEN_STREAM_PUBLIC,DECL)
    def test_only_canonical_four_binding_roles_and_public(self):
        self.assertEqual(mixed32_bindings(DECL),REOPEN_STREAM_BINDINGS)
        for i in range(4):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32' if i==0 else 'abs32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):extract_mixed_leaf(module(reopen_stream_record_shape()),REOPEN_STREAM_PUBLIC,bad)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(reopen_stream_record_shape()),'other_',DECL)
    def test_existing_independent_root_and_qualified_callees(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='reopen_stream');edition=copy.deepcopy(row['editions'][0])
        key=edition['version'],edition['name'];mapping=MAP_LOAD_LAYOUT[key]
        start=mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
        root=edition['values']['STREAM_LIST']
        def call(e=edition,r=row,d=None):
            values=dict(e['calls'],CODE_BASE=start) if d is None else d
            with patch('qualify_c.runtime_stream_global_targets',return_value={'STREAM_LIST':(root,4)}):
                return mixed_leaf_targets(self.fragment(),r,e,mapping,start,*key,values,b'')
        expected,absolute,relative=call();self.assertEqual(expected,{7:(2,root,4)})
        self.assertEqual(len(absolute),1);self.assertEqual([r['offset'] for r in relative],[16,48,64])
        for name in edition['calls']:
            bad=copy.deepcopy(edition);bad['calls'][name]+=1
            with self.assertRaises(ValueError):call(e=bad)
        bad=copy.deepcopy(edition);bad['values']['STREAM_LIST']+=4
        with self.assertRaises(ValueError):call(e=bad)
        d=dict(edition['calls'],CODE_BASE=start,STREAM_LIST=root+4)
        with self.assertRaises(ValueError):call(d=d)
        for field,value in [('target',1),('width',2),('sites',[8]),('delta',0)]:
            bad=copy.deepcopy(row);bad['fields'][0][field]=value
            with self.assertRaises(ValueError):call(r=bad)
        for b in REOPEN_STREAM_BINDINGS[1:]:
            entry=copy.deepcopy(REPLACEMENTS[b.target_source]);entry['symbol']='other_'
            with patch.dict(REPLACEMENTS,{b.target_source:entry}),self.assertRaises(ValueError):call()

if __name__=='__main__':unittest.main()
