import copy
from dataclasses import asdict
import hashlib
import sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (FX11_PUBLIC,FX11_TEMPLATE,FX11_BINDINGS,
    Fx11Fragment,extract_mixed_leaf,mixed32_bindings,fx11_record_shape)
from qualify_c import (fx11_context,fx11_targets,
    FX11_CONTEXT_FIELDS,FX11_INTERIORS,FX11_TARGET_SOURCES)
from verify import ENGINE_HELPER_LAYOUTS
from build_c import REPLACEMENTS

DECL=[{k:v for k,v in asdict(b).items() if k!='symbol_addend'} for b in FX11_BINDINGS]

def module(shape):
    result=bytearray()
    for tag,data in shape:
        record=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result.extend(record+bytes([-sum(record)&255]))
    return bytes(result)

class Fx11Tests(unittest.TestCase):
    def fragment(self):
        return extract_mixed_leaf(module(fx11_record_shape()),FX11_PUBLIC,DECL)

    def test_complete_object_and_every_record_byte(self):
        f=self.fragment();self.assertEqual(f.data,FX11_TEMPLATE);self.assertEqual(len(f),208)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),REPLACEMENTS['src/game/fx_operation_11.asm']['sha256'])
        shape=fx11_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),FX11_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),FX11_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,FX11_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)

    def test_canonical_declarations_only(self):
        for i,b in enumerate(DECL):
            for key,value in [('offset',b['offset']+1),('offset',float(b['offset'])),('symbol','other_'),('define','OTHER'),('target_source','other.asm'),('kind','abs32' if b['kind']=='rel32' else 'rel32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        for bad in (DECL[:-1],DECL*2,list(reversed(DECL))):
            with self.assertRaises(ValueError):mixed32_bindings(bad)

    def test_qualification_requires_each_complete_edition_before_reading(self):
        from qualify_c import qualify
        row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='fx_operation_11'))
        cases=[]
        bad=copy.deepcopy(row);bad['editions']=[];cases.append(bad)
        bad=copy.deepcopy(row);bad['editions'].pop();cases.append(bad)
        bad=copy.deepcopy(row);bad['editions'][0]=copy.deepcopy(bad['editions'][1]);cases.append(bad)
        bad=copy.deepcopy(row);bad['editions'][0]['name']='other';cases.append(bad)
        for size in (0,207,208.0):
            bad=copy.deepcopy(row);bad['editions'][0]['size']=size;cases.append(bad)
        bad=copy.deepcopy(row);bad['size']=0;cases.append(bad)
        fragments={'src/game/fx_operation_11.asm':self.fragment()}
        for bad in cases:
            with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[bad]),patch.object(Path,'read_bytes',side_effect=AssertionError('reference read reached')),self.assertRaisesRegex(ValueError,'four unique complete'):
                qualify('unused',fragments)
        # A valid four-edition row reaches reference reading; no fake reference
        # bytes or successful qualification receipts are supplied by this test.
        with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch.object(Path,'read_bytes',side_effect=AssertionError('reference read reached')),self.assertRaisesRegex(AssertionError,'reference read reached'):
            qualify('unused',fragments)

    def fixture(self):
        # Synthetic bytes isolate placement, relocation and binding checks.
        # The real four-edition qualification separately proves native hashes/ABI.
        start=500;src='src/game/fx_operation_11.asm'
        starts={'src/game/audio_backend_dispatch_29795.asm':4096,'src/game/audio_backend_dispatch_29ebd.asm':12288,'src/game/audio_backend_query_28820.asm':20480,'src/game/audio_backend_query_2b1d0.asm':24576,src:start}
        sizes={src:208,'src/game/audio_backend_dispatch_29795.asm':1344,'src/game/audio_backend_dispatch_29ebd.asm':3683,'src/game/audio_backend_query_28820.asm':1297,'src/game/audio_backend_query_2b1d0.asm':832}
        blob=bytearray(49152);blob[40768:40772]=bytes.fromhex('ffffffff');anchors={};records=[[] for _ in range(12)];assemblies=[];pieces=[]
        targets={'FX_DEVICE':8000,'FX_ERROR':8004}
        for define,delta in FX11_INTERIORS.items():targets[define]=starts[FX11_TARGET_SOURCES[define]]+delta
        for source,at in starts.items():
            code=bytearray(sizes[source])
            if source==src:
                defs=dict(CODE_BASE=start,**{b.define:targets[b.define]-start if b.kind=='rel32' else targets[b.define] for b in FX11_BINDINGS})
                code[:]=self.fragment().bind(defs)
            for field in FX11_CONTEXT_FIELDS[source]:
                for site in field['sites']:
                    target=int.from_bytes(code[site:site+4],'little') if source==src else 100
                    code[site:site+4]=target.to_bytes(4,'little')
                    records[(at+site)//4096].append(((at+site)%4096,field['target'],target,field['width']))
                    if (at+site)%4096>4092:records[(at+site)//4096+1].append(((at+site)%4096-4096,field['target'],target,field['width']))
            blob[at:at+len(code)]=code;anchors[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),start=0,size=len(code),offset=at));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);identity=hashlib.sha256(blob).hexdigest()
        manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=identity,size=len(blob),pieces=pieces)])
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='fx_operation_11')
        edition=dict(values={b.define:targets[b.define] for b in FX11_BINDINGS if b.kind=='abs32'},calls={b.define:targets[b.define]-start for b in FX11_BINDINGS if b.kind=='rel32'})
        defines=dict(CODE_BASE=start,**edition['values'],**edition['calls'])
        def call(f=None,r=row,e=edition,d=defines,b=blob,pages=records,m=manifest,context=False,repin=False,last=7980,data_size=16384,stored=16384):
            current_identity=identity
            if repin:
                current_identity=hashlib.sha256(b).hexdigest();m=copy.deepcopy(m)
                m['images'][0]['sha256']=current_identity
            with patch('qualify_c.FX11_ANCHORS',{('unit','test'):anchors}),patch.dict('qualify_c.TARGETS',{('unit','test'):current_identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=data_size,data_pages=(stored+4095)//4096,final_page_size=((stored-1)%4096)+1),pages,0)),patch('qualify_c.heap_tail_targets',return_value={'HEAP_LAST_REGION':last}),patch('qualify_c.json.loads',return_value=m):
                if context:return fx11_context(b,m,'unit','test',start)
                return fx11_targets(self.fragment() if f is None else f,r,e,start,'unit','test',dict(d),b)
        return call,row,edition,defines,blob,records,manifest

    def test_native_interiors_and_all_absolute_roles(self):
        call,row,e,d,b,pages,m=self.fixture();expected,absolute,relative=call()
        self.assertEqual((len(expected),len(absolute),len(relative)),(15, 15, 4))
        self.assertEqual([(x['offset'],x['interior_offset']) for x in relative],[(61, 482), (96, 2799), (127, 184), (158, 84)])
        for b in FX11_BINDINGS:
            bad=copy.deepcopy(e);bad['calls' if b.kind=='rel32' else 'values'][b.define]+=1
            with self.assertRaises(ValueError):call(e=bad)
            bad=dict(d);bad[b.define]+=1
            with self.assertRaises(ValueError):call(d=bad)
        for field in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][field]['width']=1
            with self.assertRaises(ValueError):call(r=bad)
        bad=bytearray(FX11_TEMPLATE);bad[-1]^=1
        with self.assertRaises(ValueError):call(f=Fx11Fragment(bytes(bad),FX11_BINDINGS))

    def test_native_contexts_complete_unique_unsliced(self):
        call,_,_,_,_,_,m=self.fixture()
        for i in range(5):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):call(m=bad,context=True)
        bad=copy.deepcopy(m);bad['images'][0]['sha256']='0'*64
        with self.assertRaises(ValueError):call(m=bad,context=True)

    def test_context_identity_and_physical_relocations(self):
        call,_,_,_,blob,pages,m=self.fixture()
        for at in (500,4096,12288,20480,24576):
            bad=bytearray(blob);bad[at]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),context=True)
        for page_index,page in enumerate(pages):
            for i in range(len(page)):
                bad=copy.deepcopy(pages);s,obj,target,width=bad[page_index][i];bad[page_index][i]=(s,obj,target+1,width)
                with self.assertRaises(ValueError):call(pages=bad)
            if not page:continue
            bad=copy.deepcopy(pages);bad[page_index].pop()
            with self.assertRaises(ValueError):call(pages=bad)
            bad=copy.deepcopy(pages);bad[page_index].append(page[0])
            with self.assertRaises(ValueError):call(pages=bad)
        bad=copy.deepcopy(pages);s,obj,target,width=bad[1].pop(0);bad[2].append((s-4096,obj,target,width))
        with self.assertRaises(ValueError):call(pages=bad)

    def test_table_attribution_and_initialized_device_slot(self):
        call,r,e,d,blob,pages,m=self.fixture()
        entry=REPLACEMENTS['src/game/fx_operation_11.asm']
        for key,value in [('entry_offset',0),('data_ranges',[]),('kind','data'),('size',207)]:
            with patch.dict(entry,{key:value}),self.assertRaises(ValueError):call()
        f=self.fragment();bad=copy.copy(f);object.__setattr__(bad,'internal_targets',((0,54),)+f.internal_targets[1:])
        with self.assertRaises(ValueError):call(f=bad)
        bad=bytearray(blob);bad[40768]=0
        # Repin synthetic identity to reach the slot check; the real heap-parent
        # validator is stubbed here and exercised by full reference qualification.
        with self.assertRaises(ValueError):call(b=bytes(bad),repin=True)
        bad=bytearray(blob);bad[40772]=1
        with self.assertRaisesRegex(ValueError,'FX error'):call(b=bytes(bad),repin=True)
        with self.assertRaisesRegex(ValueError,'FX error'):call(stored=8004)
        bad=copy.deepcopy(pages);bad[9].append((3908,2,8004,2))
        with self.assertRaises(ValueError):call(pages=bad)
        for last in (7981,-22,20000):
            with self.assertRaises(ValueError):call(last=last)
        bad=copy.deepcopy(pages);bad[9].append((3903,2,8000,2))
        with self.assertRaises(ValueError):call(pages=bad)

if __name__=='__main__':unittest.main()
