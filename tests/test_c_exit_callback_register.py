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
from omf_leaf import (EXIT_REGISTER_PUBLIC,EXIT_REGISTER_TEMPLATE,EXIT_REGISTER_BINDINGS,
                     exit_register_record_shape,extract_absolute_leaf)
from qualify_c import exit_callback_targets,absolute_leaf_targets,qualify,EXIT_DISPATCH_TEMPLATE
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT
NAME='src/game/shared_library_2dc8e.asm';ENTRY=REPLACEMENTS[NAME]
sha=lambda b:hashlib.sha256(b).hexdigest()

def module(records):
    result=bytearray()
    for tag,data in records:
        raw=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        result+=raw+bytes([(-sum(raw))&255])
    return bytes(result)

def fragment(declarations=None,symbol=EXIT_REGISTER_PUBLIC,records=None):
    return extract_absolute_leaf(module(exit_register_record_shape() if records is None else records),symbol,ENTRY['abs32'] if declarations is None else declarations)

class ExitRegistrationModuleTests(unittest.TestCase):
    def test_complete_module_and_six_absolute_operands(self):
        f=fragment();self.assertEqual(len(f),50);self.assertEqual(sha(f.data),ENTRY['sha256'])
        self.assertEqual(f.bindings,EXIT_REGISTER_BINDINGS);self.assertEqual(len(exit_register_record_shape()),23)
        raw=f.bind(dict(STATE_1C30=32,CODE_2DC62=100,STATE_F349C=1000,STATE_F34A0=1004))
        self.assertEqual([int.from_bytes(raw[o:o+4],'little') for o in (3,7,13,22,28,35)],[32,100,1000,1000,1000,1004])
        self.assertEqual(raw[-7:],bytes.fromhex('b8ffffffff5ac3'))
    def test_reject_changed_records_and_boundaries(self):
        shape=exit_register_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                bad=list(shape);item=bytearray(data);item[j]^=1;bad[i]=(tag,bytes(item))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):fragment(records=bad)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):fragment(records=bad)
        for bad in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_absolute_leaf(bad,ENTRY['symbol'],ENTRY['abs32'])
    def test_reject_noncanonical_declarations_and_public(self):
        for i in range(6):
            for field,value in [('offset',float(ENTRY['abs32'][i]['offset'])),('offset',ENTRY['abs32'][i]['offset']+1),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=copy.deepcopy(ENTRY['abs32']);bad[i][field]=value
                with self.subTest(binding=i,field=field),self.assertRaises(ValueError):fragment(bad)
        with self.assertRaises(ValueError):fragment(symbol='other_')
    def test_grouped_count_fields_and_caller_roles(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='shared_library_2dc8e');edition=copy.deepcopy(row['editions'][0])
        key=edition['version'],edition['name'];mapping=MAP_LOAD_LAYOUT[key];start=mapping[0]+mapping[3]-0x40c4+row['offset']
        targets={f['symbol']:(f['target'],start+f['delta'] if f['delta'] is not None else edition['values'][f['symbol']],f['width']) for f in row['fields']}
        def call(r=row,e=edition,d=None):
            # Only anchor resolution is stubbed here; real metadata and binder remain active.
            with patch('qualify_c.exit_callback_targets',return_value=targets):
                return absolute_leaf_targets(fragment(),r,e,mapping,start,*key,{} if d is None else d,b'')
        expected,absolute=call();self.assertEqual(len(absolute),6)
        self.assertEqual([(o,t[0],t[2]) for o,t in expected.items()],[(3,2,2),(7,1,4),(13,2,4),(22,2,4),(28,2,4),(35,2,4)])
        for i in range(4):
            for field,value in [('target',3),('width',1),('delta',0),('sites',[4])]:
                bad=copy.deepcopy(row);bad['fields'][i][field]=value
                with self.assertRaises(ValueError):call(r=bad)
        for name,(_,value,_) in targets.items():
            with self.assertRaises(ValueError):call(d={name:value+1})
        for name in edition['values']:
            bad=copy.deepcopy(edition);bad['values'][name]+=4
            with self.assertRaises(ValueError):call(e=bad)

def fixture():
    blob=bytearray(4960);parent=bytearray(864);parent[32:36]=(16).to_bytes(4,'little');blob[4096:]=parent
    definitions=dict(STATE_1C30=32,CODE_2DC62=100,STATE_F349C=1000,STATE_F34A0=1004)
    code=bytearray(EXIT_DISPATCH_TEMPLATE);code[4:8]=code[12:16]=(1000).to_bytes(4,'little');code[32:36]=(1004).to_bytes(4,'little')
    blob[100:144]=code;blob[144:194]=fragment().bind(definitions)
    blob[1007:1011]=(1300).to_bytes(4,'little');blob[1012:1016]=(864).to_bytes(4,'little')
    sources=[('shared_library_2dc62',44,100),('shared_library_2dc8e',50,144),('runtime_initialized_state',864,4096),('runtime_entry',721,512)]
    m=dict(format=1,assemblies=[dict(source='src/game/'+s+'.asm',size=n) for s,n,_ in sources],images=[dict(version='unit',program='test',size=len(blob),sha256=sha(blob),pieces=[dict(assembly=i,start=0,size=n,offset=o) for i,(_,n,o) in enumerate(sources)])])
    fields=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='shared_library_2dc8e')['fields'])
    row=dict(source='shared_library_2dc8e',size=50,offset=144,fields=fields,editions=[dict(version='unit',name='test',values={k:v for k,v in definitions.items() if k!='CODE_2DC62'},calls={})])
    pages=[[(104,2,1000,4),(112,2,1000,4),(132,2,1004,4),(1007,2,1300,4),(1012,2,864,2)]+[(144+x.offset,1 if x.offset==7 else 2,definitions[x.define],2 if x.offset==3 else 4) for x in fragment().bindings],[(32,1,16,4)]]
    layout=SimpleNamespace(code_size=2048,code_pages=1,data_size=1300,data_pages=1,final_page_size=864,entry=512)
    return bytes(blob),m,layout,pages,(100,1000,0,sha(parent)),row

class ExitRegistrationAnchorTests(unittest.TestCase):
    def call(self,blob=None,manifest=None,layout=None,pages=None,full=False,anchor=None):
        b,m,l,p,a,row=fixture();blob=b if blob is None else blob;manifest=copy.deepcopy(m if manifest is None else manifest)
        manifest['images'][0]['sha256']=sha(blob)
        # The established complete startup checker is stubbed only in this synthetic fixture.
        # New constructor bounds, physical records and every new anchor check still execute.
        with patch('qualify_c.TARGETS',{('unit','test'):sha(blob)}),patch('qualify_c.parse',return_value=(l if layout is None else layout,p if pages is None else pages,0)),patch('qualify_c.EXIT_CALLBACK_ANCHORS',{('unit','test'):a if anchor is None else anchor}),patch('qualify_c.runtime_errno_target',return_value=0):
            if not full:return exit_callback_targets(blob,manifest,'unit','test')
            with tempfile.TemporaryDirectory() as directory:
                ref=Path(directory);(ref/'unit').mkdir();(ref/'unit/test').write_bytes(blob)
                with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}),patch('qualify_c.Path.read_text',return_value=json.dumps(manifest)):
                    return qualify(ref,{NAME:fragment()})
    def test_complete_dispatcher_data_parent_and_zeroed_state(self):
        self.assertEqual(self.call(),dict(STATE_1C30=(2,32,2),CODE_2DC62=(1,100,4),STATE_F349C=(2,1000,4),STATE_F34A0=(2,1004,4)))
        self.assertEqual(self.call(full=True)[0]['le_physical_fixup_records'],6)
    def test_reject_sliced_duplicate_shifted_and_changed_anchors(self):
        b,m,_,_,_,_=fixture()
        for i in range(3):
            for field,value in [('start',1),('size',m['images'][0]['pieces'][i]['size']-1),('offset',m['images'][0]['pieces'][i]['offset']+1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][field]=value
                with self.assertRaises(ValueError):self.call(manifest=bad)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][i]))
            with self.assertRaises(ValueError):self.call(manifest=bad)
        for at in (100,143,4096,4128,4959):
            bad=bytearray(b);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.call(blob=bytes(bad))
    def test_reject_missing_duplicate_and_displaced_physical_records(self):
        _,_,_,p,_,_=fixture()
        for i in range(len(p[0])):
            for duplicate in (False,True):
                bad=copy.deepcopy(p)
                if duplicate:bad[0].append(bad[0][i])
                else:bad[0].pop(i)
                with self.subTest(record=i,duplicate=duplicate),self.assertRaises(ValueError):self.call(pages=bad,full=True)
            bad=copy.deepcopy(p);source,obj,target,width=bad[0].pop(i);bad[1].append((source-4096,obj,target,width))
            with self.subTest(displaced=i),self.assertRaises(ValueError):self.call(pages=bad,full=True)
        with self.assertRaises(ValueError):self.call(pages=[p[0],[]])
    def test_reject_bss_bounds_aliases_and_intersecting_writes(self):
        b,_,l,p,a,_=fixture()
        for field,value in [('code_size',193),('data_size',1131),('data_pages',0),('final_page_size',865)]:
            bad=copy.copy(l);setattr(bad,field,value)
            with self.assertRaises(ValueError):self.call(layout=bad)
        for count in (999,1004,1200):
            with self.assertRaises(ValueError):self.call(anchor=(a[0],count,a[2],a[3]))
        for write in ((997,2,0,4),(1000,2,0,4),(1131,2,0,4)):
            bad=copy.deepcopy(p);bad[1].append(write)
            with self.assertRaises(ValueError):self.call(pages=bad)
        bad=copy.deepcopy(p);bad[0].append((300,2,1008,4))
        with self.assertRaises(ValueError):self.call(pages=bad)
    def test_reject_constructor_interval_and_slot_target_mutations(self):
        b,_,_,p,_,_=fixture()
        for offset,value in ((1007,1131),(1012,1004)):
            bad=bytearray(b);bad[offset:offset+4]=value.to_bytes(4,'little')
            changed=copy.deepcopy(p);i=3 if offset==1007 else 4;source,obj,_,width=changed[0][i];changed[0][i]=(source,obj,value,width)
            with self.assertRaises(ValueError):self.call(blob=bytes(bad),pages=changed)
        for field,value in ((0,33),(1,2),(2,17),(3,2)):
            bad=copy.deepcopy(p);item=list(bad[1][0]);item[field]=value;bad[1][0]=tuple(item)
            with self.assertRaises(ValueError):self.call(pages=bad)

if __name__=='__main__':unittest.main()
