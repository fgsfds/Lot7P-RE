"""Qualify complete paired and selected callback installer modules and roles."""
from pathlib import Path
from unittest.mock import patch
import copy,hashlib,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import VOICE_INSTALLER_BINDINGS,VOICE_INSTALLER_TEMPLATES,voice_installer_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import mixed_leaf_targets,voice_callback_setter_target
from test_c_note_field import module
from test_c_voice_callback_wrappers import fixture
ROLES=('355dc','35614','3564c','35684')
def decl(role):return REPLACEMENTS['src/game/voice_support_'+role+'.asm']['mixed32']
def fragment(role):return extract_mixed_leaf(module(voice_installer_record_shape(role)),'lot7p_voice_support_'+role+'_',decl(role))
class VoiceInstallerTests(unittest.TestCase):
    def test_full_modules_and_physical_addends_bound_once(self):
        for role,addends in zip(ROLES,((4,8),(12,16),(20,24),(28,32))):
            f=fragment(role);shape=voice_installer_record_shape(role)
            self.assertEqual(len(shape),27);self.assertEqual(len(f),68 if role=='35684' else 56)
            self.assertEqual(f.data,VOICE_INSTALLER_TEMPLATES[role]);self.assertEqual([b.symbol_addend for b in f.bindings if b.kind=='abs32'],list(addends))
            values={b.define:1000+b.symbol_addend if b.kind=='abs32' else 512 for b in f.bindings};raw=f.bind(values)
            for b in f.bindings:
                self.assertEqual(int.from_bytes(raw[b.offset:b.offset+4],'little',signed=b.kind=='rel32'),values[b.define] if b.kind=='abs32' else 512-b.offset-4)
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',decl(role))
    def test_every_fixed_record_byte_missing_duplicate_and_trailing(self):
        for role in ROLES:
            shape=voice_installer_record_shape(role)
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    if i==4 and 2<=j<6:continue
                    raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                    with self.subTest(role=role,record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),'lot7p_voice_support_'+role+'_',decl(role))
                for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),'lot7p_voice_support_'+role+'_',decl(role))
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape)+b'\0','lot7p_voice_support_'+role+'_',decl(role))
    def test_canonical_declarations_only(self):
        for role in ROLES:
            for i in range(4):
                for k,v in [('symbol','_other'),('define','OTHER'),('target_source','src/game/other.asm'),('offset',decl(role)[i]['offset']+1),('symbol_addend',decl(role)[i]['symbol_addend']+4),('symbol_addend',float(decl(role)[i]['symbol_addend']))]:
                    d=copy.deepcopy(decl(role));d[i][k]=v
                    with self.assertRaises(ValueError):mixed32_bindings(d)
    def test_independent_slots_and_primary_alternate_roles(self):
        data={f'STATE_{0x32fc+4*i:X}':1000+4*i for i in range(11)}
        for role in ROLES:
            f=fragment(role);values={b.define:1000+b.symbol_addend for b in f.bindings if b.kind=='abs32'}
            fields=[dict(symbol=b.define,target=2,width=2,delta=None,sites=[b.offset]) for b in f.bindings if b.kind=='abs32'];row=dict(source='voice_support_'+role,fields=fields)
            call=f.bindings[1].define
            with patch('qualify_c.voice_initializer_targets',return_value=data),patch('qualify_c.voice_callback_setter_target',return_value=512) as setter:
                out=mixed_leaf_targets(f,row,{'values':values},None,0,'unit','test',{call:512},b'')
                self.assertEqual(len(out[0]),2);self.assertEqual(len(out[2]),2)
                self.assertEqual(setter.call_args.args[-1],'set_voice_callback_alternate' if role=='35684' else 'set_voice_callback')
                wrong=dict(values);wrong[f.bindings[0].define]+=4
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':wrong},None,0,'unit','test',{call:512},b'')
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':values},None,0,'unit','test',{call:472},b'')

class PrimarySetterTests(unittest.TestCase):
    def call(self,b,l,p,r,m,source='set_voice_callback'):
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[r]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}):
            return voice_callback_setter_target(b,m,'unit','test',source)
    def setup_fixture(self):
        b,l,p,r,m=fixture();r['source']='set_voice_callback';m['assemblies'][0]['source']='src/game/set_voice_callback.asm';return b,l,p,r,m
    def test_complete_primary_entry_and_identical_body_substitution(self):
        b,l,p,r,m=self.setup_fixture();self.assertEqual(self.call(b,l,p,r,m),64)
        with self.assertRaises(ValueError):self.call(b,l,p,r,m,'other')
        with self.assertRaises(ValueError):self.call(b,l,p,r,m,'set_voice_callback_alternate')
        for i in range(40):
            raw=bytearray(b);raw[64+i]^=1
            with self.assertRaises(ValueError):self.call(bytes(raw),l,p,r,m)
        row=copy.deepcopy(r);row['offset']=128
        with self.assertRaises(ValueError):self.call(b,l,p,row,m)
        bad=copy.deepcopy(m);bad['images'][0]['pieces'][0]['offset']=128
        with self.assertRaises(ValueError):self.call(b,l,p,r,bad)
    def test_all_primary_intersecting_loader_writes_rejected(self):
        b,l,p,r,m=self.setup_fixture()
        for address in range(61,104):
            with self.assertRaises(ValueError):self.call(b,l,[[(address,1,0,4)],[]],r,m)
