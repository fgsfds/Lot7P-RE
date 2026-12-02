import copy
import hashlib
from pathlib import Path
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (SCAN_FLOAT_PUBLIC,SCAN_FLOAT_TEMPLATE,SCAN_FLOAT_BINDING,
                      scan_float_record_shape,extract_relocatable_leaf)
from qualify_c import scan_float_call_target,scan_float_relative_target,require_expected_intersecting_fixups

ENTRY=REPLACEMENTS['src/game/scan_floating_argument.asm']
DECL=ENTRY['rel32']

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class ScanFloatObjectTests(unittest.TestCase):
    def fragment(self):return extract_relocatable_leaf(module(scan_float_record_shape()),SCAN_FLOAT_PUBLIC,DECL)
    def test_complete_module_native_store_and_call(self):
        f=self.fragment();self.assertEqual(len(f),14);self.assertEqual(f.data,SCAN_FLOAT_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        self.assertEqual(len(scan_float_record_shape()),28)
        self.assertEqual(f.data[10:],bytes.fromhex('dd1b5bc3'))
        self.assertEqual(int.from_bytes(f.bind({'FUNCTION_3B1B2':-100})[6:10],'little',signed=True),-110)
    def test_every_fixed_record_byte_and_module_boundary(self):
        shape=scan_float_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                if i==4 and 2<=j<6:
                    self.assertEqual(extract_relocatable_leaf(module(bad),SCAN_FLOAT_PUBLIC,DECL).data,SCAN_FLOAT_TEMPLATE)
                else:
                    with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_relocatable_leaf(module(bad),SCAN_FLOAT_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_relocatable_leaf(module(bad),SCAN_FLOAT_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_relocatable_leaf(raw,SCAN_FLOAT_PUBLIC,DECL)
    def test_only_canonical_call_and_public(self):
        for key,value in [('offset',7),('offset',6.0),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
            bad=copy.deepcopy(DECL);bad[0][key]=value
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(scan_float_record_shape()),SCAN_FLOAT_PUBLIC,bad)
        with self.assertRaises(ValueError):extract_relocatable_leaf(module(scan_float_record_shape()),'other_',DECL)
    def test_caller_interior_role_and_all_intersecting_leaf_writes(self):
        f=self.fragment();start=1000
        def call(d=None,row=None):
            with patch('qualify_c.scan_float_call_target',return_value=2000):
                return scan_float_relative_target(f,SCAN_FLOAT_BINDING,{'source':'scan_floating_argument'} if row is None else row,{'FUNCTION_3B1B2':1000} if d is None else d,start,b'',{},'unit','test')
        self.assertEqual(call()['interior_offset'],589);self.assertEqual(call()['code_offset'],2000)
        for delta in (999,1001,411):
            with self.assertRaises(ValueError):call(d={'FUNCTION_3B1B2':delta})
        with self.assertRaises(ValueError):call(row={'source':'other'})
        for address in range(start-3,start+14):
            with self.assertRaises(ValueError):require_expected_intersecting_fixups([[(address,2,0,2)]],start,14,{})

def fixture():
    b=bytearray(8192);start=128;size=1021
    b[start+589:start+603]=bytes.fromhex('535156575589e583ec28528945f4')
    fix={916:(2,80,2),923:(2,80,2),931:(2,84,2),1016:(2,88,2)}
    for offset,(_,target,_) in fix.items():b[start+offset:start+offset+4]=target.to_bytes(4,'little')
    a=[start,size,hashlib.sha256(b[start:start+size]).hexdigest(),fix]
    m=dict(format=1,assemblies=[dict(source='src/game/runtime_float_3af65.asm',size=size)],images=[dict(version='unit',program='test',sha256=hashlib.sha256(b).hexdigest(),size=len(b),pieces=[dict(assembly=0,start=0,size=size,offset=start)])])
    l=SimpleNamespace(code_size=4096)
    pages=[[(start+o,*target) for o,target in fix.items()],[]]
    return bytes(b),l,pages,m,a

class ScanFloatAnchorTests(unittest.TestCase):
    def call(self,b,l,p,m,a):
        m=copy.deepcopy(m);m['images'][0]['sha256']=hashlib.sha256(b).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.SCAN_FLOAT_CODE_ANCHORS',{('unit','test'):a}):
            return scan_float_call_target(b,m,'unit','test')
    def test_every_complete_parent_byte(self):
        b,l,p,m,a=fixture();self.assertEqual(self.call(b,l,p,m,a),717)
        for address in range(a[0],a[0]+a[1]):
            bad=bytearray(b);bad[address]^=1
            with self.subTest(address=address),self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,a)
    def test_unique_unsliced_complete_parent_and_code_bounds(self):
        b,l,p,m,a=fixture()
        for key,value in [('start',1),('size',1020),('offset',129)]:
            bad=copy.deepcopy(m);bad['images'][0]['pieces'][0][key]=value
            with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][0])
        with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.deepcopy(m);bad['assemblies'][0]['size']=1020
        with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        with self.assertRaises(ValueError):self.call(b,SimpleNamespace(code_size=1148),p,m,a)
    def test_exact_canonical_relocation_records_and_all_intersections(self):
        b,l,p,m,a=fixture()
        for i in range(4):
            bad=copy.deepcopy(p);bad[0].pop(i)
            with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
            bad=copy.deepcopy(p);bad[0].append(bad[0][i])
            with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
            for field,value in [(0,p[0][i][0]+1),(1,1),(2,p[0][i][2]+4),(3,4)]:
                bad=copy.deepcopy(p);r=list(bad[0][i]);r[field]=value;bad[0][i]=tuple(r)
                with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
        for address in range(a[0]-3,a[0]+a[1]):
            bad=copy.deepcopy(p);bad[0].append((address,2,0,2))
            with self.assertRaises(ValueError):self.call(b,l,bad,m,a)
    def test_exact_interior_prologue_even_with_rebased_anchor_hash(self):
        b,l,p,m,a=fixture()
        for address in range(a[0]+589,a[0]+603):
            bad=bytearray(b);bad[address]^=1;anchor=copy.deepcopy(a);anchor[2]=hashlib.sha256(bad[a[0]:a[0]+a[1]]).hexdigest()
            with self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,anchor)

if __name__=='__main__':unittest.main()
