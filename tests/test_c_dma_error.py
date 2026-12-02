"""Challenge the complete switch object, CODE/DATA roles and embedded constants."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_attribution,c_byte_kinds
from omf_leaf import DMA_ERROR_PUBLIC,DMA_ERROR_TEMPLATE,DmaErrorFragment,dma_error_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import dma_error_message_targets
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/dma_error_message.asm'];DECL=ENTRY['mixed32']

class DmaErrorObjectTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(dma_error_record_shape()),DMA_ERROR_PUBLIC,DECL)
    def test_complete_object_and_all_internal_targets(self):
        shape=dma_error_record_shape();self.assertEqual(len(shape),27)
        self.assertEqual([len(d)-5 for t,d in shape if t==0xa1],[79])
        f=self.fragment();self.assertIsInstance(f,DmaErrorFragment);self.assertEqual(len(f),76)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        d={b['define']:700+index*40 for index,b in enumerate(DECL)};d['CODE_BASE']=500
        bound=f.bind(d)
        for site,delta in f.internal_targets:self.assertEqual(int.from_bytes(bound[site:site+4],'little'),500+delta)
        for b in DECL:self.assertEqual(int.from_bytes(bound[b['offset']:b['offset']+4],'little'),d[b['define']])
        for d in ({},dict(d,CODE_BASE=-1),dict(d,CODE_BASE=2**32-61),dict(d,CODE_BASE=1.0)):
            with self.assertRaises(ValueError):f.bind(d)
        with self.assertRaises(ValueError):f.bind(['-DCODE_BASE=500','-DCODE_BASE=500'])
    def test_every_fixed_object_byte_missing_duplicate_and_trailing(self):
        shape=dma_error_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),DMA_ERROR_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),DMA_ERROR_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,DMA_ERROR_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)
    def test_only_canonical_external_declarations(self):
        for i in range(5):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','_other'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32')]:
                d=copy.deepcopy(DECL);d[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(d)
        for d in (DECL[:1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(d)
    def test_complete_role_checks_with_parent_anchor_primitives_stubbed(self):
        # Parent bytes/unique placement/loader writes are covered by their own
        # tests and fresh real-image qualification. This fixture isolates roles.
        f=self.fragment();row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='dma_error_message')
        blob=bytearray(8192);shared=64
        for off,text in zip((2416,2432,2464,2492),(b'DMA channel ok.\0',b'DMA channel out of valid range.\0',b'Unsupported DMA channel.\0',b'Unknown DMA error code.\0')):blob[4096+shared+off:4096+shared+off+len(text)]=text
        layout=SimpleNamespace(code_pages=1,code_size=4096)
        manifest=dict(assemblies=[dict(source='src/game/shared_data.asm')],images=[dict(version='unit',program='test',pieces=[dict(assembly=0,offset=4096+shared)])])
        targets=dict(DMA_ERROR=184,DMA_OK_MESSAGE=shared+2416,DMA_INVALID_CHANNEL_MESSAGE=shared+2432,DMA_RESERVED_CHANNEL_MESSAGE=shared+2464,DMA_UNKNOWN_ERROR_MESSAGE=shared+2492)
        edition=dict(values=targets)
        def call(fragment=f,r=row,e=edition,d=None,b=bytes(blob)):
            with patch('qualify_c.dma_validator_targets',return_value={'DMA_ERROR':184}),patch('qualify_c.runtime_error_text_targets',return_value={}),patch('qualify_c.json.loads',return_value=manifest),patch('qualify_c.parse',return_value=(layout,[],0)):
                return dma_error_message_targets(fragment,r,e,500,'unit','test',{'CODE_BASE':500} if d is None else d,b)
        expected,absolute,relative=call();self.assertEqual(len(expected),11);self.assertEqual(len(absolute),11);self.assertEqual(relative,[])
        for site,delta in f.internal_targets:self.assertEqual(expected[site],(1,500+delta,4))
        for b in DECL:self.assertEqual(expected[b['offset']],(2,targets[b['define']],2))
        for key in targets:
            bad=dict(targets);bad[key]+=1
            with self.assertRaises(ValueError):call(e=dict(values=bad))
        for i in range(len(row['fields'])):
            bad=copy.deepcopy(row);bad['fields'][i]['width']=2 if bad['fields'][i]['width']==4 else 4
            with self.assertRaises(ValueError):call(r=bad)
        with self.assertRaises(ValueError):call(d={'CODE_BASE':501})
        with self.assertRaises(ValueError):call(d={'CODE_BASE':500,'DMA_ERROR_DISPATCH':501})
        bad=bytearray(blob);bad[4096+shared+2416]^=1
        with self.assertRaises(ValueError):call(b=bytes(bad))
        bad=copy.copy(f);object.__setattr__(bad,'internal_targets',((0,31),)+f.internal_targets[1:])
        with self.assertRaises(ValueError):call(fragment=bad)

class CConstantAttributionTests(unittest.TestCase):
    def test_code_table_counts_as_data_including_sliced_and_duplicate_placements(self):
        labels=c_byte_kinds(ENTRY);self.assertEqual(labels.count(1),60);self.assertEqual(labels.count(2),16)
        source='src/game/dma_error_message.asm'
        pieces=[dict(assembly=0,start=0,size=20,offset=10),dict(assembly=0,start=20,size=56,offset=30)]
        manifest=dict(assemblies=[dict(source=source)],images=[dict(version='unit',program='test',size=100,sha256='unit',pieces=pieces+pieces)])
        r=c_attribution(manifest,{source:self.fragment()})
        self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['c_total_bytes']),(60,16,76))
        self.assertEqual(c_attribution(manifest,{})['c_total_bytes'],0)
    def fragment(self):return extract_mixed_leaf(module(dma_error_record_shape()),DMA_ERROR_PUBLIC,DECL)
    def test_invalid_constant_ranges_rejected(self):
        for ranges in (None,[[0,0]],[[-1,1]],[[0,77]],[[0,10],[9,2]],[[1,2],[0,1]],[[0,1.0]],[[False,1]],[[0]]):
            with self.assertRaises(ValueError):c_byte_kinds(dict(ENTRY,data_ranges=ranges))
        with self.assertRaises(ValueError):c_byte_kinds(dict(ENTRY,kind='data'))
    def test_overlapping_slices_preserve_embedded_constant_attribution(self):
        source='src/game/dma_error_message.asm'
        manifest=dict(assemblies=[dict(source=source)],images=[dict(version='unit',program='test',size=68,sha256='unit',pieces=[dict(assembly=0,start=8,size=68,offset=0),dict(assembly=0,start=16,size=60,offset=8)])])
        result=c_attribution(manifest,{source:self.fragment()})
        self.assertEqual((result['c_code_bytes'],result['c_data_bytes'],result['c_total_bytes']),(60,8,68))
