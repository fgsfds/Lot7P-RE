import copy
from dataclasses import asdict
import hashlib
import sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (MUSIC_CONFIG1_PUBLIC,MUSIC_CONFIG1_TEMPLATE,MUSIC_CONFIG1_BINDINGS,
    Mixed32Fragment,extract_mixed_leaf,mixed32_bindings,music_config1_record_shape)
from qualify_c import (music_config1_context,music_config1_targets,
    MUSIC_CONFIG1_CONTEXT_FIELDS,MUSIC_CONFIG1_INTERIORS,MUSIC_CONFIG1_TARGET_SOURCES)
from verify import ENGINE_HELPER_LAYOUTS
from build_c import REPLACEMENTS

DECL=[{k:v for k,v in asdict(b).items() if k!='symbol_addend'} for b in MUSIC_CONFIG1_BINDINGS]

def module(shape):
    result=bytearray()
    for tag,data in shape:
        record=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result.extend(record+bytes([-sum(record)&255]))
    return bytes(result)

class MusicConfig1Tests(unittest.TestCase):
    def fragment(self):
        return extract_mixed_leaf(module(music_config1_record_shape()),MUSIC_CONFIG1_PUBLIC,DECL)

    def test_complete_object_and_every_record_byte(self):
        f=self.fragment();self.assertEqual(f.data,MUSIC_CONFIG1_TEMPLATE);self.assertEqual(len(f),160)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),REPLACEMENTS['src/game/configure_music_callbacks_1.asm']['sha256'])
        shape=music_config1_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i in (4,5) and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),MUSIC_CONFIG1_PUBLIC,DECL)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),MUSIC_CONFIG1_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,MUSIC_CONFIG1_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)

    def test_canonical_declarations_only(self):
        for i,b in enumerate(DECL):
            for key,value in [('offset',b['offset']+1),('offset',float(b['offset'])),('symbol','other_'),('define','OTHER'),('target_source','other.asm'),('kind','abs32' if b['kind']=='rel32' else 'rel32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        for bad in (DECL[:-1],DECL*2,list(reversed(DECL))):
            with self.assertRaises(ValueError):mixed32_bindings(bad)

    def fixture(self):
        # Synthetic bytes isolate placement, relocation and binding checks.
        # The real four-edition qualification separately proves native hashes/ABI.
        start=500;src='src/game/configure_music_callbacks_1.asm'
        starts={'src/game/audio_library_2da30.asm':4096,'src/game/audio_backend_26954.asm':8192,'src/game/audio_backend_dispatch_2b608.asm':16384,src:start}
        sizes={src:160,'src/game/audio_library_2da30.asm':426,'src/game/audio_backend_26954.asm':4608,'src/game/audio_backend_dispatch_2b608.asm':2365}
        blob=bytearray(32768);anchors={};records=[[] for _ in range(8)];assemblies=[];pieces=[]
        targets={'MUSIC_ERROR':8000}
        for define,delta in MUSIC_CONFIG1_INTERIORS.items():targets[define]=starts[MUSIC_CONFIG1_TARGET_SOURCES[define]]+delta
        for source,at in starts.items():
            code=bytearray(sizes[source])
            if source==src:
                defs={b.define:targets[b.define]-start if b.kind=='rel32' else targets[b.define] for b in MUSIC_CONFIG1_BINDINGS}
                code[:]=self.fragment().bind(defs)
            for field in MUSIC_CONFIG1_CONTEXT_FIELDS[source]:
                for site in field['sites']:
                    target=int.from_bytes(code[site:site+4],'little') if source==src else 100
                    code[site:site+4]=target.to_bytes(4,'little')
                    records[(at+site)//4096].append(((at+site)%4096,field['target'],target,field['width']))
                    if (at+site)%4096>4092:records[(at+site)//4096+1].append(((at+site)%4096-4096,field['target'],target,field['width']))
            blob[at:at+len(code)]=code;anchors[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),start=0,size=len(code),offset=at));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);identity=hashlib.sha256(blob).hexdigest()
        manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=identity,size=len(blob),pieces=pieces)])
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='configure_music_callbacks_1')
        edition=dict(values={b.define:targets[b.define] for b in MUSIC_CONFIG1_BINDINGS if b.kind=='abs32'},calls={b.define:targets[b.define]-start for b in MUSIC_CONFIG1_BINDINGS if b.kind=='rel32'})
        defines=dict(CODE_BASE=start,**edition['values'],**edition['calls'])
        def call(f=None,r=row,e=edition,d=defines,b=blob,pages=records,m=manifest,context=False):
            with patch('qualify_c.MUSIC_CONFIG1_ANCHORS',{('unit','test'):anchors}),patch.dict('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,data_size=2000000),pages,0)),patch('qualify_c.fade_state_targets',return_value=8000),patch('qualify_c.json.loads',return_value=m):
                if context:return music_config1_context(b,m,'unit','test',start)
                return music_config1_targets(self.fragment() if f is None else f,r,e,start,'unit','test',dict(d),b)
        return call,row,edition,defines,blob,records,manifest

    def test_native_interiors_and_all_absolute_roles(self):
        call,row,e,d,b,pages,m=self.fixture();expected,absolute,relative=call()
        self.assertEqual((len(expected),len(absolute),len(relative)),(11,11,4))
        self.assertEqual([(x['offset'],x['interior_offset']) for x in relative],[(6,0xb8),(100,0xa20),(109,0xb88),(130,0x550)])
        for b in MUSIC_CONFIG1_BINDINGS:
            bad=copy.deepcopy(e);bad['calls' if b.kind=='rel32' else 'values'][b.define]+=1
            with self.assertRaises(ValueError):call(e=bad)
            bad=dict(d);bad[b.define]+=1
            with self.assertRaises(ValueError):call(d=bad)
        for field in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][field]['width']=1
            with self.assertRaises(ValueError):call(r=bad)
        bad=bytearray(MUSIC_CONFIG1_TEMPLATE);bad[-1]^=1
        with self.assertRaises(ValueError):call(f=Mixed32Fragment(bytes(bad),MUSIC_CONFIG1_BINDINGS))

    def test_native_contexts_complete_unique_unsliced(self):
        call,_,_,_,_,_,m=self.fixture()
        for i in range(4):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):call(m=bad,context=True)
        bad=copy.deepcopy(m);bad['images'][0]['sha256']='0'*64
        with self.assertRaises(ValueError):call(m=bad,context=True)

    def test_context_identity_and_physical_relocations(self):
        call,_,_,_,blob,pages,m=self.fixture()
        for at in (500,4096,8192,16384):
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

if __name__=='__main__':unittest.main()
