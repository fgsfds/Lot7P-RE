import copy,hashlib,json,sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS,c_byte_kinds,c_attribution,validate_inline_assembly,CALLBACK_INLINE_PRAGMA
from omf_leaf import PORT_READER_TEMPLATES,port_reader_record_shape,extract_leaf
from qualify_c import port_reader_context,qualify_port_reader,qualify
from verify import ENGINE_HELPER_LAYOUTS
SOURCES=('src/game/read_port_byte.asm','src/game/voice_support_35c58.asm')
def fragment(source):return PORT_READER_TEMPLATES[REPLACEMENTS[source]['symbol']]
def module(shape):
    out=bytearray()
    for tag,data in shape:
        record=bytes([tag])+(len(data)+1).to_bytes(2,'little')+data;out.extend(record+bytes([-sum(record)&255]))
    return bytes(out)
class PortReaderTests(unittest.TestCase):
    def test_complete_objects_every_record_and_unplaced_bytes(self):
        for source in SOURCES:
            e=REPLACEMENTS[source];public=e['symbol'];shape=port_reader_record_shape(public)
            self.assertEqual(extract_leaf(module(shape),public),fragment(source))
            self.assertEqual(len(fragment(source)),e['size'])
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    raw=bytearray(data);raw[j]^=1;bad=list(shape);bad[i]=(tag,bytes(raw))
                    if i==4 and 2<=j<6:self.assertEqual(extract_leaf(module(bad),public),fragment(source))
                    else:
                        with self.subTest(public=public,record=i,byte=j),self.assertRaises(ValueError):extract_leaf(module(bad),public)
                for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_leaf(module(bad),public)
            for bad in (module(shape)+b'\0',module(shape)[:-1]):
                with self.assertRaises(ValueError):extract_leaf(bad,public)
            other=REPLACEMENTS[SOURCES[1-SOURCES.index(source)]]['symbol']
            with self.assertRaises(ValueError):extract_leaf(module(shape),other)
    def test_manifest_alias_canonicalization_is_complete_unique_and_idempotent(self):
        from record_game_build_manifest import canonicalize_port_reader_aliases
        legacy='src/game/read_port.asm';canonical=SOURCES[0]
        def fixture():return dict(assemblies=[dict(source=legacy,size=8),dict(source=canonical,size=8)],images=[dict(pieces=[dict(assembly=0,start=0,size=8,offset=100),dict(assembly=1,start=0,size=8,offset=100)])])
        m=fixture();self.assertEqual(canonicalize_port_reader_aliases(m),1);self.assertEqual(canonicalize_port_reader_aliases(m),0)
        self.assertEqual(m['images'][0]['pieces'],[dict(assembly=1,start=0,size=8,offset=100)])
        for key,value in [('start',1),('size',7),('offset',101)]:
            bad=fixture();bad['images'][0]['pieces'][1][key]=value
            with self.assertRaises(ValueError):canonicalize_port_reader_aliases(bad)
        bad=fixture();bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][1]))
        with self.assertRaises(ValueError):canonicalize_port_reader_aliases(bad)
        bad=fixture();bad['images'][0]['pieces'][0]['size']=7
        with self.assertRaises(ValueError):canonicalize_port_reader_aliases(bad)
        real=json.loads(Path('tools/game_build_manifest.json').read_text())
        self.assertEqual(canonicalize_port_reader_aliases(real),0)
        for image in real['images']:
            self.assertFalse(any(real['assemblies'][p['assembly']]['source']==legacy for p in image['pieces']))

    def test_exact_source_form_and_inline_ranges(self):
        for source in SOURCES:
            e=REPLACEMENTS[source];data=Path(e['source']).read_bytes();validate_inline_assembly(e,data);kinds=c_byte_kinds(e)
            self.assertEqual((kinds.count(1),kinds.count(2),kinds.count(3)),(5,0,e['size']-5))
            for key,value in [('inline_ranges',[]),('inline_ranges',[[3,1]]),('inline_ranges',[[3.0,e['size']-5]]),('inline_ranges',[[2,e['size']-5]]),('profile','watcom-9.5b-frame'),('data_ranges',[[0,1]]),('size',e['size']-1),('symbol','other_'),('headers',['other.h'])]:
                with self.subTest(key=key,value=value),self.assertRaises(ValueError):c_byte_kinds(dict(e,**{key:value}))
            for bad in (data.replace(b'"sub eax,eax"',b'"xor eax,eax"'),data.replace(b'"in ',b'"out '),data+b'\n'+CALLBACK_INLINE_PRAGMA.encode(),data+b'\n#pragma aux payload = 0x31 0xc0'):
                with self.assertRaises(ValueError):validate_inline_assembly(e,bad)
    def test_only_compiler_bytes_earn_c_credit_and_joins_count_once(self):
        for source in SOURCES:
            size=len(fragment(source));pieces=[dict(assembly=0,start=0,offset=0,size=4),dict(assembly=0,start=4,offset=4,size=size-4)]
            m=dict(assemblies=[dict(source=source)],images=[dict(version='unit',program='test',size=size,sha256='unit',pieces=pieces+pieces)])
            r=c_attribution(m,{source:fragment(source)})
            self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['inline_assembly_instruction_bytes'],r['c_total_bytes']),(5,0,size-5,5))
        m=json.loads(Path('tools/game_build_manifest.json').read_text());r=c_attribution(m,{s:fragment(s) for s in SOURCES})
        self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['inline_assembly_instruction_bytes']),(40,0,28))
        self.assertEqual(c_attribution(m,{})['inline_assembly_instruction_bytes'],0)
    def fixture(self):
        # Synthetic CODE placements isolate validation, including a boundary-
        # crossing body. Only LE parsing and native identity/pins are stubbed.
        starts={SOURCES[0]:4093,SOURCES[1]:5000};pins={};blob=bytearray(8192);assemblies=[];pieces=[]
        for source,at in starts.items():
            code=fragment(source);blob[at:at+len(code)]=code;pins[source]=(at,len(code),hashlib.sha256(code).hexdigest())
            pieces.append(dict(assembly=len(assemblies),start=0,size=len(code),offset=at));assemblies.append(dict(source=source,size=len(code)))
        blob=bytes(blob);identity=hashlib.sha256(blob).hexdigest();manifest=dict(format=1,assemblies=assemblies,images=[dict(version='unit',program='test',size=len(blob),sha256=identity,pieces=pieces)])
        def call(b=blob,m=manifest,p=([],[]),a=pins,repin=False,source=SOURCES[0],f=None,context=True,start=None):
            identity=hashlib.sha256(b).hexdigest() if repin else hashlib.sha256(blob).hexdigest()
            if repin:m=copy.deepcopy(m);m['images'][0]['sha256']=identity
            with patch('qualify_c.PORT_READER_CODE_ANCHORS',{('unit','test'):a}),patch.dict('qualify_c.TARGETS',{('unit','test'):identity}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=8192),p,0)),patch('qualify_c.json.loads',return_value=m):
                if context:return port_reader_context(b,m,'unit','test')
                row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem)
                return qualify_port_reader(fragment(source) if f is None else f,row,{},starts[source] if start is None else start,'unit','test',b)
        return call,blob,manifest,pins,starts
    def test_complete_contexts_identity_and_unsliced_placements(self):
        call,blob,m,pins,starts=self.fixture();self.assertEqual(call(),starts)
        for source in SOURCES:call(source=source,context=False)
        for i in range(2):
            for key,value in [('start',1),('size',1),('offset',1)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):call(m=bad)
            bad=copy.deepcopy(m);bad['images'][0]['pieces'].append(copy.deepcopy(bad['images'][0]['pieces'][i]))
            with self.assertRaises(ValueError):call(m=bad)
        for source,at in starts.items():
            bad=bytearray(blob);bad[at]^=1
            with self.assertRaises(ValueError):call(b=bytes(bad),repin=True)
        bad=copy.deepcopy(m);bad['images'].append(copy.deepcopy(bad['images'][0]))
        with self.assertRaises(ValueError):call(m=bad)
    def test_all_intersecting_loader_writes_are_rejected(self):
        call,blob,m,pins,starts=self.fixture()
        for source,at in starts.items():
            for address in range(at-3,at+len(fragment(source))):
                for obj,width in ((1,4),(2,2)):
                    pages=[[],[]];pages[address//4096].append((address%4096,obj,0,width))
                    if address%4096>4092:pages[address//4096+1].append((address%4096-4096,obj,0,width))
                    with self.subTest(source=source,address=address),self.assertRaises(ValueError):call(p=pages)
        self.assertEqual(call(p=[[(100,2,0,2)],[]]),starts)
    def test_edition_guard_precedes_reading_and_zero_size_skip(self):
        for source in SOURCES:
            row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem));cases=[]
            for editions in ([],row['editions'][:-1],[row['editions'][0]]*4):
                bad=copy.deepcopy(row);bad['editions']=editions;cases.append(bad)
            for value in (0,row['size']-1,float(row['size'])):
                bad=copy.deepcopy(row);bad['editions'][0]['size']=value;cases.append(bad)
            bad=copy.deepcopy(row);bad['editions'][0]['calls']={'OTHER':0};cases.append(bad)
            for bad in cases:
                with patch('qualify_c.ENGINE_HELPER_LAYOUTS',[bad]),patch.object(Path,'read_bytes',side_effect=AssertionError('read reached')),self.assertRaisesRegex(ValueError,'four unique complete'):qualify('unused',{source:fragment(source)})
    def test_entry_attribution_and_whole_fragment_cannot_drift(self):
        call,blob,m,pins,starts=self.fixture()
        for source in SOURCES:
            with patch.dict(REPLACEMENTS[source],inline_ranges=[]),self.assertRaises(ValueError):call(source=source,context=False)
            with self.assertRaises(ValueError):call(source=source,f=fragment(source)[:-1],context=False)
            with self.assertRaises(ValueError):call(source=source,start=starts[source]+1,context=False)
    def test_top_level_four_editions_and_explicit_inline_receipts(self):
        _,blob,manifest,pins,starts=self.fixture();keys=[('retail-1.00','LAART000.DAT'),('retail-1.00','LTART000.DAT'),('patched-1994-11-04','LAART000.DAT'),('patched-1994-11-04','LTART000.DAT')]
        image=manifest['images'][0];manifest=copy.deepcopy(manifest);manifest['images']=[]
        for v,n in keys:
            im=copy.deepcopy(image);im.update(version=v,program=n);manifest['images'].append(im)
        rows=[]
        for source in SOURCES:
            row=copy.deepcopy(next(r for r in ENGINE_HELPER_LAYOUTS if r['source']==Path(source).stem));row['offset']=starts[source];row['editions']=[dict(version=v,name=n,calls={}) for v,n in keys];rows.append(row)
        with patch('qualify_c.PORT_READER_CODE_ANCHORS',{key:pins for key in keys}),patch.dict('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest() for key in keys}),patch('qualify_c.parse',return_value=(SimpleNamespace(code_size=8192),[[],[]],0)),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4) for key in keys}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch.object(Path,'read_bytes',return_value=blob):
            results=qualify('unused',{source:fragment(source) for source in SOURCES})
        self.assertEqual(len(results),8)
        for r in results:self.assertEqual((r['c_instruction_bytes'],r['inline_assembly_instruction_bytes'],r['le_physical_fixup_records']),(5,r['size']-5,0))
if __name__=='__main__':unittest.main()
