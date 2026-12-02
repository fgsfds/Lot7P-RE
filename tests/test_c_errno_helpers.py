"""Pin both errno helper modules and the independent startup/BSS identity."""
import copy,hashlib,sys,unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (ERRNO_ADDRESS_PUBLIC,ERRNO_ADDRESS_TEMPLATE,ERRNO_INVALID_PUBLIC,ERRNO_INVALID_TEMPLATE,
    errno_address_record_shape,errno_invalid_record_shape,extract_absolute_leaf,extract_relocatable_leaf)
from qualify_c import runtime_errno_target,absolute_leaf_targets
from verify import ENGINE_HELPER_LAYOUTS
from test_c_note_field import module
GET=REPLACEMENTS['src/game/errno_address.asm'];BAD=REPLACEMENTS['src/game/invalid_argument_error.asm']

class ErrnoObjectTests(unittest.TestCase):
    def test_complete_modules_bind_exact_operands(self):
        a=extract_absolute_leaf(module(errno_address_record_shape()),ERRNO_ADDRESS_PUBLIC,GET['abs32'])
        b=extract_relocatable_leaf(module(errno_invalid_record_shape()),ERRNO_INVALID_PUBLIC,BAD['rel32'])
        self.assertEqual(a.data,ERRNO_ADDRESS_TEMPLATE);self.assertEqual(len(a),6)
        self.assertEqual(b.data,ERRNO_INVALID_TEMPLATE);self.assertEqual(len(b),17)
        self.assertEqual(a.bind({'ERRNO_VALUE':91880}),b'\xb8'+(91880).to_bytes(4,'little')+b'\xc3')
        self.assertEqual(int.from_bytes(b.bind({'ERRNO_ADDRESS':-100})[1:5],'little',signed=True),-105)
    def test_every_fixed_record_byte_membership_and_trailing_data(self):
        cases=[(errno_address_record_shape(),extract_absolute_leaf,ERRNO_ADDRESS_PUBLIC,GET['abs32']),
               (errno_invalid_record_shape(),extract_relocatable_leaf,ERRNO_INVALID_PUBLIC,BAD['rel32'])]
        for shape,extract,symbol,decl in cases:
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    if tag==0x88 and data[:2]==b'\x80\xe9' and len(data)>2 and 2<=j<6:continue
                    raw=bytearray(data);raw[j]^=1;changed=list(shape);changed[i]=(tag,bytes(raw))
                    with self.subTest(symbol=symbol,record=i,byte=j),self.assertRaises(ValueError):extract(module(changed),symbol,decl)
                for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract(module(changed),symbol,decl)
            for raw in (module(shape)+b'\0',module(shape)[:-1]):
                with self.assertRaises(ValueError):extract(raw,symbol,decl)
    def test_canonical_symbols_and_declarations(self):
        for shape,extract,symbol,decl in [(errno_address_record_shape(),extract_absolute_leaf,ERRNO_ADDRESS_PUBLIC,GET['abs32']),(errno_invalid_record_shape(),extract_relocatable_leaf,ERRNO_INVALID_PUBLIC,BAD['rel32'])]:
            with self.assertRaises(ValueError):extract(module(shape),'other_',decl)
            for key,value in [('offset',2),('offset',1.0),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=copy.deepcopy(decl);bad[0][key]=value
                with self.assertRaises(ValueError):extract(module(shape),symbol,bad)
    def test_getter_requires_data_word_role(self):
        f=extract_absolute_leaf(module(errno_address_record_shape()),ERRNO_ADDRESS_PUBLIC,GET['abs32'])
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='errno_address');edition=dict(values={'ERRNO_VALUE':91880})
        with patch('qualify_c.runtime_errno_target',return_value=91880):
            e,a=absolute_leaf_targets(f,row,edition,None,500,'unit','test',{},b'')
            self.assertEqual(e,{1:(2,91880,4)});self.assertEqual(a[0]['target_source'],'src/game/runtime_entry.asm')
            for key,value in [('target',1),('width',2),('delta',1),('sites',[2])]:
                bad=copy.deepcopy(row);bad['fields'][0][key]=value
                with self.assertRaises(ValueError):absolute_leaf_targets(f,bad,edition,None,500,'unit','test',{},b'')
            with self.assertRaises(ValueError):absolute_leaf_targets(f,row,{'values':{'ERRNO_VALUE':91884}},None,500,'unit','test',{},b'')

def fixture():
    raw=bytearray(721);raw[:8]=b'ERRNOTST';raw[494]=0xb9;raw[499]=0xbf
    raw[495:499]=(131072).to_bytes(4,'little');raw[500:504]=(4096).to_bytes(4,'little')
    raw[504:522]=bytes.fromhex('2bcf8ad1c1e9022bc0f3ab8aca80e103f3aa')
    b=bytearray(8192);b[64:785]=raw
    l=SimpleNamespace(entry=64,code_size=4096,code_pages=1,data_pages=1,final_page_size=4096,data_size=135168)
    p=[[] for _ in range(35)];p[0]=[(559,2,131072,4),(564,2,4096,2)]
    m=dict(format=1,assemblies=[dict(source='src/game/runtime_entry.asm',size=721)],images=[dict(version='unit',program='test',size=8192,sha256=hashlib.sha256(b).hexdigest(),pieces=[dict(assembly=0,start=0,size=721,offset=64)])])
    return bytes(b),l,p,m,hashlib.sha256(raw).hexdigest()

class ErrnoAnchorTests(unittest.TestCase):
    def call(self,b,l,p,m,sha):
        m=copy.deepcopy(m);m['images'][0]['sha256']=hashlib.sha256(b).hexdigest()
        with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(b).hexdigest()}),patch('qualify_c.ERRNO_RUNTIME_ANCHORS',{('unit','test'):sha}),patch('qualify_c.parse',return_value=(l,p,0)):
            return runtime_errno_target(b,m,'unit','test')
    def test_all_startup_bytes_and_unique_unsliced_entry(self):
        b,l,p,m,sha=fixture();self.assertEqual(self.call(b,l,p,m,sha),91880)
        for i in range(721):
            bad=bytearray(b);bad[64+i]^=1
            with self.subTest(byte=i),self.assertRaises(ValueError):self.call(bytes(bad),l,p,m,sha)
        for key,value in [('start',1),('size',720),('offset',65)]:
            bad=copy.deepcopy(m);bad['images'][0]['pieces'][0][key]=value
            with self.assertRaises(ValueError):self.call(b,l,p,bad,sha)
        bad=copy.deepcopy(m);bad['images'][0]['pieces']*=2
        with self.assertRaises(ValueError):self.call(b,l,p,bad,sha)
    def test_constructor_le_roles_missing_duplicates_and_intersections(self):
        b,l,p,m,sha=fixture()
        for i in range(2):
            for column in range(1,4):
                bad=copy.deepcopy(p);r=list(bad[0][i]);r[column]+=1;bad[0][i]=tuple(r)
                with self.assertRaises(ValueError):self.call(b,l,bad,m,sha)
            bad=copy.deepcopy(p);bad[0].append(bad[0][i])
            with self.assertRaises(ValueError):self.call(b,l,bad,m,sha)
            bad=copy.deepcopy(p);bad[0].pop(i)
            with self.assertRaises(ValueError):self.call(b,l,bad,m,sha)
        for address in (555,558,562,568,584):
            bad=copy.deepcopy(p);bad[0].append((address,2,0,4))
            with self.assertRaises(ValueError):self.call(b,l,bad,m,sha)
    def test_every_intersecting_bss_word_write_rejected(self):
        b,l,p,m,sha=fixture();slot=4096+91880
        for address in range(slot-3,slot+4):
            bad=copy.deepcopy(p);bad[address//4096].append((address%4096,2,0,4))
            with self.assertRaises(ValueError):self.call(b,l,bad,m,sha)
    def test_bss_and_code_extent_failures(self):
        b,l,p,m,sha=fixture()
        for key,value in [('code_size',784),('entry',65),('data_size',131071),('data_pages',0),('final_page_size',0),('final_page_size',4097)]:
            bad=copy.copy(l);setattr(bad,key,value)
            with self.assertRaises(ValueError):self.call(b,bad,p,m,sha)
        # Let the independent test anchor accept changed constructor fields,
        # retaining the real LE relationships, to isolate BSS-domain guards.
        for end,begin in ((131073,4096),(39188,4096),(131072,91884),(131072,4095)):
            raw=bytearray(b);raw[559:563]=end.to_bytes(4,'little');raw[564:568]=begin.to_bytes(4,'little')
            pages=copy.deepcopy(p);pages[0]=[(559,2,end,4),(564,2,begin,2)]
            with self.assertRaises(ValueError):self.call(bytes(raw),l,pages,m,hashlib.sha256(raw[64:785]).hexdigest())
