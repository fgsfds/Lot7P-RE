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
from omf_leaf import (STACK_DISTANCE_BINDINGS,VOICE_FLAG_BINDINGS,STACK_DISTANCE_TEMPLATE,VOICE_FLAG_TEMPLATE,
    extract_absolute_leaf,abs32_bindings,stack_distance_record_shape,voice_flag_record_shape)
from qualify_c import runtime_small_context,runtime_small_targets,RUNTIME_SMALL_FIELDS,qualify
from verify import ENGINE_HELPER_LAYOUTS

STACK='src/game/available_stack_bytes.asm';FLAG='src/game/voice_operation_30140.asm'
CHECK='src/game/check_stack_limit.asm';INIT='src/game/initialize_voice_runtime.asm';DATA='src/game/sound_driver_data.asm'
SPECS={STACK:('lot7p_available_stack_bytes_',STACK_DISTANCE_BINDINGS,STACK_DISTANCE_TEMPLATE,stack_distance_record_shape),
       FLAG:('lot7p_set_voice_runtime_flag_1_',VOICE_FLAG_BINDINGS,VOICE_FLAG_TEMPLATE,voice_flag_record_shape)}

def module(shape):
    out=bytearray()
    for tag,body in shape:
        r=bytes([tag])+(len(body)+1).to_bytes(2,'little')+body;out.extend(r+bytes([-sum(r)&255]))
    return bytes(out)

class RuntimeSmallTests(unittest.TestCase):
    def fragment(self,source=STACK):
        public,bindings,_,shape=SPECS[source]
        return extract_absolute_leaf(module(shape()),public,[asdict(b) for b in bindings])

    def test_complete_objects_and_every_record_byte(self):
        for source,(public,bindings,data,shape_fn) in SPECS.items():
            self.assertEqual(self.fragment(source).data,data)
            self.assertEqual(hashlib.sha256(data).hexdigest(),REPLACEMENTS[source]['sha256'])
            shape=shape_fn()
            for i,(tag,body) in enumerate(shape):
                for j in range(len(body)):
                    if i==4 and 2<=j<6:continue
                    raw=bytearray(body);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                    with self.subTest(source=source,record=i,byte=j),self.assertRaises(ValueError):extract_absolute_leaf(module(bad),public,[asdict(b) for b in bindings])
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_absolute_leaf(module(bad),public,[asdict(b) for b in bindings])

    def test_bindings_publics_and_native_register_lanes(self):
        for source,(public,bindings,_,shape) in SPECS.items():
            decl=[asdict(b) for b in bindings]
            for key,value in [('offset',decl[0]['offset']+1),('offset',float(decl[0]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','other.asm')]:
                bad=copy.deepcopy(decl);bad[0][key]=value
                with self.assertRaises(ValueError):abs32_bindings(bad)
            with self.assertRaises(ValueError):extract_absolute_leaf(module(shape()),'other_',decl)
        self.assertEqual(STACK_DISTANCE_TEMPLATE[:4],bytes.fromhex('89e02b05'))
        self.assertEqual(VOICE_FLAG_TEMPLATE[:6],bytes.fromhex('5589e52418a2'))
        self.assertEqual((len(STACK_DISTANCE_TEMPLATE),len(VOICE_FLAG_TEMPLATE)),(9,16))

    def fixture(self,records=20000):
        # Fake bytes/LE pages test new target derivation and placement only.
        # Real four-edition gates prove the pinned code/data and exact ABI.
        starts={STACK:4090,CHECK:5000,FLAG:6000,INIT:7000};sizes={STACK:9,CHECK:29,FLAG:16,INIT:216};data_begin=4096;data_size=2044
        stack=data_begin+2004;flag=records+7075
        targets={'STACK_BOTTOM':stack,'STACK_SELECTOR':stack+4,'VOICE_RUNTIME_ACTIVE':1000,
                 'VOICE_RUNTIME_FLAG_1':flag,'VOICE_RUNTIME_FLAG_0':flag-1,'VOICE_RECORDS':records,
                 'VOICE_COUNT':28000,'VOICE_TIMER_CALLBACK':10764,'ACTIVE_VOICE_COUNT':28004,'VOICE_INTERRUPT_CALLBACK':11004}
        blob=bytearray(49152);pages=[[] for _ in range(16)];assemblies=[];pieces=[];pins={}
        for source,at in starts.items():
            code=bytearray(sizes[source])
            if source in SPECS:code[:]=self.fragment(source).bind(targets)
            for f in RUNTIME_SMALL_FIELDS[source]:
                for site in f['sites']:
                    target=targets[f['symbol']];code[site:site+4]=target.to_bytes(4,'little');absolute=at+site
                    pages[absolute//4096].append((absolute%4096,f['target'],target,f['width']))
                    if absolute%4096>4092:pages[absolute//4096+1].append((absolute%4096-4096,f['target'],target,f['width']))
            blob[at:at+len(code)]=code;pins[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),offset=at,start=0,size=len(code)));assemblies.append(dict(source=source,size=len(code)))
        data_pin=(data_begin,data_size,hashlib.sha256(blob[32768+data_begin:32768+data_begin+data_size]).hexdigest())
        pieces.append(dict(assembly=len(assemblies),offset=32768+data_begin,start=0,size=data_size));assemblies.append(dict(source=DATA,size=data_size))
        blob=bytes(blob);ident=hashlib.sha256(blob).hexdigest();manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',sha256=ident,size=len(blob),pieces=pieces)])
        rows={s:copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(s).stem)) for s in SPECS}
        def call(source=STACK,row=None,edition=None,defines=None,fragment=None,b=blob,p=pages,m=manifest,code_pins=pins,dp=data_pin,stored=16384,virtual=32768,repin=False,context=False):
            row=rows[source] if row is None else row;define='STACK_BOTTOM' if source==STACK else 'VOICE_RUNTIME_FLAG_1'
            edition=dict(values={define:targets[define]},calls={}) if edition is None else edition
            defines=dict(CODE_BASE=starts[source],**edition['values']) if defines is None else defines
            identity=hashlib.sha256(b).hexdigest() if repin else ident
            if repin:m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            layout=SimpleNamespace(code_size=32768,code_pages=8,data_size=virtual,data_pages=(stored+4095)//4096,final_page_size=((stored-1)%4096)+1)
            with patch('qualify_c.RUNTIME_SMALL_CODE_ANCHORS',{('unit','test'):code_pins}),patch('qualify_c.RUNTIME_SMALL_DATA_ANCHORS',{('unit','test'):dp}),patch.dict('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(layout,p,0)),patch('qualify_c.json.loads',return_value=m):
                if context:return runtime_small_context(b,m,'unit','test')
                return runtime_small_targets(self.fragment(source) if fragment is None else fragment,row,edition,starts[source],'unit','test',dict(defines),b)
        return call,blob,pages,manifest,pins,data_pin,starts,rows

    def test_initialized_stack_and_bss_flag_roles(self):
        call,*_=self.fixture()
        expected,absolute=call();self.assertEqual(expected,{4:(2,6100,2)})
        expected,absolute=call(FLAG);self.assertEqual(expected,{6:(2,27075,4)})
        for source,define in ((STACK,'STACK_BOTTOM'),(FLAG,'VOICE_RUNTIME_FLAG_1')):
            with self.assertRaises(ValueError):call(source,edition=dict(values={define:1},calls={}))

    def test_all_four_editions_before_reference_io(self):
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

    def test_complete_unique_code_and_data_anchors(self):
        call,blob,_,m,pins,dp,starts,_=self.fixture()
        for i in range(5):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad,context=True)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):call(m=bad,context=True)
        for at in list(starts.values())+[32768+dp[0]]:
            bad=bytearray(blob);bad[at]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),repin=True,context=True)

    def test_canonical_physical_pages_and_overlap(self):
        call,_,pages,*_=self.fixture();self.assertIn((-2,2,6100,2),pages[1])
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
        for site in (4096,6101,27074,27075):
            at=32768+site;bad=copy.deepcopy(pages);bad[at//4096].append((at%4096,2,100,4))
            with self.assertRaises(ValueError):call(p=bad)

    def test_word_initial_value_bss_layout_and_attribution(self):
        call,blob,_,_,_,dp,*_=self.fixture();bad=bytearray(blob);bad[32768+6100]=1
        new_dp=(dp[0],dp[1],hashlib.sha256(bad[32768+dp[0]:32768+dp[0]+dp[1]]).hexdigest())
        with self.assertRaisesRegex(ValueError,'aligned initialized word'):call(b=bytes(bad),dp=new_dp,repin=True)
        for records in (10000,20001):
            c,*_=self.fixture(records=records)
            with self.assertRaisesRegex(ValueError,'bounded BSS'):c()
        with self.assertRaises(ValueError):call(virtual=27075)
        with self.assertRaises(ValueError):call(stored=6103)
        for source in SPECS:
            for key,value in [('size',25),('entry_offset',12),('data_ranges',[[0,1]]),('kind','data'),('symbol','other_')]:
                with patch.dict(REPLACEMENTS[source],{key:value}),self.assertRaises(ValueError):call(source)

    def test_top_level_canonical_continuations(self):
        _,blob,pages,manifest,pins,dp,starts,rows=self.fixture();keys=[('retail-1.00','LAART000.DAT'),('retail-1.00','LTART000.DAT'),('patched-1994-11-04','LAART000.DAT'),('patched-1994-11-04','LTART000.DAT')]
        ident=hashlib.sha256(blob).hexdigest();manifest=copy.deepcopy(manifest);image=manifest['images'][0];manifest['images']=[]
        for v,n in keys:
            im=copy.deepcopy(image);im.update(version=v,program=n);manifest['images'].append(im)
        for source in SPECS:
            row=copy.deepcopy(rows[source]);row['offset']=starts[source];define='STACK_BOTTOM' if source==STACK else 'VOICE_RUNTIME_FLAG_1';target=6100 if source==STACK else 27075
            row['editions']=[dict(version=v,name=n,values={define:target},calls={}) for v,n in keys];fragment=self.fragment(source)
            with patch('qualify_c.RUNTIME_SMALL_CODE_ANCHORS',{key:pins for key in keys}),patch('qualify_c.RUNTIME_SMALL_DATA_ANCHORS',{key:dp for key in keys}),patch.dict('qualify_c.TARGETS',{key:ident for key in keys}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=32768,data_pages=4,final_page_size=4096),pages,0)),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4) for key in keys}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch.object(Path,'read_bytes',return_value=blob):
                results=qualify('unused',{source:fragment})
            self.assertEqual(len(results),4)
            for result in results:self.assertEqual(result['le_physical_fixup_records'],2 if source==STACK else 1)

if __name__=='__main__':unittest.main()
