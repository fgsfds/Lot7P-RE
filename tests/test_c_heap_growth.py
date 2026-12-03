import copy
from dataclasses import asdict
import hashlib
import sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (Abs32Fragment,HEAP_GROWTH_PUBLIC,HEAP_GROWTH_BINDING,
    HEAP_GROWTH_TEMPLATE,heap_growth_record_shape,extract_absolute_leaf)
from qualify_c import heap_growth_targets
from verify import ENGINE_HELPER_LAYOUTS
from test_c_music_register import module

DECL=[asdict(HEAP_GROWTH_BINDING)]

class HeapGrowthTests(unittest.TestCase):
    def fragment(self):return extract_absolute_leaf(module(heap_growth_record_shape()),HEAP_GROWTH_PUBLIC,DECL)

    def test_every_module_record_byte_and_declaration(self):
        f=self.fragment();self.assertEqual((len(f),f.data),(11,HEAP_GROWTH_TEMPLATE))
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),REPLACEMENTS['src/game/initialize_heap_growth.asm']['sha256'])
        shape=heap_growth_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_absolute_leaf(module(bad),HEAP_GROWTH_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_absolute_leaf(module(bad),HEAP_GROWTH_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_absolute_leaf(raw,HEAP_GROWTH_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_absolute_leaf(module(shape),'other_',DECL)
        for key,value in [('offset',3),('offset',2.0),('symbol','other'),('define','OTHER'),('target_source','other.asm')]:
            bad=copy.deepcopy(DECL);bad[0][key]=value
            with self.assertRaises(ValueError):extract_absolute_leaf(module(shape),HEAP_GROWTH_PUBLIC,bad)

    def fixture(self):
        # Existing DMA validation independently pins the complete DATA parent.
        # This fixture isolates the new adjacent-slot and public-binding checks.
        blob=bytearray(16384);blob[12096:12100]=(16).to_bytes(4,'little')
        pages=[[(502,2,8000,2)],[],[]]
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='initialize_heap_growth')
        edition=dict(values={'HEAP_GROW_SIZE':8000})
        manifest=dict(format=1,assemblies=[dict(source='src/game/initialize_heap_growth.asm',size=11)],images=[dict(version='unit',program='test',pieces=[dict(assembly=0,start=0,size=11,offset=500)])])
        layout=SimpleNamespace(code_size=4096,code_pages=1,data_size=8192,data_pages=2,final_page_size=4096)
        def call(f=None,r=row,e=edition,d=None,b=bytes(blob),p=pages,m=manifest,error=8004,l=layout):
            with patch('qualify_c.dma_validator_targets',return_value={'DMA_ERROR':error}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.json.loads',return_value=m):
                return heap_growth_targets(self.fragment() if f is None else f,r,e,500,'unit','test',{'CODE_BASE':500} if d is None else d,b)
        return call,row,edition,bytes(blob),pages,manifest,layout

    def test_anchored_slot_and_exact_binding(self):
        call,r,e,b,p,m,l=self.fixture();expected,absolute=call()
        self.assertEqual(expected,{2:(2,8000,2)})
        self.assertEqual(absolute[0]['target_source'],'src/game/runtime_file_and_opl_data.asm')
        self.assertEqual(call(d={'CODE_BASE':500,'HEAP_GROW_SIZE':8000}),(expected,absolute))
        for d in ({'CODE_BASE':501},{'CODE_BASE':500,'HEAP_GROW_SIZE':8004}):
            with self.assertRaises(ValueError):call(d=d)
        bad=copy.deepcopy(e);bad['values']['HEAP_GROW_SIZE']+=4
        with self.assertRaises(ValueError):call(e=bad)
        for key,value in [('size',10),('fields',[])]:
            bad=copy.deepcopy(r);bad[key]=value
            with self.assertRaises(ValueError):call(r=bad)
        with self.assertRaises(ValueError):call(f=Abs32Fragment(HEAP_GROWTH_TEMPLATE[:-1]+b'\0',(HEAP_GROWTH_BINDING,)))

    def test_slot_initialization_alignment_bounds_and_no_relocation(self):
        call,r,e,b,p,m,l=self.fixture()
        for error in (8005,3,9004):
            with self.assertRaises(ValueError):call(error=error)
        bad=bytearray(b);bad[12096]^=1
        with self.assertRaises(ValueError):call(b=bytes(bad))
        bad=copy.deepcopy(p);bad[2].append((3903,2,8000,2))
        with self.assertRaises(ValueError):call(p=bad)

    def test_physical_fixup_projection(self):
        call,r,e,b,p,m,l=self.fixture()
        for pages in ([[],[],[]],[p[0]*2,[],[]],[[],[(-3594,2,8000,2)],[]],[[(502,1,8000,4)],[],[]],[[(502,2,8004,2)],[],[]]):
            with self.assertRaises(ValueError):call(p=pages)

    def test_complete_unique_public_placement(self):
        call,r,e,b,p,m,l=self.fixture()
        bad=copy.deepcopy(m);bad['format']=2
        with self.assertRaises(ValueError):call(m=bad)
        for key,value in [('start',1),('size',10),('offset',501)]:
            bad=copy.deepcopy(m);bad['images'][0]['pieces'][0][key]=value
            with self.assertRaises(ValueError):call(m=bad)
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):call(m=bad)
        bad=copy.deepcopy(m);bad['assemblies'][0]['size']=10
        with self.assertRaises(ValueError):call(m=bad)

    def test_instruction_span_cannot_be_reclassified_or_sliced(self):
        call,*_=self.fixture();entry=REPLACEMENTS['src/game/initialize_heap_growth.asm']
        for key,value in [('kind','data'),('size',10),('entry_offset',1),('data_ranges',[[0,1]]),('symbol','other_')]:
            with patch.dict(entry,{key:value}),self.assertRaises(ValueError):call()

if __name__=='__main__':unittest.main()
