"""Pin the complete lookup, interior strlen entry and independent DATA slot."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import ENVIRONMENT_PUBLIC,ENVIRONMENT_TEMPLATE,environment_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import environment_lookup_targets,mixed_leaf_targets
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/find_environment_value.asm'];DECL=ENTRY['mixed32']
STRINGS=bytes.fromhex('535289c38a1084d2741080ea6180fa19770580c241881040ebea89d85a5bc35185db750431c0eb1a8a083a0a740a0fb6000fb61229d0eb0a80380074e74b4240ebde59c351508a0a880880f90074138a4a0183c202884801050200000080f90075e45859c35389d331d28a1039da740a89c240803a0075f031c05bc3515789c7068cd88ec029c94931c0f2aef7d1490789c85f59c351565789c789d6068cd88ec05729c94931c0f2ae4f66ad84c0741366ab84e4740e66ad84c0740766ab84e475e8a8aa5f0789f85f5e59c3')
PREFIX=bytes.fromhex('5185db750431c0eb378a088a2a80f941720880f95a770380c12080fd41720880fd5a770380c52038e9740c31c031d288c888ea29d0eb0984ed74ca4b4240ebc159c3')

class EnvironmentObjectTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(environment_record_shape()),ENVIRONMENT_PUBLIC,DECL)
    def test_complete_module_and_bound_operands(self):
        f=self.fragment();self.assertEqual(len(f),81);self.assertEqual(f.data,ENVIRONMENT_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        self.assertEqual(len(environment_record_shape()),23)
        raw=f.bind({'ENVIRONMENT_VECTOR':96,'STRING_LENGTH':-748,'COMPARE_STRING_PREFIX':-488})
        self.assertEqual(int.from_bytes(raw[11:15],'little'),96)
        self.assertEqual(int.from_bytes(raw[24:28],'little',signed=True),-776)
        self.assertEqual(int.from_bytes(raw[40:44],'little',signed=True),-532)
    def test_every_fixed_record_byte_missing_duplicate_and_trailing(self):
        shape=environment_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),ENVIRONMENT_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),ENVIRONMENT_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,ENVIRONMENT_PUBLIC,DECL)
    def test_only_canonical_declarations_and_public(self):
        for i in range(3):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32' if i==0 else 'abs32')]:
                bad=copy.deepcopy(DECL);bad[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(bad)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(environment_record_shape()),'other_',DECL)
    def test_complete_caller_roles_and_interior_entry(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='find_environment_value')
        targets={'ENVIRONMENT_VECTOR':96,'STRING_LENGTH':252,'COMPARE_STRING_PREFIX':512}
        edition=dict(values={'ENVIRONMENT_VECTOR':96},calls={'STRING_LENGTH':-748,'COMPARE_STRING_PREFIX':-488})
        def call(e=edition,r=row,d=None):
            with patch('qualify_c.environment_lookup_targets',return_value=targets):
                return mixed_leaf_targets(self.fragment(),r,e,None,1000,'unit','test',dict(e['calls']) if d is None else d,b'')
        expected,absolute,relative=call();self.assertEqual(expected,{11:(2,96,2)})
        self.assertEqual([(r['offset'],r['interior_offset']) for r in relative],[(24,124),(40,0)])
        for name in targets:
            bad=copy.deepcopy(edition)
            if name=='ENVIRONMENT_VECTOR':bad['values'][name]+=4
            else:bad['calls'][name]+=1
            with self.assertRaises(ValueError):call(e=bad)
        for key,value in [('width',4),('target',1),('sites',[12]),('delta',1)]:
            bad=copy.deepcopy(row);bad['fields'][0][key]=value
            with self.assertRaises(ValueError):call(r=bad)

def fixture():
    b=bytearray(8192);b[128:332]=STRINGS;b[512:578]=PREFIX
    parent=bytearray(1336);parent[:7]=b'ENVTEST';b[4160:5496]=parent
    l=SimpleNamespace(code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    assemblies=[dict(source='src/game/runtime_strings.asm',size=204),dict(source='src/game/compare_string_prefix_ignore_case.asm',size=66),dict(source='src/game/runtime_voice_music_fpu_data.asm',size=1336)]
    pieces=[dict(assembly=0,start=0,size=204,offset=128),dict(assembly=1,start=0,size=66,offset=512),dict(assembly=2,start=0,size=1336,offset=4160)]
    m=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',size=len(b),sha256=hashlib.sha256(b).hexdigest(),pieces=pieces)])
    return bytes(b),l,[[],[]],m,(64,1336,hashlib.sha256(parent).hexdigest())

class EnvironmentAnchorTests(unittest.TestCase):
    def call(self,b,l,p,m,a):
        m=copy.deepcopy(m);m['images'][0]['sha256']=hashlib.sha256(b).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.VOICE_INIT_DATA_ANCHORS',{('unit','test'):a}):
            return environment_lookup_targets(b,m,'unit','test')
    def test_every_complete_code_and_data_anchor_byte(self):
        b,l,p,m,a=fixture();self.assertEqual(self.call(b,l,p,m,a),{'ENVIRONMENT_VECTOR':96,'STRING_LENGTH':252,'COMPARE_STRING_PREFIX':512})
        for start,size in ((128,204),(512,66),(4160,1336)):
            for i in range(size):
                bad=bytearray(b);bad[start+i]^=1
                with self.subTest(start=start,byte=i),self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,a)
    def test_each_anchor_requires_unique_unsliced_placement(self):
        b,l,p,m,a=fixture()
        for i in range(3):
            for key,value in [('start',1),('size',1),('offset',m['images'][0]['pieces'][i]['offset']+4)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(bad['images'][0]['pieces'][i])
            with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
    def test_every_intersecting_loader_write_rejected(self):
        b,l,p,m,a=fixture()
        for start,size in ((128,204),(512,66),(4096+96,4)):
            for address in range(start-3,start+size):
                pages=copy.deepcopy(p);pages[address//4096].append((address%4096,2,0,4))
                with self.assertRaises(ValueError):self.call(b,l,pages,m,a)
    def test_extents_initial_slot_and_comparator_contract(self):
        b,l,p,m,a=fixture()
        for key,value in [('code_size',577),('data_pages',0),('final_page_size',0),('final_page_size',4097),('data_size',4095)]:
            bad=copy.copy(l);setattr(bad,key,value)
            with self.assertRaises(ValueError):self.call(b,bad,p,m,a)
        bad=bytearray(b);bad[4192]=1
        changed=(a[0],a[1],hashlib.sha256(bad[4160:5496]).hexdigest())
        with self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,changed)
        source='src/game/compare_string_prefix_ignore_case.asm'
        for key,value in [('symbol','other_'),('size',65),('kind','data')]:
            entry=dict(REPLACEMENTS[source]);entry[key]=value
            with patch.dict(REPLACEMENTS,{source:entry}),self.assertRaises(ValueError):self.call(b,l,p,m,a)
