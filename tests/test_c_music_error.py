"""Reject altered music switch objects, table addends and external text roles."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS,c_attribution,c_byte_kinds
from omf_leaf import MUSIC_ERROR_PUBLIC,MUSIC_ERROR_TEMPLATE,MusicErrorFragment,music_error_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import music_error_message_targets,MUSIC_ERROR_TEXT_OFFSETS,MUSIC_ERROR_TEXTS
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
ENTRY=REPLACEMENTS['src/game/music_runtime_error_message.asm'];DECL=ENTRY['mixed32']

class MusicErrorObjectTests(unittest.TestCase):
    def fragment(self):return extract_mixed_leaf(module(music_error_record_shape()),MUSIC_ERROR_PUBLIC,DECL)
    def test_complete_split_object_and_twenty_internal_targets(self):
        shape=music_error_record_shape();self.assertEqual(len(shape),36)
        self.assertEqual([len(d)-5 for t,d in shape if t==0xa1],[156,54,54,25])
        f=self.fragment();self.assertEqual(len(f),277);self.assertEqual(f.data,MUSIC_ERROR_TEMPLATE)
        self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        d={b['define']:3000+index*64 for index,b in enumerate(DECL)};d['CODE_BASE']=500
        bound=f.bind(d)
        for site,delta in f.internal_targets:self.assertEqual(int.from_bytes(bound[site:site+4],'little'),500+delta)
        for b in DECL:self.assertEqual(int.from_bytes(bound[b['offset']:b['offset']+4],'little'),d[b['define']])
        for d in ({},dict(d,CODE_BASE=-1),dict(d,CODE_BASE=2**32-259),dict(d,CODE_BASE=1.0)):
            with self.assertRaises(ValueError):f.bind(d)
        with self.assertRaises(ValueError):f.bind(['-DCODE_BASE=500','-DCODE_BASE=500'])
    def test_every_fixed_record_byte_missing_duplicate_and_trailing(self):
        shape=music_error_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),MUSIC_ERROR_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),MUSIC_ERROR_PUBLIC,DECL)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(raw,MUSIC_ERROR_PUBLIC,DECL)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)
    def test_only_canonical_twenty_externals(self):
        for i in range(20):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','_other'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32')]:
                d=copy.deepcopy(DECL);d[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(d)
        for d in (DECL[:1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(d)
    def test_all_roles_and_text_bytes_with_parent_anchor_primitive_stubbed(self):
        # The existing parent tests and fresh four-image qualification cover
        # full source identity, complete parent placement and loader writes.
        f=self.fragment();row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='music_runtime_error_message')
        blob=bytearray(8192);shared=64
        for off,text in zip(MUSIC_ERROR_TEXT_OFFSETS,MUSIC_ERROR_TEXTS):blob[4096+shared+off:4096+shared+off+len(text)]=text
        layout=SimpleNamespace(code_pages=1,code_size=4096,data_size=4096)
        targets={b['define']:shared+off for b,off in zip(DECL,MUSIC_ERROR_TEXT_OFFSETS)}
        edition=dict(values=targets)
        def call(fragment=f,r=row,e=edition,d=None,b=bytes(blob),l=layout):
            with patch('qualify_c.runtime_error_text_targets',return_value={'UNKNOWN_MUSIC_DEVICE_NAME':shared+3383}),patch('qualify_c.parse',return_value=(l,[],0)):
                return music_error_message_targets(fragment,r,e,500,'unit','test',{'CODE_BASE':500} if d is None else d,b)
        expected,absolute,relative=call();self.assertEqual(len(expected),40);self.assertEqual(len(absolute),40);self.assertEqual(relative,[])
        for site,delta in f.internal_targets:self.assertEqual(expected[site],(1,500+delta,4))
        for binding in DECL:
            wrong=copy.deepcopy(edition);wrong['values'][binding['define']]+=4
            with self.assertRaises(ValueError):call(e=wrong)
        for i in range(len(row['fields'])):
            wrong=copy.deepcopy(row);wrong['fields'][i]['width']=2 if wrong['fields'][i]['width']==4 else 4
            with self.assertRaises(ValueError):call(r=wrong)
        for off,text in zip(MUSIC_ERROR_TEXT_OFFSETS,MUSIC_ERROR_TEXTS):
            for j in range(len(text)):
                wrong=bytearray(blob);wrong[4096+shared+off+j]^=1
                with self.assertRaises(ValueError):call(b=bytes(wrong))
        changed=self.fragment();object.__setattr__(changed,'internal_targets',((0,107),)+changed.internal_targets[1:])
        with self.assertRaises(ValueError):call(fragment=changed)
        with self.assertRaises(ValueError):call(d={'CODE_BASE':501})
        with self.assertRaises(ValueError):call(d={'CODE_BASE':500,'MUSIC_ERROR_DISPATCH':501})
    def test_table_data_and_overlapping_slices_are_counted_once(self):
        labels=c_byte_kinds(ENTRY);self.assertEqual(labels.count(1),201);self.assertEqual(labels.count(2),76)
        source='src/game/music_runtime_error_message.asm'
        pieces=[dict(assembly=0,start=0,size=100,offset=0),dict(assembly=0,start=76,size=201,offset=76)]
        manifest=dict(assemblies=[dict(source=source)],images=[dict(version='unit',program='test',size=277,sha256='unit',pieces=pieces)])
        r=c_attribution(manifest,{source:self.fragment()})
        self.assertEqual((r['c_code_bytes'],r['c_data_bytes'],r['c_total_bytes']),(201,76,277))
