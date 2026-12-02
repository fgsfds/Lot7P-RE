import hashlib,json,sys
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import tempfile,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_attribution
from omf_leaf import VECTOR_GET_PUBLIC,VECTOR_GET_TEMPLATE,VECTOR_GET_BINDING,vector_get_record_shape,extract_relocatable_leaf
from qualify_c import qualify
from test_c_exit_callback_register import module

class VectorGetTests(unittest.TestCase):
    def test_full_module_bytes_records_and_checksums(self):
        for role,e in {'get':dict(public=VECTOR_GET_PUBLIC,template=VECTOR_GET_TEMPLATE,binding=VECTOR_GET_BINDING)}.items():
            shape=vector_get_record_shape();decl=[vars(e['binding'])]
            f=extract_relocatable_leaf(module(shape),e['public'],decl)
            self.assertEqual(len(shape),27);self.assertEqual(f.data,e['template'])
            self.assertEqual(len(f),12)
            self.assertEqual(f.data[:4],bytes.fromhex('5589e5e8'));self.assertEqual(f.data[-4:],bytes.fromhex('89ec5dc3'))
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    bad=list(shape);v=bytearray(data);v[j]^=1;bad[i]=(tag,bytes(v))
                    if tag==0x88 and len(data)==16 and data[:2]==b'\x80\xe9' and 2<=j<6:
                        self.assertEqual(extract_relocatable_leaf(module(bad),e['public'],decl),f)
                    else:
                        with self.subTest(role=role,record=i,byte=j),self.assertRaises(ValueError):extract_relocatable_leaf(module(bad),e['public'],decl)
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_relocatable_leaf(module(bad),e['public'],decl)
            raw=module(shape)
            for bad in (raw+b'\0',raw[:-1],raw[:-1]+bytes([raw[-1]^1])):
                with self.assertRaises(ValueError):extract_relocatable_leaf(bad,e['public'],decl)
    def test_binding_identity_and_extra_linker_work_rejected(self):
        for role,e in {'get':dict(public=VECTOR_GET_PUBLIC,template=VECTOR_GET_TEMPLATE,binding=VECTOR_GET_BINDING)}.items():
            shape=vector_get_record_shape();decl=[vars(e['binding'])]
            for key,value in [('offset',e['binding'].offset+1),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=[dict(decl[0],**{key:value})]
                with self.assertRaises(ValueError):extract_relocatable_leaf(module(shape),e['public'],bad)
            with self.assertRaises(ValueError):extract_relocatable_leaf(module(shape),'other_',decl)
            for record in ((0x8c,b'\x05other\0'),(0x9d,bytes.fromhex('a405160201'))):
                with self.assertRaises(ValueError):extract_relocatable_leaf(module(shape[:-1]+[record]+shape[-1:]),e['public'],decl)
    def test_reference_full_span_target_and_all_intersecting_writes(self):
        for role,e in {'get':dict(public=VECTOR_GET_PUBLIC,template=VECTOR_GET_TEMPLATE,binding=VECTOR_GET_BINDING)}.items():
            name='src/game/runtime_vector_get.asm';entry=REPLACEMENTS[name];f=extract_relocatable_leaf(module(vector_get_record_shape()),e['public'],entry['rel32'])
            code=f.bind({e['binding'].define:-32});blob=bytearray(1024);blob[128:128+len(code)]=code;blob=bytes(blob)
            edition=dict(version='unit',name='test',calls={e['binding'].define:-32})
            row=dict(source=Path(name).stem,size=len(code),offset=128,fields=[],editions=[edition])
            target=dict(source=Path(e['binding'].target_source).stem,size=1,offset=96,fields=[],editions=[dict(version='unit',name='test',calls={})])
            with tempfile.TemporaryDirectory() as directory:
                ref=Path(directory);(ref/'unit').mkdir();(ref/'unit/test').write_bytes(blob)
                def run(pages):
                    with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=1024),pages,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row,target]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}):return qualify(ref,{name:f})
                result=run([[]]);self.assertEqual(result[0]['size'],len(code));self.assertEqual(result[0]['omf_rel32_targets'][0]['code_offset'],96)
                for address in range(125,128+len(code)):
                    with self.assertRaises(ValueError):run([[(address,2,0,4)]])
                edition['calls'][e['binding'].define]=-31
                with self.assertRaises(ValueError):run([[]])
    def test_only_full_wrapper_receives48_instruction_bytes(self):
        manifest=json.loads((ROOT/'tools/game_build_manifest.json').read_text());compiled={}
        for role,e in {'get':dict(public=VECTOR_GET_PUBLIC,template=VECTOR_GET_TEMPLATE,binding=VECTOR_GET_BINDING)}.items():
            name='src/game/runtime_vector_get.asm';compiled[name]=extract_relocatable_leaf(module(vector_get_record_shape()),e['public'],REPLACEMENTS[name]['rel32'])
        report=c_attribution(manifest,compiled);self.assertEqual(report['c_code_bytes'],48);self.assertEqual(report['c_data_bytes'],0)
        self.assertEqual(sorted(i['c_code_bytes'] for i in report['images']),[0,12,12,12,12])

class MidiPayloadAttributionTests(unittest.TestCase):
    def test_full_typed_table_is_data_without_instruction_credit(self):
        name='src/game/midi_channel_payload_lengths.asm';entry=REPLACEMENTS[name]
        data=b''.join(v.to_bytes(4,'little') for v in (0,0,0,0,0,0,0,0,2,2,2,2,1,1,2,0))
        self.assertEqual(hashlib.sha256(data).hexdigest(),entry['sha256'])
        self.assertEqual(entry['kind'],'data');self.assertEqual(entry['size'],64)
        manifest=json.loads((ROOT/'tools/game_build_manifest.json').read_text());report=c_attribution(manifest,{name:data})
        self.assertEqual(report['c_code_bytes'],0);self.assertEqual(report['c_data_bytes'],256)
        pieces=[p for im in manifest['images'] for p in im['pieces'] if manifest['assemblies'][p['assembly']]['source']==name]
        self.assertEqual(len(pieces),4);self.assertTrue(all((p['start'],p['size'])==(0,64) for p in pieces))

if __name__=='__main__':unittest.main()
