"""Validate the exact vector wrapper object and complete DOS vector service."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (VOICE_FRAME_CALL_TEMPLATE,voice_frame_call_record_shape,extract_mixed_leaf,
                     extract_leaf,mixed32_bindings,Mixed32Fragment,Mixed32Binding)
from qualify_c import RUNTIME_VECTOR_SERVICE_TEMPLATE,runtime_vector_service_target,mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/runtime_vector_set.asm'];BINDING=ENTRY['mixed32']

def fixture():
    key=('unit','vector.exe');entry=64;target=entry+0x283;mode=66
    code=bytearray(RUNTIME_VECTOR_SERVICE_TEMPLATE)
    for site in (5,14):code[site:site+4]=mode.to_bytes(4,'little')
    blob=bytearray(8192);blob[target:target+45]=code
    layout=SimpleNamespace(entry=entry,code_size=4096,data_size=4096,code_pages=1,data_pages=1,final_page_size=4096)
    pages=[[(target+s,2,mode,2) for s in (5,14)],[]]
    return key,bytes(blob),layout,pages,target

class RuntimeVectorTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,key=('unit','vector.exe'),stack_base=32):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.RUNTIME_GLOBALS',{key:(stack_base,0,0,0)}),patch('qualify_c.parse',return_value=(layout,pages,0)):
            return runtime_vector_service_target(blob,*key)

    def test_new_public_uses_complete_observed_four_segment_object(self):
        shape=voice_frame_call_record_shape(ENTRY['symbol'],BINDING[0]['symbol']);blob=b''.join(record(t,d) for t,d in shape)
        self.assertEqual(len(shape),25);self.assertEqual(sum(t==0x99 for t,d in shape),4)
        f=extract_mixed_leaf(blob,ENTRY['symbol'],BINDING)
        self.assertEqual(f.data,VOICE_FRAME_CALL_TEMPLATE);self.assertEqual(len(f),12)
        with self.assertRaises(ValueError):extract_leaf(blob,ENTRY['symbol'])
        with self.assertRaises(ValueError):extract_mixed_leaf(blob,'other_',BINDING)

    def test_complete_service_and_runtime_entry_offset(self):
        key,blob,layout,pages,target=fixture();self.assertEqual(self.resolve(blob,layout,pages,key),target)
        self.assertEqual(len(RUNTIME_VECTOR_SERVICE_TEMPLATE),45)

    def test_every_service_byte_and_joint_mode_operand_relocation_change_rejected(self):
        key,blob,layout,pages,target=fixture()
        for at in range(target,target+45):
            bad=bytearray(blob);bad[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(bad),layout,pages,key)
        bad=bytearray(blob)
        for site in (5,14):bad[target+site:target+site+4]=(67).to_bytes(4,'little')
        changed=[[(s,2,67,w) for s,o,v,w in pages[0]],[]]
        with self.assertRaises(ValueError):self.resolve(bytes(bad),layout,changed,key)

    def test_width_object_missing_duplicate_and_intersecting_writes_rejected(self):
        key,blob,layout,pages,target=fixture();a=pages[0][0]
        for case in ('width','object','missing','duplicate','before','after'):
            p=copy.deepcopy(pages)
            if case=='width':p[0][0]=(a[0],2,66,4)
            elif case=='object':p[0][0]=(a[0],1,66,2)
            elif case=='missing':p[0].pop(0)
            elif case=='duplicate':p[0].append(a)
            elif case=='before':p[0].append((target-1,2,66,2))
            else:p[0].append((target+44,2,66,2))
            with self.subTest(case=case),self.assertRaises(ValueError):self.resolve(blob,layout,p,key)

    def test_entry_globals_and_stored_virtual_bounds_rejected(self):
        key,blob,layout,pages,target=fixture()
        for field,value in (('entry',65),('code_size',target+44),('data_size',65),('data_pages',0),('final_page_size',0),('final_page_size',65),('data_pages',2)):
            l=copy.copy(layout);setattr(l,field,value)
            with self.subTest(field=field,value=value),self.assertRaises(ValueError):self.resolve(blob,l,pages,key)
        for stack in (-35,65536,33):
            with self.assertRaises(ValueError):self.resolve(blob,layout,pages,key,stack_base=stack)

    def test_canonical_service_symbol_source_offset_and_definition(self):
        b=mixed32_bindings(BINDING)[0];row=dict(source='runtime_vector_set',fields=[])
        with patch('qualify_c.runtime_vector_service_target',return_value=1000):
            out=mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(b,)),row,{},None,100,'unit','vector.exe',{'FUNCTION_2586B':900})
            self.assertEqual(out[2][0]['code_offset'],1000)
            for k,v in (('offset',5),('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','abs32')):
                d=vars(b).copy();d[k]=v
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(Mixed32Binding(**d),)),row,{},None,100,'unit','vector.exe',{'FUNCTION_2586B':900})
            with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(VOICE_FRAME_CALL_TEMPLATE,(b,)),row,{},None,100,'unit','vector.exe',{'FUNCTION_2586B':1000})
