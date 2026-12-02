import copy
import hashlib
from pathlib import Path
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (HEAP_TAIL_PUBLIC,HEAP_TAIL_TEMPLATE,HEAP_TAIL_BINDINGS,
                      heap_tail_record_shape,extract_absolute_leaf,abs32_bindings)
from qualify_c import heap_tail_targets,absolute_leaf_targets
from verify import ENGINE_HELPER_LAYOUTS

ENTRY=REPLACEMENTS['src/game/heap_tail_size.asm']
DECL=ENTRY['abs32']

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class HeapTailObjectTests(unittest.TestCase):
    def fragment(self):return extract_absolute_leaf(module(heap_tail_record_shape()),HEAP_TAIL_PUBLIC,DECL)
    def test_complete_module_and_three_bound_operands(self):
        f=self.fragment();self.assertEqual(f.data,HEAP_TAIL_TEMPLATE)
        self.assertEqual(len(f),38);self.assertEqual(len(heap_tail_record_shape()),23)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        self.assertEqual(f.bind({'HEAP_BLOCK_HEAD':100,'HEAP_LAST_REGION':140,'PROGRAM_BREAK':204})[3:7],(100).to_bytes(4,'little'))
        raw=f.bind({'HEAP_BLOCK_HEAD':100,'HEAP_LAST_REGION':140,'PROGRAM_BREAK':204})
        self.assertEqual([int.from_bytes(raw[o:o+4],'little') for o in (3,11,24)],[100,140,204])
    def test_every_fixed_record_byte_and_record_boundary(self):
        shape=heap_tail_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_absolute_leaf(module(bad),HEAP_TAIL_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_absolute_leaf(module(bad),HEAP_TAIL_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_absolute_leaf(raw,HEAP_TAIL_PUBLIC,DECL)
    def test_canonical_declarations_and_public_only(self):
        self.assertEqual(abs32_bindings(DECL),HEAP_TAIL_BINDINGS)
        for i in range(3):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):extract_absolute_leaf(module(heap_tail_record_shape()),HEAP_TAIL_PUBLIC,bad)
        with self.assertRaises(ValueError):extract_absolute_leaf(module(heap_tail_record_shape()),'other_',DECL)
    def test_independent_caller_roles(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='heap_tail_size')
        targets={'HEAP_BLOCK_HEAD':100,'HEAP_LAST_REGION':140,'PROGRAM_BREAK':204}
        edition=dict(values=targets)
        def call(e=edition,r=row,d=None):
            with patch('qualify_c.heap_tail_targets',return_value=targets):
                return absolute_leaf_targets(self.fragment(),r,e,None,1000,'unit','test',{} if d is None else d,b'')
        expected,absolute=call();self.assertEqual(expected,{3:(2,100,2),11:(2,140,2),24:(2,204,2)})
        self.assertEqual([r['target_source'] for r in absolute],[b.target_source for b in HEAP_TAIL_BINDINGS])
        for name,target in targets.items():
            bad=copy.deepcopy(edition);bad['values'][name]=target+4
            with self.assertRaises(ValueError):call(e=bad)
            with self.assertRaises(ValueError):call(d={name:target+4})
        for i in range(3):
            for key,value in [('width',4),('target',1),('sites',[4]),('delta',0)]:
                bad=copy.deepcopy(row);bad['fields'][i][key]=value
                with self.assertRaises(ValueError):call(r=bad)

def fixture():
    b=bytearray(12288);begin=64;initialized=begin+976;sound=initialized+864
    sentinel=initialized+20
    b[4096+initialized:4096+initialized+32]=b''.join(x.to_bytes(4,'little') for x in (sentinel,0,0xffffffff,0,0,0,sentinel,sentinel))
    anchors={s:[at,size,hashlib.sha256(b[4096+at:4096+at+size]).hexdigest()] for s,at,size in (
        ('src/game/engine_data.asm',begin,976),('src/game/runtime_initialized_state.asm',initialized,864),('src/game/sound_driver_data.asm',sound,2044))}
    assemblies=[dict(source=s,size=size) for s,(_,size,_) in anchors.items()]
    pieces=[dict(assembly=i,start=0,size=size,offset=4096+at) for i,(_, (at,size,_)) in enumerate(anchors.items())]
    m=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=hashlib.sha256(b).hexdigest(),size=len(b),pieces=pieces)])
    l=SimpleNamespace(code_pages=1,data_pages=2,final_page_size=4096,data_size=8192)
    pages=[[],[(initialized+o,2,sentinel,2) for o in (0,24,28)],[]]
    return bytes(b),l,pages,m,anchors

class HeapTailAnchorTests(unittest.TestCase):
    def call(self,b,l,p,m,a):
        m=copy.deepcopy(m);m['images'][0]['sha256']=hashlib.sha256(b).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.HEAP_TAIL_DATA_ANCHORS',{('unit','test'):a}):
            return heap_tail_targets(b,m,'unit','test')
    def test_every_byte_of_all_complete_data_parents(self):
        b,l,p,m,a=fixture();self.assertEqual(self.call(b,l,p,m,a),{'HEAP_BLOCK_HEAD':1024,'HEAP_LAST_REGION':1064,'PROGRAM_BREAK':3892})
        for at,size,_ in a.values():
            for address in range(4096+at,4096+at+size):
                bad=bytearray(b);bad[address]^=1
                with self.subTest(address=address),self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,a)
    def test_unique_complete_unsliced_parents(self):
        b,l,p,m,a=fixture()
        for i in range(3):
            for key,value in [('start',1),('size',1),('offset',m['images'][0]['pieces'][i]['offset']+4)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
            bad=copy.deepcopy(m);bad['assemblies'][i]['size']-=1
            with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
    def test_sentinel_relocations_and_each_intersecting_write(self):
        b,l,p,m,a=fixture()
        for i in range(3):
            bad=copy.deepcopy(p);bad[1].pop(i)
            with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
            bad=copy.deepcopy(p);bad[1].append(bad[1][i])
            with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
            for index,value in [(0,p[1][i][0]+1),(1,1),(2,p[1][i][2]+4),(3,4)]:
                bad=copy.deepcopy(p);r=list(bad[1][i]);r[index]=value;bad[1][i]=tuple(r)
                with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
        for start,size in ((1024,4),(1040,32),(3892,4)):
            for address in range(start-3,start+size):
                bad=copy.deepcopy(p);bad[1].append((address,2,0,2))
                with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
    def test_extents_initial_values_and_parent_adjacency(self):
        b,l,p,m,a=fixture()
        for key,value in [('data_pages',0),('final_page_size',0),('final_page_size',4097),('data_size',8191)]:
            bad=copy.copy(l);setattr(bad,key,value)
            with self.assertRaises(ValueError):self.call(b,bad,p,m,a)
        for address in (1024,1040,1060,1064,3892):
            bad=bytearray(b);bad[4096+address]^=1;anchors=copy.deepcopy(a)
            for source,(at,size,_) in anchors.items():anchors[source][2]=hashlib.sha256(bad[4096+at:4096+at+size]).hexdigest()
            with self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,anchors)
        anchors=copy.deepcopy(a);anchors['src/game/engine_data.asm'][0]+=1
        m['images'][0]['pieces'][0]['offset']+=1
        at,size,_=anchors['src/game/engine_data.asm'];anchors['src/game/engine_data.asm'][2]=hashlib.sha256(b[4096+at:4096+at+size]).hexdigest()
        with self.assertRaises(ValueError):self.call(b,l,p,m,anchors)

if __name__=='__main__':unittest.main()
