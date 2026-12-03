import copy
from dataclasses import asdict
import hashlib
from pathlib import Path
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_SECOND_BINDINGS,VOICE_CONFIG_FIRST_TEMPLATE,VOICE_CONFIG_SECOND_TEMPLATE,
    extract_mixed_leaf,mixed32_bindings,voice_config_first_record_shape,voice_config_second_record_shape)
from qualify_c import voice_config_context,voice_config_targets,VOICE_CONFIG_FIELDS,qualify
from verify import ENGINE_HELPER_LAYOUTS

FIRST='src/game/voice_support_35c70.asm';SECOND='src/game/voice_support_35c94.asm'
HELPER='src/game/runtime_platform_36b20.asm';CALLER='src/game/voice_support_35cbc.asm'
SPECS={FIRST:('lot7p_voice_configure_first_',VOICE_CONFIG_FIRST_BINDINGS,VOICE_CONFIG_FIRST_TEMPLATE,voice_config_first_record_shape),
       SECOND:('lot7p_voice_configure_second_',VOICE_CONFIG_SECOND_BINDINGS,VOICE_CONFIG_SECOND_TEMPLATE,voice_config_second_record_shape)}

def decl(bindings):return [{k:v for k,v in asdict(b).items() if k!='symbol_addend'} for b in bindings]
def module(shape):
    out=bytearray()
    for tag,body in shape:
        r=bytes([tag])+(len(body)+1).to_bytes(2,'little')+body;out.extend(r+bytes([-sum(r)&255]))
    return bytes(out)

class VoiceConfigureTests(unittest.TestCase):
    def fragment(self,source=FIRST):
        public,bindings,_,shape=SPECS[source]
        return extract_mixed_leaf(module(shape()),public,decl(bindings))

    def test_complete_objects_and_every_record_byte(self):
        for source,(public,bindings,data,shape_fn) in SPECS.items():
            self.assertEqual(self.fragment(source).data,data)
            self.assertEqual(hashlib.sha256(data).hexdigest(),REPLACEMENTS[source]['sha256'])
            shape=shape_fn()
            for i,(tag,body) in enumerate(shape):
                for j in range(len(body)):
                    if i==4 and 2<=j<6:continue
                    raw=bytearray(body);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                    with self.subTest(source=source,record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),public,decl(bindings))
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),public,decl(bindings))

    def test_declarations_publics_and_byte_return(self):
        for source,(public,bindings,data,shape) in SPECS.items():
            declarations=decl(bindings)
            for i,b in enumerate(declarations):
                for key,value in [('offset',b['offset']+1),('offset',float(b['offset'])),('symbol','other_'),('define','OTHER'),('target_source','other.asm'),('kind','rel32' if b['kind']=='abs32' else 'abs32')]:
                    bad=copy.deepcopy(declarations);bad[i][key]=value
                    with self.assertRaises(ValueError):mixed32_bindings(bad)
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape()),'other_',declarations)
            self.assertEqual(data[:6],bytes.fromhex('5589e55280b8'))
            self.assertIn(bytes.fromhex('b003'),data);self.assertIn(bytes.fromhex('30c0'),data)

    def fixture(self):
        # Primitive initialized-DATA/startup validation is stubbed here. Real
        # four-edition qualification separately exercises its full pins.
        starts={FIRST:4088,SECOND:5000,HELPER:6000,CALLER:7000};sizes={FIRST:36,SECOND:40,HELPER:140,CALLER:92}
        parent,size,index=8000,1336,8074;blob=bytearray(49152);pages=[[] for _ in range(16)];assemblies=[];pieces=[];pins={}
        for source,at in starts.items():
            code=bytearray(sizes[source])
            if source in SPECS:code[:]=self.fragment(source).bind({'STATE_32EE':index,'FUNCTION_36B20':starts[HELPER]-at})
            if source==CALLER:
                code[10:12]=code[35:37]=bytes.fromhex('31c0');code[12]=code[37]=0xa0
                for site,destination in ((18,FIRST),(43,SECOND)):code[site:site+4]=(starts[destination]-at-site-4).to_bytes(4,'little',signed=True)
            for f in VOICE_CONFIG_FIELDS[source]:
                for site in f['sites']:
                    target=index if f['symbol']=='STATE_32EE' else 100
                    code[site:site+4]=target.to_bytes(4,'little');absolute=at+site
                    pages[absolute//4096].append((absolute%4096,f['target'],target,f['width']))
                    if absolute%4096>4092:pages[absolute//4096+1].append((absolute%4096-4096,f['target'],target,f['width']))
            blob[at:at+len(code)]=code;pins[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),offset=at,start=0,size=len(code)));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);ident=hashlib.sha256(blob).hexdigest();manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=ident,size=len(blob),pieces=pieces)])
        rows={s:copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(s).stem)) for s in SPECS}
        def call(source=FIRST,row=None,edition=None,defines=None,fragment=None,b=blob,p=pages,m=manifest,code_pins=pins,base=parent,parent_size=size,index_base=index,stored=16384,virtual=32768,repin=False,context=False,startup=None):
            row=rows[source] if row is None else row;relative=starts[HELPER]-starts[source]
            edition=dict(values={'STATE_32EE':index},calls={'FUNCTION_36B20':relative}) if edition is None else edition
            defines=dict(CODE_BASE=starts[source],**edition['calls'],**edition['values']) if defines is None else defines
            identity=hashlib.sha256(b).hexdigest() if repin else ident
            if repin:m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            layout=SimpleNamespace(code_size=32768,code_pages=8,data_size=virtual,data_pages=(stored+4095)//4096,final_page_size=((stored-1)%4096)+1)
            state={'FUNCTION_35C70':starts[FIRST],'FUNCTION_35C94':starts[SECOND]} if startup is None else startup
            with patch('qualify_c.VOICE_CONFIG_CODE_ANCHORS',{('unit','test'):code_pins}),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{('unit','test'):(base,parent_size,'unused')}),patch.dict('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(layout,p,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32F8':index_base+10}),patch('qualify_c.voice_startup_targets',return_value=state),patch('qualify_c.json.loads',return_value=m):
                if context:return voice_config_context(b,m,'unit','test')
                return voice_config_targets(self.fragment(source) if fragment is None else fragment,row,edition,starts[source],'unit','test',dict(defines),b)
        return call,blob,pages,manifest,pins,starts,rows

    def test_index_and_call_roles(self):
        call,*_=self.fixture()
        for source,site in ((FIRST,22),(SECOND,25)):
            expected,absolute,relative=call(source);self.assertEqual(expected,{6:(2,8074,2)})
            self.assertEqual((len(absolute),relative[0]['offset'],relative[0]['interior_offset']),(1,site,0))
            with self.assertRaises(ValueError):call(source,edition=dict(values={'STATE_32EE':8075},calls={'FUNCTION_36B20':6000-(4088 if source==FIRST else 5000)}))

    def test_four_editions_required_before_reference_io(self):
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

    def test_full_unique_contexts_and_identity(self):
        call,blob,_,m,pins,starts,_=self.fixture()
        for i,source in enumerate(starts):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=bytearray(blob);bad[starts[source]]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),repin=True,context=True)

    def test_byte_window_domain_callers_and_attribution(self):
        call,blob,_,_,pins,starts,_=self.fixture()
        for args in (dict(index_base=8075),dict(parent_size=300),dict(stored=8300),dict(base=-1),dict(startup={'FUNCTION_35C70':4089,'FUNCTION_35C94':5000})):
            with self.assertRaises(ValueError):call(**args)
        for source in SPECS:
            for key,value in [('size',45),('entry_offset',3),('data_ranges',[[0,1]]),('kind','data'),('symbol','other_')]:
                with patch.dict(REPLACEMENTS[source],{key:value}),self.assertRaises(ValueError):call(source)
        for source,site,message in ((FIRST,22,'wrong helper'),(CALLER,10,'zero-extends')):
            bad=bytearray(blob);bad[starts[source]+site]^=1;changed=copy.deepcopy(pins)
            at,size,_=changed[source];changed[source]=(at,size,hashlib.sha256(bad[at:at+size]).hexdigest())
            with self.assertRaisesRegex(ValueError,message):call(b=bytes(bad),code_pins=changed,repin=True,context=True)

    def test_physical_pages_and_window_overlaps(self):
        call,_,pages,*_=self.fixture();self.assertIn((-2,2,8074,2),pages[1])
        for page_index,page in enumerate(pages):
            for i,(site,obj,target,width) in enumerate(page):
                for record in ((site,3-obj,target,width),(site,obj,target+1,width),(site,obj,target,4 if width==2 else 2)):
                    bad=copy.deepcopy(pages);bad[page_index][i]=record
                    with self.assertRaises(ValueError):call(p=bad)
                bad=copy.deepcopy(pages);bad[page_index].pop(i)
                with self.assertRaises(ValueError):call(p=bad)
            if page:
                bad=copy.deepcopy(pages);bad[page_index].append(page[0])
                with self.assertRaises(ValueError):call(p=bad)
        for site in (8073,8074,8329):
            at=32768+site;bad=copy.deepcopy(pages);bad[at//4096].append((at%4096,2,100,2))
            with self.assertRaises(ValueError):call(p=bad)

    def test_top_level_canonical_continuations(self):
        _,blob,pages,manifest,pins,starts,rows=self.fixture();keys=[('retail-1.00','LAART000.DAT'),('retail-1.00','LTART000.DAT'),('patched-1994-11-04','LAART000.DAT'),('patched-1994-11-04','LTART000.DAT')]
        ident=hashlib.sha256(blob).hexdigest();manifest=copy.deepcopy(manifest);image=manifest['images'][0];manifest['images']=[]
        for v,n in keys:
            im=copy.deepcopy(image);im.update(version=v,program=n);manifest['images'].append(im)
        for source in SPECS:
            row=copy.deepcopy(rows[source]);row['offset']=starts[source]
            row['editions']=[dict(version=v,name=n,values={'STATE_32EE':8074},calls={'FUNCTION_36B20':6000-starts[source]}) for v,n in keys];fragment=self.fragment(source)
            with patch('qualify_c.VOICE_CONFIG_CODE_ANCHORS',{key:pins for key in keys}),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{key:(8000,1336,'unused') for key in keys}),patch.dict('qualify_c.TARGETS',{key:ident for key in keys}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=32768,data_pages=4,final_page_size=4096),pages,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32F8':8084}),patch('qualify_c.voice_startup_targets',return_value={'FUNCTION_35C70':4088,'FUNCTION_35C94':5000}),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4) for key in keys}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch.object(Path,'read_bytes',return_value=blob):
                results=qualify('unused',{source:fragment})
            self.assertEqual(len(results),4)
            for result in results:self.assertEqual(result['le_physical_fixup_records'],2 if source==FIRST else 1)

if __name__=='__main__':unittest.main()
