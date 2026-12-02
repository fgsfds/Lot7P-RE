"""Pin all three callback wrapper objects, slots and the complete alternate setter."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_CALLBACK_WRAPPER_BINDINGS,VOICE_CALLBACK_WRAPPER_TEMPLATE,
                     voice_callback_wrapper_record_shape,extract_mixed_leaf,mixed32_bindings)
from qualify_c import mixed_leaf_targets,voice_callback_setter_target
from test_c_note_field import module
ROLES=('356c8','356e8','35708')
def decl(role):return REPLACEMENTS['src/game/voice_support_'+role+'.asm']['mixed32']
def fragment(role):return extract_mixed_leaf(module(voice_callback_wrapper_record_shape(role)),'lot7p_voice_support_'+role+'_',decl(role))

class CallbackWrapperObjectTests(unittest.TestCase):
    def test_all_complete_objects_and_physical_addends_once(self):
        for role,addend in zip(ROLES,(40,36,0)):
            f=fragment(role);shape=voice_callback_wrapper_record_shape(role)
            self.assertEqual(len(shape),27);self.assertEqual(f.data,VOICE_CALLBACK_WRAPPER_TEMPLATE)
            self.assertEqual(f.bindings[0].symbol_addend,addend)
            values={f.bindings[0].define:1000+addend,'SET_VOICE_CALLBACK_ALTERNATE':512}
            bound=f.bind(values);self.assertEqual(int.from_bytes(bound[7:11],'little'),1000+addend)
            self.assertEqual(int.from_bytes(bound[12:16],'little',signed=True),512-16)
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',decl(role))

    def test_every_fixed_module_byte_and_record_membership(self):
        for role in ROLES:
            shape=voice_callback_wrapper_record_shape(role)
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    if i==4 and 2<=j<6:continue
                    b=bytearray(data);b[j]^=1;changed=list(shape);changed[i]=(tag,bytes(b))
                    with self.subTest(role=role,record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),'lot7p_voice_support_'+role+'_',decl(role))
                for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),'lot7p_voice_support_'+role+'_',decl(role))

    def test_canonical_declarations_only(self):
        for role in ROLES:
            for i in range(2):
                for field,value in [('offset',decl(role)[i]['offset']+1),('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm'),('symbol_addend',decl(role)[i]['symbol_addend']+4),('symbol_addend',float(decl(role)[i]['symbol_addend']))]:
                    d=copy.deepcopy(decl(role));d[i][field]=value
                    with self.assertRaises(ValueError):mixed32_bindings(d)
            for d in (decl(role)[:1],decl(role)*2):
                with self.assertRaises(ValueError):mixed32_bindings(d)

    def test_independent_slot_and_exact_setter_roles(self):
        values={'STATE_32FC':1000,'STATE_3320':1036,'STATE_3324':1040}
        for role in ROLES:
            f=fragment(role);b=f.bindings[0]
            row={'source':'voice_support_'+role,'fields':[dict(symbol=b.define,target=2,width=2,delta=None,sites=[7])]}
            with patch('qualify_c.voice_initializer_targets',return_value=values),patch('qualify_c.voice_callback_setter_target',return_value=512):
                out=mixed_leaf_targets(f,row,{'values':values},None,0,'unit','test',{'SET_VOICE_CALLBACK_ALTERNATE':512},b'')
                self.assertEqual(out[0],{7:(2,values[b.define],2)});self.assertEqual(out[2][0]['code_offset'],512)
                wrong=dict(values);wrong[b.define]+=4
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':wrong},None,0,'unit','test',{'SET_VOICE_CALLBACK_ALTERNATE':512},b'')
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':values},None,0,'unit','test',{'SET_VOICE_CALLBACK_ALTERNATE':472},b'')

def fixture():
    template=bytes.fromhex('5589e55389c3833800740485d2750b669cfa8913669d31c0eb05b8010000008d65fc5b5dc38d4000')
    blob=bytearray(8192);blob[64:104]=template;blob[128:168]=template
    l=SimpleNamespace(code_size=4096,code_pages=1,data_size=4096,data_pages=1,final_page_size=4096)
    row=dict(source='set_voice_callback_alternate',size=40,offset=64,fields=[],editions=[dict(version='unit',name='test',calls={})])
    m={'assemblies':[dict(source='src/game/set_voice_callback_alternate.asm',size=40)],'images':[dict(version='unit',program='test',pieces=[dict(assembly=0,start=0,size=40,offset=64)])]}
    return bytes(blob),l,[[],[]],row,m
class CallbackSetterPlacementTests(unittest.TestCase):
    def call(self,blob,l,p,row,m,rows=None):
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row] if rows is None else rows),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}):
            return voice_callback_setter_target(blob,m,'unit','test')
    def test_complete_bytes_bounds_and_canonical_entry_even_if_body_identical(self):
        b,l,p,r,m=fixture();self.assertEqual(self.call(b,l,p,r,m),64)
        for i in range(40):
            blob=bytearray(b);blob[64+i]^=1
            with self.assertRaises(ValueError):self.call(bytes(blob),l,p,r,m)
        row=copy.deepcopy(r);row['offset']=128
        with self.assertRaises(ValueError):self.call(b,l,p,row,m)
        for field,value in [('start',1),('size',39),('offset',128)]:
            bad=copy.deepcopy(m);bad['images'][0]['pieces'][0][field]=value
            with self.assertRaises(ValueError):self.call(b,l,p,r,bad)
        for field,value in [('size',39),('fields',[{}])]:
            row=copy.deepcopy(r);row[field]=value
            with self.assertRaises(ValueError):self.call(b,l,p,row,m)
        with self.assertRaises(ValueError):self.call(b,l,p,r,m,[r,r])
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):self.call(b,l,p,r,bad)
        bad=copy.copy(l);bad.code_size=100
        with self.assertRaises(ValueError):self.call(b,bad,p,r,m)
    def test_all_intersecting_loader_writes_rejected(self):
        b,l,p,r,m=fixture()
        for address in range(61,104):
            with self.subTest(address=address),self.assertRaises(ValueError):self.call(b,l,[[(address,1,0,4)],[]],r,m)
