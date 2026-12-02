"""Pin both patch IO modules and their complete independent anchors."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import PATCH_IO_PUBLICS,PATCH_IO_TEMPLATES,patch_io_record_shape,extract_mixed_leaf
from qualify_c import PATCH_IO_ANCHORS,patch_io_targets
from test_c_leaf_omf import record

def module(shape):return b''.join(record(t,d) for t,d in shape)

def fixture():
    key=('unit','patch.exe');blob=bytearray(20480);pages=[[] for _ in range(6)];rows=[]
    for source,spec in PATCH_IO_ANCHORS.items():
        start=64 if source=='dos_close_open_helpers' else 256
        values={'STATE_37D4':32,'PATCH_FILE_ERROR':6000,'PATCH_FILE_SIGNATURE':40,'PATCH_FILE_VERSION':52}
        calls={symbol:600 for symbol,site in spec['calls']}
        e=dict(version=key[0],name=key[1],values=values,calls=calls)
        r=dict(source=source,size=spec['size'],offset=start,fields=copy.deepcopy(spec['fields']),editions=[e]);rows.append(r)
        code=bytearray(spec['template'])
        for f in spec['fields']:
            for site in f['sites']:
                code[site:site+4]=values[f['symbol']].to_bytes(4,'little')
                pages[0].append((start+site,2,values[f['symbol']],f['width']))
        for symbol,site in spec['calls']:code[site:site+4]=(calls[symbol]-site-4).to_bytes(4,'little',signed=True)
        blob[start:start+len(code)]=code
    layout=SimpleNamespace(code_size=16384,code_pages=4,data_size=8192,data_pages=1,final_page_size=4096)
    return bytes(blob),layout,pages,rows

class PatchIOTests(unittest.TestCase):
    def resolve(self,b,l,p,rows,base=5382):
        key=('unit','patch.exe')
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(b).hexdigest()}),patch('qualify_c.parse',return_value=(l,p,0)),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.music_note_record_base',return_value=base):
            return patch_io_targets(b,*key)

    def test_complete_modules_and_canonical_declarations(self):
        for role in ('open','close'):
            e=REPLACEMENTS['src/game/patch_file_'+role+'.asm'];shape=patch_io_record_shape(role)
            self.assertEqual(len(shape),27)
            f=extract_mixed_leaf(module(shape),e['symbol'],e['mixed32']);self.assertEqual(f.data,PATCH_IO_TEMPLATES[role])
            bound=f.bind({e['mixed32'][0]['define']:100,'PATCH_FILE_ERROR':6000})
            self.assertEqual(len(bound),44 if role=='open' else 28)
            for i in range(2):
                bad=copy.deepcopy(e['mixed32']);bad[i]['target_source']='src/game/other.asm'
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),e['symbol'],bad)
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),'other_',e['mixed32'])

    def test_every_fixed_module_byte_rejected(self):
        for role in ('open','close'):
            e=REPLACEMENTS['src/game/patch_file_'+role+'.asm'];shape=patch_io_record_shape(role)
            for i,(tag,data) in enumerate(shape):
                for j in range(len(data)):
                    if i==4 and 2<=j<6:continue
                    bad=bytearray(data);bad[j]^=1;changed=list(shape);changed[i]=(tag,bytes(bad))
                    with self.subTest(role=role,record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(changed),e['symbol'],e['mixed32'])

    def test_missing_duplicate_and_extra_records_rejected(self):
        for role in ('open','close'):
            e=REPLACEMENTS['src/game/patch_file_'+role+'.asm'];shape=patch_io_record_shape(role)
            for i in range(len(shape)):
                for changed in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                    with self.assertRaises(ValueError):extract_mixed_leaf(module(changed),e['symbol'],e['mixed32'])
            with self.assertRaises(ValueError):extract_mixed_leaf(module(shape)+b'\0',e['symbol'],e['mixed32'])

    def test_complete_independent_services_and_validator(self):
        b,l,p,r=fixture();self.assertEqual(self.resolve(b,l,p,r),dict(error=6000,dos_close_open_helpers=64,validate_patch_file=256))

    def test_every_anchor_byte_rejected(self):
        b,l,p,r=fixture()
        for row in r:
            for at in range(row['offset'],row['offset']+row['size']):
                bad=bytearray(b);bad[at]^=1
                with self.subTest(byte=at),self.assertRaises(ValueError):self.resolve(bytes(bad),l,p,r)

    def test_fixups_bounds_metadata_and_joint_error_redirection_rejected(self):
        b,l,p,r=fixture();a=p[0][0]
        for mode in ('duplicate','missing','width','object','before','bss'):
            bad=copy.deepcopy(p)
            if mode=='duplicate':bad[0].append(a)
            elif mode=='missing':bad[0].pop(0)
            elif mode=='width':bad[0][0]=(a[0],2,a[2],4)
            elif mode=='object':bad[0][0]=(a[0],1,a[2],2)
            elif mode=='before':bad[0].append((63,2,32,2))
            else:bad[5].append((1904,2,32,2))
            with self.subTest(mode=mode),self.assertRaises(ValueError):self.resolve(b,l,bad,r)
        for field,value in (('data_pages',0),('final_page_size',4097),('data_size',6001),('code_size',100)):
            bad=copy.copy(l);setattr(bad,field,value)
            with self.assertRaises(ValueError):self.resolve(b,bad,p,r)
        bad=copy.deepcopy(r);bad[0]['fields'][0]['width']=4
        with self.assertRaises(ValueError):self.resolve(b,l,p,bad)
        bad=copy.deepcopy(r);bb=bytearray(b);pp=copy.deepcopy(p)
        bad[1]['editions'][0]['values']['PATCH_FILE_ERROR']=6002
        bb[279:283]=(6002).to_bytes(4,'little')
        pp[0]=[(s,o,6002 if s==279 else t,w) for s,o,t,w in pp[0]]
        with self.assertRaises(ValueError):self.resolve(bytes(bb),l,pp,bad)
