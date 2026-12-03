import copy
from dataclasses import replace
import hashlib,json,sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS,c_byte_kinds,c_attribution,validate_inline_assembly,CALLBACK_INLINE_PRAGMA
from omf_leaf import CALLBACK_STORE_PUBLICS,CALLBACK_STORE_TEMPLATE,callback_store_record_shape,extract_leaf,VOICE_CALLBACK_WRAPPER_BINDINGS,VOICE_INSTALLER_BINDINGS
from qualify_c import callback_setter_context,qualify_callback_setter,qualify
from verify import ENGINE_HELPER_LAYOUTS
CALLER_BINDINGS={**VOICE_INSTALLER_BINDINGS,**VOICE_CALLBACK_WRAPPER_BINDINGS}
SOURCES=('src/game/set_voice_callback.asm','src/game/set_voice_callback_alternate.asm')
def module(shape):
    out=bytearray()
    for tag,data in shape:
        record=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data
        out.extend(record+bytes([-sum(record)&255]))
    return bytes(out)
class CallbackStoreTests(unittest.TestCase):
    def test_complete_objects_and_every_record_byte(self):
        for public in CALLBACK_STORE_PUBLICS:
            shape=callback_store_record_shape(public)
            self.assertEqual(extract_leaf(module(shape),public),CALLBACK_STORE_TEMPLATE)
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                    if i==4 and 2<=j<6:self.assertEqual(extract_leaf(module(bad),public),CALLBACK_STORE_TEMPLATE)
                    else:
                        with self.subTest(public=public,record=i,byte=j),self.assertRaises(ValueError):extract_leaf(module(bad),public)
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_leaf(module(bad),public)
            for bad in (module(shape)+b'\0',module(shape)[:-1]):
                with self.assertRaises(ValueError):extract_leaf(bad,public)
            other=CALLBACK_STORE_PUBLICS[1-CALLBACK_STORE_PUBLICS.index(public)]
            with self.assertRaises(ValueError):extract_leaf(module(shape),other)
    def test_only_observed_inline_ranges_and_source(self):
        for source in SOURCES:
            entry=REPLACEMENTS[source];data=Path(entry['source']).read_bytes();validate_inline_assembly(entry,data)
            kinds=c_byte_kinds(entry);self.assertEqual((kinds.count(1),kinds.count(2),kinds.count(3)),(33,0,7))
            self.assertEqual(kinds[15:22],bytes([3])*7)
            for key,value in [('inline_ranges',[]),('inline_ranges',[[15,6]]),('inline_ranges',[[14,8]]),('inline_ranges',[[15.0,7]]),('inline_ranges',[[15,7],[15,7]]),('size',39),('profile','watcom-9.5b-frame'),('data_ranges',[[15,7]]),('entry_offset',1),('kind','data'),('symbol','other_'),('sha256','0'*64)]:
                with self.subTest(key=key,value=value),self.assertRaises(ValueError):c_byte_kinds(dict(entry,**{key:value}))
            for bad in (data.replace(b'"cli"',b'"sti"'),data.replace(CALLBACK_INLINE_PRAGMA.encode(),b''),data+b'\n#pragma aux another = "cli"\n',data+b'\nvoid bad(void){__asm cli;}\n'):
                with self.assertRaises(ValueError):validate_inline_assembly(entry,bad)
            with self.assertRaises(ValueError):validate_inline_assembly(entry,data,[b'#pragma aux another = "cli"'])
        old=REPLACEMENTS['src/game/runtime_zero_result.asm']
        with self.assertRaises(ValueError):c_byte_kinds(dict(old,inline_ranges=[[0,1]]))
        with self.assertRaises(ValueError):validate_inline_assembly(old,b'#pragma aux unknown = "cli"')
    def test_numeric_and_continued_instruction_pragmas_never_receive_c_credit(self):
        entry=REPLACEMENTS['src/game/runtime_zero_result.asm']
        # These can emit the pinned XOR EAX,EAX without quoted instruction text.
        for body in (b'0x31 0xc0',b'49 192',b'parm [eax] 0x31 0xc0',b'OPCODE'):
            with self.assertRaises(ValueError):validate_inline_assembly(entry,b'#pragma aux payload = '+body+b' value [eax] modify exact [eax]')
        continuation=bytes([92,10])
        for body in (b'"xor eax,eax"',b'0x31 0xc0'):
            with self.assertRaises(ValueError):validate_inline_assembly(entry,b'#pragma aux payload = '+continuation+b' '+body+b' value [eax] modify exact [eax]')
        validate_inline_assembly(entry,b'#pragma aux identity = '+continuation+b' parm [eax] value [eax] modify exact []')
        for source in SOURCES:
            e=REPLACEMENTS[source];data=Path(e['source']).read_bytes()
            with self.assertRaises(ValueError):validate_inline_assembly(e,data+b'\n#pragma aux payload = 0x31 0xc0 value [eax]')

    def test_preprocessing_comments_whitespace_literals_and_macros(self):
        entry=REPLACEMENTS['src/game/runtime_zero_result.asm']
        payload=b'payload = 0x31 0xc0 value [eax] modify exact [eax]'
        prefixes=[b'#pragma/**/aux ',b'#/**/pragma aux ',b'#pragma\vaux ',b'\f#pragma aux ',b'#pragma /*multi\nline*/ aux ',b'%:pragma aux ',b'??=pragma aux ']
        for prefix in prefixes:
            with self.subTest(prefix=prefix),self.assertRaises(ValueError):validate_inline_assembly(entry,prefix+payload)
        # Comment markers inside literals must not hide following directives.
        with self.assertRaises(ValueError):validate_inline_assembly(entry,b'char *s="/*";\n#pragma aux '+payload+b'\nchar *t="*/";')
        for source in (b'#define parm = 0x31 0xc0\n#pragma aux payload parm value [eax]',b'#define BODY aux payload = 0x31 0xc0\n#pragma BODY',b'_Pragma("aux payload = 0x31 0xc0")'):
            with self.assertRaises(ValueError):validate_inline_assembly(entry,source)
        validate_inline_assembly(entry,b'#pragma/**/aux identity = parm [eax] value [eax] modify exact []')
        validate_inline_assembly(entry,b'char *s="/* literal */";\n#pragma aux identity = parm [eax] modify exact []')

    def test_source_eof_cannot_hide_header_instruction_pragma(self):
        entry=REPLACEMENTS['src/game/runtime_zero_result.asm']
        source=b'#include "PAYLOAD.H"\nint zero(void){return payload();}\n//'+bytes([92])
        header=b'#pragma aux payload = 0x31 0xc0 value [eax] modify exact [eax]'
        with self.assertRaises(ValueError):validate_inline_assembly(entry,source,[header])
        validate_inline_assembly(entry,source,[b'#pragma aux payload = value [eax] modify exact []'])

    def test_inline_is_excluded_from_c_credit_and_union_counts_once(self):
        source=SOURCES[0]
        def report(pieces):
            m=dict(assemblies=[dict(source=source)],images=[dict(version='unit',program='test',size=40,sha256='unit',pieces=pieces)])
            return c_attribution(m,{source:CALLBACK_STORE_TEMPLATE})
        pieces=[dict(assembly=0,start=0,offset=0,size=18),dict(assembly=0,start=18,offset=18,size=22)]
        r=report(pieces+pieces)
        self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['inline_assembly_instruction_bytes'],r['c_total_bytes']),(33,0,7,33))
        r=report([dict(assembly=0,start=13,offset=13,size=10)])
        self.assertEqual((r['c_code_bytes'],r['inline_assembly_instruction_bytes']),(3,7))
        m=dict(assemblies=[dict(source=source),dict(source='src/game/runtime_zero_result.asm')],images=[dict(version='unit',program='test',size=40,sha256='unit',pieces=pieces+[dict(assembly=1,start=0,offset=15,size=2)])])
        with self.assertRaises(ValueError):c_attribution(m,{source:CALLBACK_STORE_TEMPLATE,'src/game/runtime_zero_result.asm':b'\x31\xc0\xc3'})
        real=json.loads(Path('tools/game_build_manifest.json').read_text());r=c_attribution(real,{source:CALLBACK_STORE_TEMPLATE for source in SOURCES})
        self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['inline_assembly_instruction_bytes']),(264,0,56))
    def fixture(self):
        # Layout bytes isolate anchors and physical records; this is not native
        # decoding. LE parsing and the complete DATA initializer are stubbed.
        sources=list(SOURCES)+['src/game/voice_support_'+r+'.asm' for r in CALLER_BINDINGS]
        starts={SOURCES[0]:500,SOURCES[1]:1500};starts.update({s:(4084 if i==0 else 8192+i*1024) for i,s in enumerate(sources[2:])})
        blob=bytearray(49152);pages=[[] for _ in range(12)];pins={};assemblies=[];pieces=[]
        for source in sources:
            at=starts[source];code=bytearray(CALLBACK_STORE_TEMPLATE if source in SOURCES else bytes(REPLACEMENTS[source]['size']))
            if source not in SOURCES:
                role=Path(source).stem.removeprefix('voice_support_')
                for b in CALLER_BINDINGS[role]:
                    if b.kind=='abs32':
                        target=8000+b.symbol_addend;code[b.offset:b.offset+4]=target.to_bytes(4,'little');absolute=at+b.offset
                        pages[absolute//4096].append((absolute%4096,2,target,2))
                        if absolute%4096>4092:pages[absolute//4096+1].append((absolute%4096-4096,2,target,2))
                    else:code[b.offset-1:b.offset+4]=b'\xe8'+(starts[b.target_source]-(at+b.offset+4)).to_bytes(4,'little',signed=True)
            blob[at:at+len(code)]=code;pins[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),start=0,size=len(code),offset=at));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);identity=hashlib.sha256(blob).hexdigest();manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',size=len(blob),sha256=identity,pieces=pieces)])
        def call(b=blob,m=manifest,p=pages,a=pins,repin=False,source=SOURCES[0],fragment=CALLBACK_STORE_TEMPLATE,context=True):
            identity=hashlib.sha256(b).hexdigest() if repin else hashlib.sha256(blob).hexdigest()
            if repin:m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            with patch('qualify_c.CALLBACK_SETTER_CODE_ANCHORS',{('unit','test'):a}),patch.dict('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=16384,data_pages=4,final_page_size=4096),p,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32FC':8000}),patch('qualify_c.json.loads',return_value=m):
                if context:return callback_setter_context(b,m,'unit','test')
                row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem)
                return qualify_callback_setter(fragment,row,{},starts[source],'unit','test',b)
        return call,blob,manifest,pages,pins,starts
    def test_complete_native_contexts_and_metadata(self):
        call,blob,m,pages,pins,starts=self.fixture();self.assertEqual(call(),starts)
        for source in SOURCES:call(source=source,context=False)
        for i in range(9):
            for field,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][field]=value
                with self.assertRaises(ValueError):call(m=bad)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][i]))
            with self.assertRaises(ValueError):call(m=bad)
        for at in starts.values():
            bad=bytearray(blob);bad[at]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),repin=True)
        for source in SOURCES:
            entry=REPLACEMENTS[source]
            with patch.dict(entry,inline_ranges=[]),self.assertRaises(ValueError):call(source=source,context=False)
        with self.assertRaises(ValueError):call(fragment=CALLBACK_STORE_TEMPLATE[:-1],context=False)
    def test_caller_words_and_calls_are_independently_checked(self):
        call,blob,m,pages,pins,starts=self.fixture();source='src/game/voice_support_355dc.asm';at=starts[source]
        for site,message in [(10,'word slot'),(15,'canonical setter entry')]:
            bad=bytearray(blob);bad[at+site]^=1;changed=copy.deepcopy(pins);_,size,_=changed[source];changed[source]=(at,size,hashlib.sha256(bad[at:at+size]).hexdigest())
            with self.assertRaisesRegex(ValueError,message):call(b=bytes(bad),a=changed,repin=True)
    def test_physical_records_and_every_intersecting_setter_write(self):
        call,blob,m,pages,pins,starts=self.fixture();self.assertIn((-2,2,8004,2),pages[1])
        for pi,page in enumerate(pages):
            for i,(site,obj,target,width) in enumerate(page):
                for record in ((site,1,target,width),(site,obj,target+1,width),(site,obj,target,4)):
                    bad=copy.deepcopy(pages);bad[pi][i]=record
                    with self.assertRaises(ValueError):call(p=bad)
                bad=copy.deepcopy(pages);bad[pi].pop(i)
                with self.assertRaises(ValueError):call(p=bad)
            if page:
                bad=copy.deepcopy(pages);bad[pi].append(page[0])
                with self.assertRaises(ValueError):call(p=bad)
        for source in SOURCES:
            for at in range(starts[source]-3,starts[source]+40):
                bad=copy.deepcopy(pages);bad[at//4096].append((at%4096,2,100,2))
                with self.assertRaises(ValueError):call(p=bad)
    def test_four_complete_editions_before_reference_io(self):
        for source in SOURCES:
            row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem));cases=[]
            for editions in ([],row['editions'][:-1],[row['editions'][0]]*4):
                bad=copy.deepcopy(row);bad['editions']=editions;cases.append(bad)
            for value in (0,39,40.0):
                bad=copy.deepcopy(row);bad['editions'][0]['size']=value;cases.append(bad)
            bad=copy.deepcopy(row);bad['editions'][0]['calls']={'OTHER':0};cases.append(bad)
            for bad in cases:
                with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[bad]),patch.object(Path,'read_bytes',side_effect=AssertionError('read reached')),self.assertRaisesRegex(ValueError,'four unique complete'):qualify('unused',{source:CALLBACK_STORE_TEMPLATE})
    def test_top_level_all_four_editions_and_inline_receipts(self):
        _,blob,manifest,pages,pins,starts=self.fixture();keys=[('retail-1.00','LAART000.DAT'),('retail-1.00','LTART000.DAT'),('patched-1994-11-04','LAART000.DAT'),('patched-1994-11-04','LTART000.DAT')]
        image=manifest['images'][0];manifest=copy.deepcopy(manifest);manifest['images']=[]
        for v,n in keys:
            im=copy.deepcopy(image);im.update(version=v,program=n);manifest['images'].append(im)
        rows=[]
        for source in SOURCES:
            row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem));row['offset']=starts[source];row['editions']=[dict(version=v,name=n,calls={}) for v,n in keys];rows.append(row)
        with patch('qualify_c.CALLBACK_SETTER_CODE_ANCHORS',{key:pins for key in keys}),patch.dict('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest() for key in keys}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=32768,code_pages=8,data_size=16384,data_pages=4,final_page_size=4096),pages,0)),patch('qualify_c.voice_initializer_targets',return_value={'STATE_32FC':8000}),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4) for key in keys}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch.object(Path,'read_bytes',return_value=blob):
            results=qualify('unused',{source:CALLBACK_STORE_TEMPLATE for source in SOURCES})
        self.assertEqual(len(results),8)
        for r in results:self.assertEqual((r['size'],r['c_instruction_bytes'],r['inline_assembly_instruction_bytes'],r['le_physical_fixup_records']),(40,33,7,0))
if __name__=='__main__':unittest.main()
