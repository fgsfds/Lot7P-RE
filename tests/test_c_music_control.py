"""Pin complete music wrapper objects and their independent device bindings."""
from pathlib import Path
from unittest.mock import patch
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (music_control_record_shape,mixed32_bindings,extract_mixed_leaf,extract_leaf,
                     MUSIC_SET_TEMPLATE,MUSIC_GET_TEMPLATE,Mixed32Fragment,Mixed32Binding)
from qualify_c import mixed_leaf_targets
from test_c_leaf_omf import record

def entries():
    for role in ('set','get'):
        e=REPLACEMENTS['src/game/'+role+'_music_control.asm']
        yield role,e,music_control_record_shape(e['symbol'],mixed32_bindings(e['mixed32']))
def module(shape):return b''.join(record(t,d) for t,d in shape)

class MusicControlObjectTests(unittest.TestCase):
    def test_whole_modules_and_two_external_operands(self):
        for role,e,shape in entries():
            f=extract_mixed_leaf(module(shape),e['symbol'],e['mixed32'])
            self.assertEqual(len(shape),27);self.assertEqual(f.data,MUSIC_SET_TEMPLATE if role=='set' else MUSIC_GET_TEMPLATE)
            values={'MUSIC_DEVICE':7236,e['mixed32'][1]['define']:30000};bound=f.bind(values)
            for b in e['mixed32']:
                at=b['offset'];value=int.from_bytes(bound[at:at+4],'little',signed=b['kind']=='rel32')
                self.assertEqual(value+(at+4 if b['kind']=='rel32' else 0),values[b['define']])
            with self.assertRaises(ValueError):extract_leaf(module(shape),e['symbol'])

    def test_every_fixed_record_byte_rejected(self):
        for role,e,shape in entries():
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    if i==4 and 2<=j<6:continue
                    changed=bytearray(data);changed[j]^=1;bad=list(shape);bad[i]=(tag,bytes(changed))
                    with self.subTest(role=role,record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(bad),e['symbol'],e['mixed32'])

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for role,e,shape in entries():
            for i in range(len(shape)):
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_mixed_leaf(module(bad),e['symbol'],e['mixed32'])
            bad=bytearray(module(shape));bad[-1]^=1
            for blob in (bytes(bad),module(shape)[:-1],module(shape)+b'\0'):
                with self.assertRaises(ValueError):extract_mixed_leaf(blob,e['symbol'],e['mixed32'])
            for tag in (0x8c,0x9d,0xa1,0xa3):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape[:-1]+[(tag,b'\0')]+shape[-1:]),e['symbol'],e['mixed32'])

class MusicControlBindingTests(unittest.TestCase):
    def test_independent_device_anchor_and_canonical_identity(self):
        for role,e,shape in entries():
            b=mixed32_bindings(e['mixed32'])[0];fragment=Mixed32Fragment(bytes(e['size']),(b,))
            row=dict(source=role+'_music_control',fields=[dict(symbol='MUSIC_DEVICE',target=2,width=2,delta=None,sites=[b.offset])])
            helper='music_query_or_error_target' if role=='set' else 'music_backend_control_target'
            with patch('qualify_c.'+helper,return_value=7236) as anchor:
                out=mixed_leaf_targets(fragment,row,{'values':{'MUSIC_DEVICE':7236}},None,0,'unit','music.exe',{})
                self.assertEqual(out[0],{b.offset:(2,7236,2)});anchor.assert_called_once_with(None,'unit','music.exe',return_device=True)
                for key,value in (('symbol','_other'),('target_source','src/game/'+role+'_music_control.asm'),('kind','rel32')):
                    d=vars(b).copy();d[key]=value
                    with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(bytes(e['size']),(Mixed32Binding(**d),)),row,{'values':{'MUSIC_DEVICE':7236}},None,0,'unit','music.exe',{})
                with self.assertRaises(ValueError):mixed_leaf_targets(fragment,row,{'values':{'MUSIC_DEVICE':7232}},None,0,'unit','music.exe',{})

    def test_tail_call_canonical_backend_and_definition(self):
        for role,e,shape in entries():
            b=mixed32_bindings(e['mixed32'])[1];fragment=Mixed32Fragment(bytes(e['size']),(b,))
            helper='music_backend_control_target' if role=='set' else 'music_query_or_error_target'
            with patch('qualify_c.'+helper,return_value=30000):
                out=mixed_leaf_targets(fragment,dict(source=role+'_music_control',fields=[]),{},None,100,'unit','music.exe',{b.define:29900})
                self.assertEqual(out[2][0]['code_offset'],30000)
                for d in ({b.define:30000},{b.define:100},{}):
                    with self.assertRaises(ValueError):mixed_leaf_targets(fragment,dict(source=role+'_music_control',fields=[]),{},None,100,'unit','music.exe',d)
                bad=vars(b).copy();bad['target_source']='src/game/'+role+'_music_control.asm'
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(bytes(e['size']),(Mixed32Binding(**bad),)),dict(source=role+'_music_control',fields=[]),{},None,100,'unit','music.exe',{b.define:29900})
