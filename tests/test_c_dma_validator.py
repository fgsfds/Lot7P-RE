"""Pin complete DMA validator objects and independent CODE/DATA placement."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,struct,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import DMA_VALIDATE_PUBLIC,DMA_VALIDATE_TEMPLATE,dma_validate_record_shape,extract_mixed_leaf,mixed32_bindings
from qualify_c import mixed_leaf_targets,dma_validator_targets
from test_c_note_field import module
from verify import ENGINE_HELPER_LAYOUTS
DECL=REPLACEMENTS['src/game/dma_validate_channel.asm']['mixed32']
class DmaValidatorObjectTests(unittest.TestCase):
    def test_complete_module_and_two_distinct_physical_targets(self):
        shape=dma_validate_record_shape();self.assertEqual(len(shape),27)
        self.assertEqual([len(d)-5 for t,d in shape if t==0xa1],[59])
        f=extract_mixed_leaf(module(shape),DMA_VALIDATE_PUBLIC,DECL)
        self.assertEqual(len(f),56);self.assertEqual(f.data,DMA_VALIDATE_TEMPLATE)
        raw=f.bind({'DMA_CHANNELS':168,'DMA_ERROR':700})
        self.assertEqual(int.from_bytes(raw[27:31],'little'),168)
        self.assertEqual(int.from_bytes(raw[46:50],'little'),700)
        with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',DECL)
    def test_every_fixed_record_byte_missing_duplicate_and_trailing(self):
        shape=dma_validate_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),DMA_VALIDATE_PUBLIC,DECL)
            for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),DMA_VALIDATE_PUBLIC,DECL)
        for b in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_mixed_leaf(b,DMA_VALIDATE_PUBLIC,DECL)
    def test_only_canonical_declarations_accepted(self):
        for i in range(2):
            for key,value in [('offset',DECL[i]['offset']+1),('offset',float(DECL[i]['offset'])),('symbol','_other'),('define','OTHER'),('target_source','src/game/other.asm'),('kind','rel32')]:
                d=copy.deepcopy(DECL);d[i][key]=value
                with self.assertRaises(ValueError):mixed32_bindings(d)
        for d in (DECL[:1],DECL*2):
            with self.assertRaises(ValueError):mixed32_bindings(d)
    def test_code_table_and_data_error_record_roles(self):
        f=extract_mixed_leaf(module(dma_validate_record_shape()),DMA_VALIDATE_PUBLIC,DECL)
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='dma_validate_channel')
        targets={'DMA_CHANNELS':168,'DMA_ERROR':700}
        with patch('qualify_c.dma_validator_targets',return_value=targets):
            out=mixed_leaf_targets(f,row,{'values':targets},None,500,'unit','test',dict(targets),b'')
            self.assertEqual(out[0],{27:(1,168,4),46:(2,700,2)});self.assertFalse(out[2])
            for key in targets:
                wrong=dict(targets);wrong[key]+=4
                with self.assertRaises(ValueError):mixed_leaf_targets(f,row,{'values':wrong},None,500,'unit','test',wrong,b'')

def fixture():
    records=[(1,0,10,11,12,135,0,1),(1,0,10,11,12,131,2,3),(0,0,10,11,12,129,4,5),(1,0,10,11,12,130,6,7),(0,1,212,214,216,143,192,194),(1,1,212,214,216,139,196,198),(1,1,212,214,216,137,200,202),(1,1,212,214,216,138,204,206)]
    table=b''.join(struct.pack('<8I',*r) for r in records)
    assert hashlib.sha256(table).hexdigest()=='e0831cc677e720e64523893974b6c63d036b186bfe403464bd2d7aba932916a2'
    b=bytearray(8192);b[64:320]=table
    parent=bytearray(2372);parent[:7]=b'DMATEST';b[4160:6532]=parent
    m=dict(assemblies=[dict(source='src/game/dma_channel_descriptors.asm',size=256),dict(source='src/game/runtime_file_and_opl_data.asm',size=2372)],images=[dict(version='unit',program='test',pieces=[dict(assembly=0,start=0,size=256,offset=64),dict(assembly=1,start=0,size=2372,offset=4160)])])
    l=SimpleNamespace(code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=8192)
    return bytes(b),l,[[],[],[]],m,(64,2372,hashlib.sha256(parent).hexdigest())
class DmaValidatorPlacementTests(unittest.TestCase):
    def call(self,b,l,p,m,a):
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.DMA_ERROR_DATA_ANCHORS',{('unit','test'):a}):
            return dma_validator_targets(b,m,'unit','test')
    def test_all_anchor_bytes_bounds_and_unique_unsliced_placements(self):
        b,l,p,m,a=fixture();self.assertEqual(self.call(b,l,p,m,a),{'DMA_CHANNELS':64,'DMA_ERROR':184})
        for start,size in [(64,256),(4160,2372)]:
            for i in range(size):
                raw=bytearray(b);raw[start+i]^=1
                with self.subTest(start=start,byte=i),self.assertRaises(ValueError):self.call(bytes(raw),l,p,m,a)
        for i in range(2):
            for key,value in [('start',1),('size',1),('offset',m['images'][0]['pieces'][i]['offset']+4)]:
                bad=copy.deepcopy(m);bad['images'][0]['pieces'][i][key]=value
                with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):self.call(b,l,p,bad,a)
        bad=copy.copy(l);bad.code_size=100
        with self.assertRaises(ValueError):self.call(b,bad,p,m,a)
        bad=copy.copy(l);bad.data_size=100
        with self.assertRaises(ValueError):self.call(b,bad,p,m,a)
    def test_every_intersecting_table_and_error_loader_write_rejected(self):
        b,l,p,m,a=fixture()
        for start,size in [(64,256),(4096+184,4)]:
            for address in range(start-3,start+size):
                pages=copy.deepcopy(p);pages[address//4096].append((address%4096,1,0,4))
                with self.assertRaises(ValueError):self.call(b,l,pages,m,a)
