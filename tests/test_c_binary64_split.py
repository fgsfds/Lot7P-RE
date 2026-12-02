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
from build_c import REPLACEMENTS,c_attribution
from omf_leaf import BINARY64_SPLIT_PUBLIC,BINARY64_SPLIT_TEMPLATE,binary64_split_record_shape,extract_leaf
from qualify_c import qualify
from test_c_exit_callback_register import module

NAME='src/game/binary64_split_exponent.asm';ENTRY=REPLACEMENTS[NAME]

class Binary64SplitTests(unittest.TestCase):
    def test_complete_native_stack_abi_and_no_support_fixups(self):
        shape=binary64_split_record_shape();f=extract_leaf(module(shape),BINARY64_SPLIT_PUBLIC)
        self.assertEqual(len(shape),23);self.assertEqual(len(f),79)
        self.assertEqual(hashlib.sha256(f).hexdigest(),ENTRY['sha256'])
        self.assertEqual(f[:8],bytes.fromhex('50525589e583ec08'))
        self.assertEqual(f[-9:],bytes.fromhex('dd45f8c95a58c20c00'))
        self.assertEqual(next(data for tag,data in shape if tag==0xa1),bytes.fromhex('800100000000')+f)
        self.assertEqual(sum(tag==0x8c for tag,_ in shape),1)
        self.assertFalse(any(tag in (0x9c,0x9d) for tag,_ in shape))
        for symbol in ('other_','__8087','__init_387_emulator'):
            with self.assertRaises(ValueError):extract_leaf(module(shape),symbol)
    def test_reject_every_fixed_module_byte_and_record_boundary(self):
        shape=binary64_split_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                variable_time=tag==0x88 and data[:2]==b'\x80\xe9' and len(data)==16 and 2<=j<6
                bad=list(shape);item=bytearray(data);item[j]^=1;bad[i]=(tag,bytes(item))
                if variable_time:
                    self.assertEqual(extract_leaf(module(bad),BINARY64_SPLIT_PUBLIC),BINARY64_SPLIT_TEMPLATE)
                else:
                    with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_leaf(module(bad),BINARY64_SPLIT_PUBLIC)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_leaf(module(bad),BINARY64_SPLIT_PUBLIC)
        raw=module(shape)
        for bad in (raw+b'\0',raw[:-1],raw[:-1]+bytes([raw[-1]^1])):
            with self.assertRaises(ValueError):extract_leaf(bad,BINARY64_SPLIT_PUBLIC)
    def test_reject_new_support_externals_fixups_and_nonzero_public(self):
        shape=binary64_split_record_shape()
        for record in ((0x8c,b'\x05other\0'),(0x9d,bytes.fromhex('e404160201'))):
            with self.assertRaises(ValueError):extract_leaf(module(shape[:-1]+[record]+shape[-1:]),BINARY64_SPLIT_PUBLIC)
        i=next(i for i,(tag,_) in enumerate(shape) if tag==0x91)
        for offset in (1,78,79):
            bad=list(shape);tag,data=bad[i];bad[i]=(tag,data[:-5]+offset.to_bytes(4,'little')+b'\0')
            with self.assertRaises(ValueError):extract_leaf(module(bad),BINARY64_SPLIT_PUBLIC)
    def test_reference_qualification_rejects_every_intersecting_loader_write(self):
        blob=bytearray(1024);blob[128:207]=BINARY64_SPLIT_TEMPLATE;blob=bytes(blob)
        row=dict(source='binary64_split_exponent',size=79,offset=128,fields=[],editions=[dict(version='unit',name='test',calls={})])
        with tempfile.TemporaryDirectory() as directory:
            ref=Path(directory);(ref/'unit').mkdir();(ref/'unit/test').write_bytes(blob)
            def run(pages):
                with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=1024),pages,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}):
                    return qualify(ref,{NAME:BINARY64_SPLIT_TEMPLATE})
            result=run([[]]);self.assertEqual(result[0]['size'],79);self.assertEqual(result[0]['le_fixups'],[])
            for address in range(125,207):
                with self.subTest(address=address),self.assertRaises(ValueError):run([[(address,2,0,4)]])
    def test_only_full79_bytes_receive_production_credit(self):
        manifest=json.loads((ROOT/'tools/game_build_manifest.json').read_text())
        report=c_attribution(manifest,{NAME:BINARY64_SPLIT_TEMPLATE})
        self.assertEqual(report['c_code_bytes'],316);self.assertEqual(report['c_data_bytes'],0)
        self.assertEqual(sorted(i['c_code_bytes'] for i in report['images']),[0,79,79,79,79])
        placements=[p for im in manifest['images'] for p in im['pieces'] if manifest['assemblies'][p['assembly']]['source']==NAME]
        self.assertEqual(len(placements),4);self.assertTrue(all((p['start'],p['size'])==(0,79) for p in placements))

if __name__=='__main__':unittest.main()
