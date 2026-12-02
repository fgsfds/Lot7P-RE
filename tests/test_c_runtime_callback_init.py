import copy
import hashlib
import json
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (RUNTIME_CALLBACK_INIT_PUBLIC,RUNTIME_CALLBACK_INIT_TEMPLATE,
    RUNTIME_CALLBACK_INIT_BINDINGS,runtime_callback_init_record_shape,extract_absolute_leaf)
from qualify_c import runtime_callback_init_targets,absolute_leaf_targets,qualify
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT

NAME='src/game/initialize_runtime_callbacks.asm';ENTRY=REPLACEMENTS[NAME]
sha=lambda b:hashlib.sha256(b).hexdigest()

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

class CallbackModuleTests(unittest.TestCase):
    def fragment(self,declarations=None,symbol=RUNTIME_CALLBACK_INIT_PUBLIC,records=None):
        return extract_absolute_leaf(module(runtime_callback_init_record_shape() if records is None else records),symbol,ENTRY['abs32'] if declarations is None else declarations)
    def test_complete_two_stores_and_four_binding_roles(self):
        f=self.fragment();self.assertEqual(len(f),21)
        self.assertEqual(sha(f.data),ENTRY['sha256']);self.assertEqual(len(runtime_callback_init_record_shape()),23)
        self.assertEqual(f.bindings,RUNTIME_CALLBACK_INIT_BINDINGS)
        bound=f.bind(dict(FLOAT_OUTPUT_CALLBACK=100,FLOAT_OUTPUT_HANDLER=1000,FLOAT_INPUT_CALLBACK=104,FLOAT_INPUT_HANDLER=2000))
        self.assertEqual(bound,bytes.fromhex('c70564000000e8030000c70568000000d0070000c3'))
    def test_reject_changed_module_bytes_records_and_checksums(self):
        records=runtime_callback_init_record_shape()
        for i,(tag,data) in enumerate(records):
            for j in range(len(data)):
                altered=bytearray(data);altered[j]^=1;bad=list(records);bad[i]=(tag,bytes(altered))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):self.fragment(records=bad)
            for bad in (records[:i]+records[i+1:],records[:i]+[records[i]]+records[i:]):
                with self.assertRaises(ValueError):self.fragment(records=bad)
        raw=module(records)
        for bad in (raw+b'\0',raw[:-1],raw[:-1]+bytes([raw[-1]^1])):
            with self.assertRaises(ValueError):extract_absolute_leaf(bad,RUNTIME_CALLBACK_INIT_PUBLIC,ENTRY['abs32'])
    def test_reject_changed_declarations_and_public(self):
        for i in range(4):
            for key,value in [('offset',ENTRY['abs32'][i]['offset']+1),('offset',float(ENTRY['abs32'][i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=copy.deepcopy(ENTRY['abs32']);bad[i][key]=value
                with self.subTest(binding=i,field=key),self.assertRaises(ValueError):self.fragment(bad)
        with self.assertRaises(ValueError):self.fragment(symbol='other_')
    def test_exact_caller_le_roles(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='initialize_runtime_callbacks')
        edition=copy.deepcopy(row['editions'][0]);key=edition['version'],edition['name'];mapping=MAP_LOAD_LAYOUT[key]
        start=mapping[0]+mapping[3]-0x40c4+row['offset']
        targets={f['symbol']:(f['target'],start+f['delta'] if f['delta'] is not None else edition['values'][f['symbol']],f['width']) for f in row['fields']}
        def call(r=row,e=edition,d=None):
            with patch('qualify_c.runtime_callback_init_targets',return_value=targets):
                return absolute_leaf_targets(self.fragment(),r,e,mapping,start,*key,{} if d is None else d,b'')
        expected,absolute=call();self.assertEqual(len(absolute),4)
        self.assertEqual([(o,x[0],x[2]) for o,x in expected.items()],[(2,2,2),(6,1,4),(12,2,2),(16,1,4)])
        for i in range(4):
            for field,value in [('target',3),('width',1),('delta',1),('sites',[3])]:
                bad=copy.deepcopy(row);bad['fields'][i][field]=value
                with self.assertRaises(ValueError):call(r=bad)
        for name,(_,value,_) in targets.items():
            with self.assertRaises(ValueError):call(d={name:value+1})
        for name in edition['values']:
            bad=copy.deepcopy(edition);bad['values'][name]+=4
            with self.assertRaises(ValueError):call(e=bad)

def fixture():
    blob=bytearray(4160);blob[100:315]=b'\x90'*215;blob[400:414]=b'\xc3'*14
    blob[4120:4128]=(48).to_bytes(4,'little')*2
    sources=[('src/game/runtime_voice_music_fpu_data.asm',64,4096),('src/game/format_floating_argument.asm',215,100),('src/game/scan_floating_argument.asm',14,400)]
    manifest=dict(format=1,assemblies=[dict(source=s,size=n) for s,n,_ in sources],images=[dict(version='unit',program='test',size=len(blob),sha256=sha(blob),pieces=[dict(assembly=i,start=0,size=n,offset=o) for i,(_,n,o) in enumerate(sources)])])
    layout=SimpleNamespace(code_size=512,code_pages=1,data_size=128,data_pages=1,final_page_size=64)
    pages=[[],[(24,1,48,4),(28,1,48,4)]]
    anchors={'format_floating_argument':[100,215,sha(blob[100:315])],'scan_floating_argument':[400,14,sha(blob[400:414])]}
    return bytes(blob),manifest,layout,pages,(0,64,sha(blob[4096:])),anchors

class CallbackAnchorTests(unittest.TestCase):
    def call(self,blob=None,manifest=None,layout=None,pages=None,scanner=None):
        b,m,l,p,data,code=fixture();blob=b if blob is None else blob;manifest=copy.deepcopy(m if manifest is None else manifest)
        manifest['images'][0]['sha256']=sha(blob)
        with patch('qualify_c.TARGETS',{('unit','test'):sha(blob)}),patch('qualify_c.parse',return_value=(l if layout is None else layout,p if pages is None else pages,0)),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{('unit','test'):data}),patch('qualify_c.RUNTIME_CALLBACK_CODE_ANCHORS',{('unit','test'):code}),patch.dict('qualify_c.REPLACEMENTS',{'src/game/scan_floating_argument.asm':REPLACEMENTS['src/game/scan_floating_argument.asm'] if scanner is None else scanner}):
            return runtime_callback_init_targets(blob,manifest,'unit','test')
    def test_two_complete_handlers_and_adjacent_pointer_slots(self):
        self.assertEqual(self.call(),dict(FLOAT_OUTPUT_CALLBACK=(2,24,2),FLOAT_INPUT_CALLBACK=(2,28,2),FLOAT_OUTPUT_HANDLER=(1,100,4),FLOAT_INPUT_HANDLER=(1,400,4)))
    def test_reject_sliced_duplicate_shifted_and_changed_anchors(self):
        b,m,_,_,_,_=fixture()
        for i in range(3):
            for field,value in [('start',1),('size',m['images'][0]['pieces'][i]['size']-1),('offset',m['images'][0]['pieces'][i]['offset']+1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][field]=value
                with self.subTest(anchor=i,field=field),self.assertRaises(ValueError):self.call(manifest=bad)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][i]))
            with self.assertRaises(ValueError):self.call(manifest=bad)
            bad=copy.deepcopy(m);bad['assemblies'][i]['size']-=1
            with self.assertRaises(ValueError):self.call(manifest=bad)
        for at in (100,314,400,413,4096,4120,4127,4159):
            bad=bytearray(b);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.call(blob=bytes(bad))
    def test_reject_wrong_loader_records_and_intersecting_writes(self):
        _,_,_,p,_,_=fixture()
        for i in range(2):
            for bad in ([],[p[1][i]],p[1]+[p[1][i]]):
                with self.assertRaises(ValueError):self.call(pages=[[],bad])
            for field,value in ((0,25),(1,2),(2,49),(3,2)):
                bad=copy.deepcopy(p);item=list(bad[1][i]);item[field]=value;bad[1][i]=tuple(item)
                with self.assertRaises(ValueError):self.call(pages=bad)
        for at in (97,100,314,397,400,413):
            bad=copy.deepcopy(p);bad[0].append((at,2,0,4))
            with self.assertRaises(ValueError):self.call(pages=bad)
        bad=copy.deepcopy(p);bad[1].append((21,1,48,4))
        with self.assertRaises(ValueError):self.call(pages=bad)
    def test_reject_object_bounds_and_scanner_contract_changes(self):
        _,_,l,_,_,_=fixture()
        for field,value in [('code_size',413),('data_size',63),('data_pages',0),('final_page_size',65)]:
            bad=copy.copy(l);setattr(bad,field,value)
            with self.assertRaises(ValueError):self.call(layout=bad)
        for field,value in [('symbol','other_'),('size',13),('kind','data'),('le_object',2)]:
            bad=dict(REPLACEMENTS['src/game/scan_floating_argument.asm']);bad[field]=value
            with self.assertRaises(ValueError):self.call(scanner=bad)

    def test_caller_requires_canonical_page_projection(self):
        b,m,l,p,data,code=fixture();b=bytearray(b)
        entry=REPLACEMENTS[NAME]
        f=extract_absolute_leaf(module(runtime_callback_init_record_shape()),entry['symbol'],entry['abs32'])
        definitions=dict(FLOAT_OUTPUT_CALLBACK=24,FLOAT_OUTPUT_HANDLER=100,FLOAT_INPUT_CALLBACK=28,FLOAT_INPUT_HANDLER=400)
        b[16:37]=f.bind(definitions);b=bytes(b);m['images'][0]['sha256']=sha(b)
        fields=[dict(symbol=x.define,target=2 if x.offset in (2,12) else 1,width=2 if x.offset in (2,12) else 4,delta=None if x.offset in (2,12) else definitions[x.define]-16,sites=[x.offset]) for x in f.bindings]
        row=dict(source='initialize_runtime_callbacks',size=21,offset=16,fields=fields,editions=[dict(version='unit',name='test',values={k:definitions[k] for k in ('FLOAT_OUTPUT_CALLBACK','FLOAT_INPUT_CALLBACK')},calls={})])
        p[0]=[(16+x.offset,2 if x.offset in (2,12) else 1,definitions[x.define],2 if x.offset in (2,12) else 4) for x in f.bindings]
        with tempfile.TemporaryDirectory() as directory:
            ref=Path(directory);(ref/'unit').mkdir();(ref/'unit/test').write_bytes(b)
            def run(pages):
                with patch('qualify_c.TARGETS',{('unit','test'):sha(b)}),patch('qualify_c.parse',return_value=(l,pages,0)),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{('unit','test'):data}),patch('qualify_c.RUNTIME_CALLBACK_CODE_ANCHORS',{('unit','test'):code}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}),patch('qualify_c.Path.read_text',return_value=json.dumps(m)):
                    return qualify(ref,{NAME:f})
            self.assertEqual(run(p)[0]['le_physical_fixup_records'],4)
            for i in range(4):
                bad=copy.deepcopy(p);source,obj,target,width=bad[0].pop(i)
                bad[1].append((source-4096,obj,target,width))
                with self.subTest(operand=i),self.assertRaises(ValueError):run(bad)

if __name__=='__main__':unittest.main()
