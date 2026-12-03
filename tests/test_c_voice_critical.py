import copy
from dataclasses import asdict
import hashlib
import sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from omf_leaf import (VOICE_CRITICAL_PUBLICS,VOICE_RESET_BINDINGS,VOICE_INCREMENT_BINDINGS,
    VOICE_RESET_TEMPLATE,VOICE_INCREMENT_TEMPLATE,VoiceResetFragment,VoiceIncrementFragment,
    abs32_bindings,extract_absolute_leaf,voice_critical_record_shape)
from qualify_c import voice_critical_context,voice_critical_targets,VOICE_CRITICAL_FIELDS,qualify
from build_c import REPLACEMENTS
from verify import ENGINE_HELPER_LAYOUTS

RESET='src/game/voice_support_35be8.asm';INCREMENT='src/game/voice_support_35bfb.asm'
ENTER='src/game/voice_support_35c03.asm';LEAVE='src/game/voice_support_35c22.asm'
SPECS={RESET:('lot7p_reset_voice_critical_state_',VOICE_RESET_BINDINGS,VOICE_RESET_TEMPLATE),
       INCREMENT:('lot7p_increment_voice_critical_depth_',VOICE_INCREMENT_BINDINGS,VOICE_INCREMENT_TEMPLATE)}

def module(shape):
    out=bytearray()
    for tag,data in shape:
        r=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data;out.extend(r+bytes([-sum(r)&255]))
    return bytes(out)

class VoiceCriticalTests(unittest.TestCase):
    def fragment(self,source=RESET):
        public,bindings,_=SPECS[source]
        return extract_absolute_leaf(module(voice_critical_record_shape()),public,[asdict(b) for b in bindings])

    def test_both_procedures_and_every_complete_record_byte(self):
        shape=voice_critical_record_shape()
        for source,(public,bindings,data) in SPECS.items():
            self.assertEqual(self.fragment(source).data,data)
            self.assertEqual(hashlib.sha256(data).hexdigest(),REPLACEMENTS[source]['sha256'])
            for i,(tag,body) in enumerate(shape):
                for j in range(len(body)):
                    if i==4 and 2<=j<6:continue
                    changed=bytearray(body);changed[j]^=1;bad=list(shape);bad[i]=(tag,bytes(changed))
                    with self.subTest(source=source,record=i,byte=j),self.assertRaises(ValueError):
                        extract_absolute_leaf(module(bad),public,[asdict(b) for b in bindings])
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_absolute_leaf(module(bad),public,[asdict(b) for b in bindings])
        self.assertEqual((len(VOICE_RESET_TEMPLATE),len(VOICE_INCREMENT_TEMPLATE)),(19,8))

    def test_canonical_bindings_and_public_selection(self):
        for source,(public,bindings,_) in SPECS.items():
            decl=[asdict(b) for b in bindings]
            for i,b in enumerate(decl):
                for key,value in [('offset',b['offset']+1),('offset',float(b['offset'])),('symbol','other_'),('define','OTHER'),('target_source','other.asm')]:
                    bad=copy.deepcopy(decl);bad[i][key]=value
                    with self.assertRaises(ValueError):abs32_bindings(bad)
            for bad in (decl[:-1],decl+decl,[]):
                with self.assertRaises(ValueError):abs32_bindings(bad)
            for wrong in ('other_',next(p for p in VOICE_CRITICAL_PUBLICS if p!=public)):
                with self.assertRaises(ValueError):extract_absolute_leaf(module(voice_critical_record_shape()),wrong,decl)

    def fixture(self):
        # Synthetic CODE/LE pages isolate the new word/BSS and placement checks.
        # The initialized-data/note-BSS primitive is stubbed; real four-edition
        # qualification independently exercises that existing complete anchor.
        starts={RESET:4090,INCREMENT:4109,ENTER:4117,LEAVE:4148};sizes={RESET:19,INCREMENT:8,ENTER:30,LEAVE:54}
        state,depth=8000,20000;targets={'STATE_332C':state,'VOICE_CRITICAL_DEPTH':depth,'VOICE_PENDING_FLAGS':depth-2}
        blob=bytearray(49152);pages=[[] for _ in range(16)];assemblies=[];pieces=[];anchors={}
        for source,at in starts.items():
            code=bytearray(sizes[source])
            if source in SPECS:code[:]=self.fragment(source).bind(targets)
            if source==ENTER:code[14:18]=(starts[INCREMENT]-at-18).to_bytes(4,'little',signed=True)
            for site,define,width in VOICE_CRITICAL_FIELDS[source]:
                target=targets[define];code[site:site+4]=target.to_bytes(4,'little');absolute=at+site
                pages[absolute//4096].append((absolute%4096,2,target,width))
                if absolute%4096>4092:pages[absolute//4096+1].append((absolute%4096-4096,2,target,width))
            blob[at:at+len(code)]=code;anchors[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),offset=at,start=0,size=len(code)));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);identity=hashlib.sha256(blob).hexdigest()
        manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=identity,size=len(blob),pieces=pieces)])
        rows={s:copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(s).stem)) for s in SPECS}
        def call(source=RESET,row=None,edition=None,defines=None,fragment=None,b=blob,m=manifest,p=pages,pins=anchors,
                 init_state=state,init_depth=depth,stored=16384,virtual=32768,repin=False,context=False):
            row=rows[source] if row is None else row
            edition=dict(values={key:targets[key] for _,key,_ in VOICE_CRITICAL_FIELDS[source]},calls={}) if edition is None else edition
            defines=dict(CODE_BASE=starts[source],**edition['values']) if defines is None else defines
            ident=hashlib.sha256(b).hexdigest() if repin else identity
            if repin:m=copy.deepcopy(m);m['images'][0]['sha256']=ident
            layout=SimpleNamespace(code_size=32768,code_pages=8,data_size=virtual,data_pages=(stored+4095)//4096,final_page_size=((stored-1)%4096)+1)
            with patch('qualify_c.VOICE_CRITICAL_CODE_ANCHORS',{('unit','test'):pins}),patch.dict('qualify_c.TARGETS',{('unit','test'):ident}),patch('qualify_c.parse',return_value=(layout,p,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32F8':init_state-52,'STATE_F5DBC':init_depth+24}),patch('qualify_c.json.loads',return_value=m):
                if context:return voice_critical_context(b,m,'unit','test')
                return voice_critical_targets(self.fragment(source) if fragment is None else fragment,row,edition,starts[source],'unit','test',dict(defines),b)
        return call,blob,pages,manifest,anchors,starts,rows

    def test_native_word_roles_and_shared_depth(self):
        call,*_=self.fixture()
        reset,ra=call();increment,ia=call(INCREMENT)
        self.assertEqual(reset,{3:(2,8000,2),12:(2,20000,4)})
        self.assertEqual(increment,{3:(2,20000,4)})
        self.assertEqual(ra[1]['target_offset'],ia[0]['target_offset'])
        for source in SPECS:
            for _,define,_ in VOICE_CRITICAL_FIELDS[source]:
                values={d:(8000 if d=='STATE_332C' else 20000) for _,d,_ in VOICE_CRITICAL_FIELDS[source]};values[define]+=2
                with self.assertRaises(ValueError):call(source,edition=dict(values=values,calls={}))
        self.assertEqual(VOICE_INCREMENT_TEMPLATE[:3],bytes.fromhex('66ff05'))

    def test_all_four_editions_required_before_reference_io(self):
        for source in SPECS:
            row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem));cases=[]
            for editions in ([],row['editions'][:-1],row['editions']+[row['editions'][0]]):
                bad=copy.deepcopy(row);bad['editions']=editions;cases.append(bad)
            bad=copy.deepcopy(row);bad['editions'][0]=copy.deepcopy(bad['editions'][1]);cases.append(bad)
            for size in (0,row['size']-1,float(row['size'])):
                bad=copy.deepcopy(row);bad['editions'][0]['size']=size;cases.append(bad)
            for bad in cases:
                with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[bad]),patch.object(Path,'read_bytes',side_effect=AssertionError('reference read')),self.assertRaisesRegex(ValueError,'four unique complete'):
                    qualify('unused',{source:self.fragment(source)})
            with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch.object(Path,'read_bytes',side_effect=AssertionError('reference read')),self.assertRaisesRegex(AssertionError,'reference read'):
                qualify('unused',{source:self.fragment(source)})

    def test_full_unique_unsliced_contexts_and_hashes(self):
        call,blob,_,manifest,_,starts,_=self.fixture()
        for i,source in enumerate(starts):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(manifest);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=copy.deepcopy(manifest);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=bytearray(blob);bad[starts[source]]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),repin=True,context=True)

    def test_physical_relocations_cross_pages_and_overlap(self):
        call,_,pages,*_=self.fixture()
        self.assertIn((-3,2,8000,2),pages[1])
        for page_index,page in enumerate(pages):
            for i,(site,obj,target,width) in enumerate(page):
                for record in ((site,1,target,width),(site,obj,target+1,width),(site,obj,target,4 if width==2 else 2)):
                    bad=copy.deepcopy(pages);bad[page_index][i]=record
                    with self.assertRaises(ValueError):call(p=bad)
                bad=copy.deepcopy(pages);bad[page_index].pop(i)
                with self.assertRaises(ValueError):call(p=bad)
            if page:
                bad=copy.deepcopy(pages);bad[page_index].append(page[0])
                with self.assertRaises(ValueError):call(p=bad)
        bad=copy.deepcopy(pages);site,obj,target,width=bad[0].pop(0);bad[1].append((site-4096,obj,target,width))
        with self.assertRaises(ValueError):call(p=bad)
        for site in (8000,19998,19999,20000):
            absolute=32768+site;bad=copy.deepcopy(pages);bad[absolute//4096].append((absolute%4096,2,100,4))
            with self.assertRaises(ValueError):call(p=bad)

    def test_initialized_word_and_bss_bounds(self):
        call,blob,*_=self.fixture()
        bad=bytearray(blob);bad[32768+8000]=1
        with self.assertRaisesRegex(ValueError,'initialized word'):call(b=bytes(bad),repin=True)
        for state in (-2,8001,16384):
            with self.assertRaises(ValueError):call(init_state=state)
        for depth in (16384,16385,20001,32768):
            with self.assertRaisesRegex(ValueError,'bounded BSS word'):call(init_depth=depth)
        with self.assertRaisesRegex(ValueError,'bounded BSS word'):call(virtual=20001)

    def test_procedure_attribution_and_enter_call_target(self):
        call,blob,_,_,pins,starts,_=self.fixture()
        for source in SPECS:
            for key,value in [('size',28),('entry_offset',20),('data_ranges',[[0,1]]),('kind','data'),('symbol','other_')]:
                with patch.dict(REPLACEMENTS[source],{key:value}),self.assertRaises(ValueError):call(source)
        bad=bytearray(blob);site=starts[ENTER]+14;bad[site]^=1;changed=copy.deepcopy(pins)
        at,size,_=changed[ENTER];changed[ENTER]=(at,size,hashlib.sha256(bad[at:at+size]).hexdigest())
        # Repin synthetic identities to reach the explicit cross-procedure call
        # check; production pins cannot be changed by reference input bytes.
        with self.assertRaisesRegex(ValueError,'wrong increment entry'):call(b=bytes(bad),pins=changed,repin=True,context=True)

    def test_top_level_qualification_accepts_canonical_continuations(self):
        _,blob,pages,manifest,pins,starts,rows=self.fixture()
        keys=[('retail-1.00','LAART000.DAT'),('retail-1.00','LTART000.DAT'),
              ('patched-1994-11-04','LAART000.DAT'),('patched-1994-11-04','LTART000.DAT')]
        ident=hashlib.sha256(blob).hexdigest();manifest=copy.deepcopy(manifest)
        image=manifest['images'][0];manifest['images']=[]
        for version,name in keys:
            im=copy.deepcopy(image);im.update(version=version,program=name);manifest['images'].append(im)
        for source in SPECS:
            row=copy.deepcopy(rows[source]);row['offset']=starts[source]
            values={d:8000 if d=='STATE_332C' else 20000 for _,d,_ in VOICE_CRITICAL_FIELDS[source]}
            row['editions']=[dict(version=v,name=n,values=dict(values),calls={}) for v,n in keys]
            fragment=self.fragment(source)
            with patch('qualify_c.VOICE_CRITICAL_CODE_ANCHORS',{key:pins for key in keys}),patch.dict('qualify_c.TARGETS',{key:ident for key in keys}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=32768,data_pages=4,final_page_size=4096),pages,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32F8':7948,'STATE_F5DBC':20024}),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4) for key in keys}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch.object(Path,'read_bytes',return_value=blob):
                results=qualify('unused',{source:fragment})
            self.assertEqual(len(results),4)
            for result in results:
                self.assertEqual(result['le_physical_fixup_records'],3 if source==RESET else 1)
                self.assertEqual(len(result['le_fixups']),2 if source==RESET else 1)

if __name__=='__main__':unittest.main()
