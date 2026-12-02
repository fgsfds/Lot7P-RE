"""Pin the complete split integer-parser module and independent table anchor."""
from pathlib import Path
from unittest.mock import patch
import copy,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (STRING_INTEGER_TEMPLATE,STRING_INTEGER_PUBLIC,
                     string_integer_record_shape,extract_mixed_leaf,extract_leaf,
                     mixed32_bindings,Mixed32Fragment)
from qualify_c import mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/runtime_platform_373f0.asm'];BINDING=ENTRY['mixed32']
SHAPE=string_integer_record_shape()

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class StringIntegerTests(unittest.TestCase):
    def test_full_split_module_and_all_four_bound_operands(self):
        self.assertEqual(len(SHAPE),25);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        self.assertEqual([(int.from_bytes(d[2:6],'little'),len(d)-6) for t,d in SHAPE if t==0xa1],[(0,174),(174,128)])
        f=extract_mixed_leaf(module(),STRING_INTEGER_PUBLIC,BINDING)
        self.assertEqual(f.data,STRING_INTEGER_TEMPLATE);self.assertEqual(len(f),302)
        b=f.bind(dict(STATE_14A0=5280,FUNCTION_26546=-69290,FUNCTION_37530=320))
        self.assertEqual(int.from_bytes(b[34:38],'little'),5280)
        for site,target in ((114,-69290),(170,320),(243,-69290)):
            self.assertEqual(int.from_bytes(b[site:site+4],'little',signed=True),target-site-4)
        with self.assertRaises(ValueError):extract_leaf(module(),STRING_INTEGER_PUBLIC)

    def test_every_record_byte_including_split_and_external_context_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_mixed_leaf(module(shape),STRING_INTEGER_PUBLIC,BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),STRING_INTEGER_PUBLIC,BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),STRING_INTEGER_PUBLIC,BINDING)
        b=bytearray(module());b[-1]^=1
        for blob in (bytes(b),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,STRING_INTEGER_PUBLIC,BINDING)

    def test_canonical_public_and_each_declaration_required(self):
        with self.assertRaises(ValueError):extract_mixed_leaf(module(),'other_',BINDING)
        for i in range(4):
            for key,value in (('offset',BINDING[i]['offset']+1),('kind','abs32' if i else 'rel32'),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')):
                b=copy.deepcopy(BINDING);b[i][key]=value
                with self.subTest(binding=i,key=key),self.assertRaises(ValueError):extract_mixed_leaf(module(),STRING_INTEGER_PUBLIC,b)
        for i in range(4):
            with self.assertRaises(ValueError):mixed32_bindings(BINDING[:i]+BINDING[i+1:])

    def test_table_alias_uses_independent_anchor_and_canonical_callees(self):
        bindings=mixed32_bindings(BINDING);f=Mixed32Fragment(STRING_INTEGER_TEMPLATE,bindings)
        fields=[dict(symbol='STATE_14A0',target=2,width=2,delta=None,sites=[34])]
        row=dict(source='runtime_platform_373f0',fields=fields)
        tables=5280;edition=dict(values={'STATE_14A0':tables})
        mapping=(0,0,0,0x40c4,0,0,0);start=256
        targets=[dict(source='errno_address',offset=16,size=6,fields=[],editions=[dict(version='unit',name='stol.exe')]),
                 dict(source='runtime_platform_37530',offset=512,size=80,fields=[],editions=[dict(version='unit',name='stol.exe')])]
        definitions=dict(STATE_14A0=tables,FUNCTION_26546=-240,FUNCTION_37530=256)
        with patch('qualify_c.runtime_character_class_target',return_value=tables),patch('qualify_c.ENGINE_HELPER_LAYOUTS',targets):
            result=mixed_leaf_targets(f,row,edition,mapping,start,'unit','stol.exe',dict(definitions))
            self.assertEqual(result[0],{34:(2,tables,2)})
            self.assertEqual([(r['offset'],r['code_offset']) for r in result[2]],[(114,16),(170,512),(243,16)])
            bad=copy.deepcopy(edition);bad['values']['STATE_14A0']+=1
            with self.assertRaises(ValueError):mixed_leaf_targets(f,row,bad,mapping,start,'unit','stol.exe',dict(definitions))
            bad=copy.deepcopy(row);bad['fields'][0]['width']=4
            with self.assertRaises(ValueError):mixed_leaf_targets(f,bad,edition,mapping,start,'unit','stol.exe',dict(definitions))
            for symbol in ('FUNCTION_26546','FUNCTION_37530','STATE_14A0'):
                bad=dict(definitions);bad[symbol]+=1
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,edition,mapping,start,'unit','stol.exe',bad)
