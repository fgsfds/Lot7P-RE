"""Pin the packed note-record field addend and complete independent initializer."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (NOTE_FIELD_TEMPLATE,note_field_record_shape,mixed32_bindings,
                     extract_mixed_leaf,extract_leaf,Mixed32Fragment,Mixed32Binding)
from qualify_c import NOTE_INITIALIZER_FIELDS,music_note_record_base,mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/music_operation_33940.asm'];BINDING=ENTRY['mixed32']
SHAPE=note_field_record_shape(ENTRY['symbol'],BINDING[0]['symbol'])
INITIALIZER=bytes.fromhex(
    '5589e5535152b40131d2882500000000882500000000b800000000eb2283c021c640f200'
    'c640f300c640f440c640fb7f66c740f0ff00c640f90142c640f50083fa207cd9b800000000'
    '31d2eb3dc60000c640016466c740020004c7400600000000c6400b00c6400c00c6400d00'
    'c6400e00c6400f00c640100089d3c6400a1083c012c1fb0442668958f283fa207cbeb904'
    '00000031d2b80000000066891500000000baff00ff00e800000000b800000000e800000000'
    '85c0750eb800000000e80000000085c07405b8080000008d65f45a595b5dc38d4000')

def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

def fixture():
    key=('unit','note.exe');start=64;base=5000
    values=dict(MUSIC_RUNTIME_ACTIVE=32,MUSIC_RUNTIME_FLAG=33,MUSIC_CHANNELS=256,
                STATE_F5B3C=base,STATE_F5D7C=base+576,STATE_F5D80=base+580)
    calls=dict(FUNCTION_23A30=300,FUNCTION_3564C=400,FUNCTION_35614=500)
    edition=dict(version=key[0],name=key[1],values=values,calls=calls)
    row=dict(source='music_operation_316d0',size=216,offset=start,
             fields=copy.deepcopy(NOTE_INITIALIZER_FIELDS),editions=[edition])
    code=bytearray(INITIALIZER);pages=[[] for _ in range(5)]
    for f in NOTE_INITIALIZER_FIELDS:
        target=values[f['symbol']] if f['delta'] is None else start+f['delta']
        for site in f['sites']:
            code[site:site+4]=target.to_bytes(4,'little')
            pages[0].append((start+site,f['target'],target,f['width']))
    for symbol,site in (('FUNCTION_23A30',168),('FUNCTION_3564C',178),('FUNCTION_35614',192)):
        code[site:site+4]=(calls[symbol]-site-4).to_bytes(4,'little',signed=True)
    blob=bytearray(5*4096);blob[start:start+216]=code
    layout=SimpleNamespace(code_size=4*4096,data_size=8192,code_pages=4,data_pages=1,final_page_size=4096)
    return key,bytes(blob),layout,pages,row,base

class NoteFieldObjectTests(unittest.TestCase):
    def test_complete_module_pins_raw_addend_and_binds_physical_target_once(self):
        self.assertEqual(len(SHAPE),27);self.assertEqual(sum(t==0x99 for t,d in SHAPE),5)
        self.assertEqual(int.from_bytes(SHAPE[21][1][23:27],'little'),6)
        f=extract_mixed_leaf(module(),ENTRY['symbol'],BINDING)
        self.assertEqual(f.data,NOTE_FIELD_TEMPLATE);self.assertEqual(len(f),28)
        self.assertEqual(f.bindings[0].symbol_addend,6)
        self.assertEqual(int.from_bytes(f.bind({'STATE_F5B42':5006})[18:22],'little'),5006)
        self.assertEqual(f.bind({'STATE_F5B42':5006}),f.bind(['-DSTATE_F5B42=5006']))
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_module_record_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                changed=bytearray(data);changed[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(changed))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):
                    extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],BINDING)
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),ENTRY['symbol'],BINDING)
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,ENTRY['symbol'],BINDING)

    def test_only_explicit_integer_six_at_observed_absolute_operand_accepted(self):
        for value in (None,0,7,6.0,True,'6'):
            b=copy.deepcopy(BINDING);b[0]['symbol_addend']=value
            with self.subTest(value=value),self.assertRaises(ValueError):mixed32_bindings(b)
        for field,value in (('offset',17),('offset',18.0),('kind','rel32'),('extra',1)):
            b=copy.deepcopy(BINDING);b[0][field]=value
            with self.assertRaises(ValueError):mixed32_bindings(b)
        b=copy.deepcopy(BINDING);del b[0]['symbol_addend']
        with self.assertRaises(ValueError):mixed32_bindings(b)
        with self.assertRaises(ValueError):mixed32_bindings(BINDING+BINDING)

    def test_canonical_source_symbol_and_physical_field_target_required(self):
        bindings=mixed32_bindings(BINDING);b=bindings[0]
        row=dict(source='music_operation_33940',fields=[dict(symbol='STATE_F5B42',target=2,width=4,delta=None,sites=[18])])
        fragment=Mixed32Fragment(NOTE_FIELD_TEMPLATE,bindings)
        edition=dict(values={'STATE_F5B42':5006})
        with patch('qualify_c.music_note_record_base',return_value=5000):
            out=mixed_leaf_targets(fragment,row,edition,None,0,'unit','note.exe',{})
            self.assertEqual(out[0],{18:(2,5006,4)})
            self.assertEqual((out[1][0]['symbol_offset'],out[1][0]['symbol_addend'],out[1][0]['target_offset']),(5000,6,5006))
            for field,value in (('kind','rel32'),('offset',17),('symbol','other'),('define','OTHER'),('target_source','src/game/other.asm'),('symbol_addend',0)):
                d=vars(b).copy();d[field]=value
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(NOTE_FIELD_TEMPLATE,(Mixed32Binding(**d),)),row,edition,None,0,'unit','note.exe',{})
            for target in (5000,5012):
                with self.assertRaises(ValueError):mixed_leaf_targets(fragment,row,dict(values={'STATE_F5B42':target}),None,0,'unit','note.exe',{})
                with self.assertRaises(ValueError):mixed_leaf_targets(fragment,row,edition,None,0,'unit','note.exe',{'STATE_F5B42':target})
            bad=copy.deepcopy(row);bad['fields'][0]['width']=2
            with self.assertRaises(ValueError):mixed_leaf_targets(fragment,bad,edition,None,0,'unit','note.exe',{})

class NoteInitializerTests(unittest.TestCase):
    def resolve(self,blob,layout,pages,row,key=('unit','note.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.parse',return_value=(layout,pages,0)):
            return music_note_record_base(blob,*key)

    def test_complete_initializer_binds_all_eight_fields_and_three_calls(self):
        key,blob,layout,pages,row,base=fixture()
        self.assertEqual(len(INITIALIZER),216);self.assertEqual(len(pages[0]),8)
        self.assertEqual(self.resolve(blob,layout,pages,row,key),base)

    def test_every_initializer_byte_mutation_rejected(self):
        key,blob,layout,pages,row,base=fixture()
        for at in range(64,64+216):
            b=bytearray(blob);b[at]^=1
            with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(b),layout,pages,row,key)

    def test_missing_duplicate_wrong_width_object_and_intersecting_fixups_rejected(self):
        key,blob,layout,pages,row,base=fixture();a=pages[0][0]
        for mode in ('missing','duplicate','width','object','before','after','bss'):
            p=copy.deepcopy(pages)
            if mode=='missing':p[0].pop(0)
            elif mode=='duplicate':p[0].append(a)
            elif mode=='width':p[0][0]=(a[0],2,a[2],4)
            elif mode=='object':p[0][0]=(a[0],1,a[2],2)
            elif mode=='before':p[0].append((63,2,32,2))
            elif mode=='after':p[0].append((64+215,2,32,2))
            else:p.append([(base%4096,2,32,2)])
            with self.subTest(mode=mode),self.assertRaises(ValueError):self.resolve(blob,layout,p,row,key)

    def test_stored_virtual_and_code_bounds_and_metadata_rejected(self):
        key,blob,layout,pages,row,base=fixture()
        for field,value in (('data_pages',0),('final_page_size',0),('final_page_size',4097),('data_pages',2),('data_size',base+575),('code_size',279),('code_pages',5)):
            l=copy.copy(layout);setattr(l,field,value)
            with self.subTest(field=field,value=value),self.assertRaises(ValueError):self.resolve(blob,l,pages,row,key)
        for mode in ('size','edition_size','duplicate','fields','edition','calls'):
            r=copy.deepcopy(row)
            if mode=='size':r['size']=215
            elif mode=='edition_size':r['editions'][0]['size']=215
            elif mode=='duplicate':r['editions']*=2
            elif mode=='fields':r['fields'][0]['width']=4
            elif mode=='edition':r['editions'][0]['name']='other.exe'
            else:r['editions'][0]['calls']['FUNCTION_23A30']+=1
            with self.subTest(mode=mode),self.assertRaises(ValueError):self.resolve(blob,layout,pages,r,key)

    def test_joint_operand_metadata_and_relocation_changes_still_require_array_bounds(self):
        key,blob,layout,pages,row,base=fixture()
        for symbol,target in (('STATE_F5B3C',4095),('STATE_F5D7C',base+575),('STATE_F5D80',base+581),('MUSIC_RUNTIME_ACTIVE',65536)):
            b=bytearray(blob);r=copy.deepcopy(row);p=copy.deepcopy(pages)
            r['editions'][0]['values'][symbol]=target
            field=next(f for f in NOTE_INITIALIZER_FIELDS if f['symbol']==symbol)
            for site in field['sites']:
                b[64+site:64+site+4]=target.to_bytes(4,'little')
                p[0]=[(s,o,target if s==64+site else t,w) for s,o,t,w in p[0]]
            with self.subTest(symbol=symbol),self.assertRaises(ValueError):self.resolve(bytes(b),layout,p,r,key)

    def test_joint_call_operand_and_metadata_change_outside_code_rejected(self):
        key,blob,layout,pages,row,base=fixture();r=copy.deepcopy(row);b=bytearray(blob)
        target=layout.code_size;r['editions'][0]['calls']['FUNCTION_23A30']=target
        b[64+168:64+172]=(target-168-4).to_bytes(4,'little',signed=True)
        with self.assertRaises(ValueError):self.resolve(bytes(b),layout,pages,r,key)
