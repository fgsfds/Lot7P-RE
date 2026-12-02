import copy,hashlib,json,sys,tempfile,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_attribution
from omf_leaf import FORMAT_PARSER_PUBLICS,FORMAT_PARSER_MODULE_TEMPLATE,format_parser_module_record_shape,extract_leaf
from qualify_c import format_parser_module_context,qualify
from test_c_exit_callback_register import module
NAMES=('src/game/shared_library_2df93.asm','src/game/shared_library_2e08d.asm')

class FormatParserModuleTests(unittest.TestCase):
    def test_complete_procedure_boundaries_and_shared_return(self):
        shape=format_parser_module_record_shape();blob=module(shape)
        parts=[extract_leaf(blob,symbol) for symbol in FORMAT_PARSER_PUBLICS]
        self.assertEqual([len(p) for p in parts],[250,70]);self.assertEqual(b''.join(parts),FORMAT_PARSER_MODULE_TEMPLATE)
        self.assertEqual(parts[0][-3:],bytes.fromhex('5e59c3'))
        self.assertEqual(20+int.from_bytes(parts[0][16:20],'little',signed=True),250)
        self.assertEqual(313+int.from_bytes(FORMAT_PARSER_MODULE_TEMPLATE[312:313],'little',signed=True),249)
        self.assertFalse(any(t in (0x8c,0x9c,0x9d) for t,_ in shape))
        for name,part in zip(NAMES,parts):self.assertEqual(hashlib.sha256(part).hexdigest(),REPLACEMENTS[name]['sha256'])
    def test_reject_every_record_byte_and_boundary(self):
        shape=format_parser_module_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                bad=list(shape);v=bytearray(data);v[j]^=1;bad[i]=(tag,bytes(v))
                for symbol in FORMAT_PARSER_PUBLICS:
                    with self.subTest(record=i,byte=j,public=symbol),self.assertRaises(ValueError):extract_leaf(module(bad),symbol)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_leaf(module(bad),FORMAT_PARSER_PUBLICS[1])
        raw=module(shape)
        for bad in (raw+b'\0',raw[:-1],raw[:-1]+bytes([raw[-1]^1])):
            with self.assertRaises(ValueError):extract_leaf(bad,FORMAT_PARSER_PUBLICS[1])
    def fixture(self):
        raw=bytearray(1024);raw[128:448]=FORMAT_PARSER_MODULE_TEMPLATE;raw=bytes(raw)
        assemblies=[dict(source=name,size=size) for name,size in zip(NAMES,(250,70))]
        image=dict(version='unit',program='test',size=1024,sha256=hashlib.sha256(raw).hexdigest(),pieces=[dict(assembly=0,start=0,size=250,offset=128),dict(assembly=1,start=0,size=70,offset=378)])
        rows=[dict(source=Path(name).stem,size=size,offset=offset,fields=[],editions=[dict(version='unit',name='test',calls=calls)]) for name,size,offset,calls in zip(NAMES,(250,70),(128,378),({'FUNCTION_2E08D':250},{'FUNCTION_2E08C':-1}))]
        return raw,dict(format=1,assemblies=assemblies,images=[image]),rows
    def run_context(self,raw,manifest,rows,pages=None):
        digest=hashlib.sha256(raw).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','test'):digest}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=1024),pages or [[]],0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}):return format_parser_module_context(raw,manifest,'unit','test')
    def test_full_context_rejects_every_module_byte_and_intersecting_write(self):
        raw,m,rows=self.fixture();result=self.run_context(raw,m,rows);self.assertEqual(result['shared_return_offset'],249)
        for i in range(320):
            b=bytearray(raw);b[128+i]^=1;bad=copy.deepcopy(m);bad['images'][0]['sha256']=hashlib.sha256(b).hexdigest()
            with self.subTest(byte=i),self.assertRaises(ValueError):self.run_context(bytes(b),bad,rows)
        for address in range(125,448):
            with self.subTest(address=address),self.assertRaises(ValueError):self.run_context(raw,m,rows,[[(address,2,0,4)]])
    def test_context_rejects_slices_adjacency_layout_and_call_mutations(self):
        raw,m,rows=self.fixture()
        for index in (0,1):
            for key,value in [('offset',129 if index==0 else 379),('size',249 if index==0 else 69),('start',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][index][key]=value
                with self.assertRaises(ValueError):self.run_context(raw,bad,rows)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(dict(bad['images'][0]['pieces'][index]))
            with self.assertRaises(ValueError):self.run_context(raw,bad,rows)
            bad=copy.deepcopy(rows);bad[index]['offset']+=1
            with self.assertRaises(ValueError):self.run_context(raw,m,bad)
            bad=copy.deepcopy(rows);bad[index]['editions'][0]['calls']={}
            with self.assertRaises(ValueError):self.run_context(raw,m,bad)
        bad=copy.deepcopy(m);bad['images'].append(copy.deepcopy(bad['images'][0]))
        with self.assertRaises(ValueError):self.run_context(raw,bad,rows)
    def test_attribution_counts_both_procedures_once(self):
        m=json.loads((ROOT/'tools/game_build_manifest.json').read_text());blob=module(format_parser_module_record_shape());compiled={name:extract_leaf(blob,REPLACEMENTS[name]['symbol']) for name in NAMES}
        report=c_attribution(m,compiled);self.assertEqual(report['c_code_bytes'],1280);self.assertEqual(report['c_data_bytes'],0)
        flags=c_attribution(m,{NAMES[1]:compiled[NAMES[1]]});self.assertEqual(flags['c_code_bytes'],280)

if __name__=='__main__':unittest.main()
