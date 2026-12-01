"""Full tail modules and complete selected backend-span mutation checks."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import copy,hashlib,sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (music_tail_record_shape,mixed32_bindings,extract_mixed_leaf,extract_leaf,
                     MUSIC_TAIL_TEMPLATE,Mixed32Fragment,Mixed32Binding)
from qualify_c import MUSIC_TAIL_ROLES,music_tail_target,mixed_leaf_targets
from test_c_leaf_omf import record
ENTRY=REPLACEMENTS['src/game/music_operation_00.asm']
SHAPE=music_tail_record_shape(ENTRY['symbol'],ENTRY['mixed32'][0]['symbol'])
def module(shape=SHAPE):return b''.join(record(t,d) for t,d in shape)

class MusicTailObjectTests(unittest.TestCase):
    def test_whole_module_has_one_complete_tail_and_fixed_companion(self):
        f=extract_mixed_leaf(module(),ENTRY['symbol'],ENTRY['mixed32'])
        self.assertEqual(len(SHAPE),27);self.assertEqual(f.data,MUSIC_TAIL_TEMPLATE)
        self.assertEqual(SHAPE[21][1][5:],MUSIC_TAIL_TEMPLATE+bytes.fromhex('31c0c3'))
        self.assertEqual(int.from_bytes(f.bind({'FUNCTION_2BB18':30000})[1:5],'little',signed=True)+5,30000)
        with self.assertRaises(ValueError):extract_leaf(module(),ENTRY['symbol'])

    def test_every_fixed_record_and_companion_byte_rejected(self):
        for i,(tag,data) in enumerate(SHAPE):
            for j in range(len(data)):
                if i==4 and 2<=j<6:continue
                bad=bytearray(data);bad[j]^=1;shape=list(SHAPE);shape[i]=(tag,bytes(bad))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],ENTRY['mixed32'])

    def test_missing_duplicate_extra_and_corrupt_records_rejected(self):
        for i in range(len(SHAPE)):
            for shape in (SHAPE[:i]+SHAPE[i+1:],SHAPE[:i]+[SHAPE[i]]+SHAPE[i:]):
                with self.assertRaises(ValueError):extract_mixed_leaf(module(shape),ENTRY['symbol'],ENTRY['mixed32'])
        for tag in (0x8c,0x9d,0xa1,0xa3,0xb0):
            with self.assertRaises(ValueError):extract_mixed_leaf(module(SHAPE[:-1]+[(tag,b'\0')]+SHAPE[-1:]),ENTRY['symbol'],ENTRY['mixed32'])
        bad=bytearray(module());bad[-1]^=1
        for blob in (bytes(bad),module()[:-1],module()+b'\0'):
            with self.assertRaises(ValueError):extract_mixed_leaf(blob,ENTRY['symbol'],ENTRY['mixed32'])


def fixture(source):
    key=('unit','tail.exe');start=64;container_start=256
    define,_,offset,template,globals_=MUSIC_TAIL_ROLES[source];target=container_start+offset
    pe=dict(version=key[0],name=key[1],calls={define:target-start})
    public=dict(source=source,offset=start,size=8,fields=[],editions=[pe])
    values={symbol:32+4*i for i,symbol in enumerate(dict.fromkeys(globals_.values()))}
    fields=[dict(symbol=s,target=2,width=2,delta=None,sites=[offset+at]) for at,s in globals_.items()]
    container=dict(source='audio_backend_dispatch_2b608',offset=container_start,size=2365,fields=fields,
                   editions=[dict(version=key[0],name=key[1],values=values)])
    code=bytearray.fromhex(template);fixups=[]
    for at,s in globals_.items():
        slot=values[s];code[at:at+4]=slot.to_bytes(4,'little');fixups.append((target+at,2,slot,2))
    if source=='music_operation_03':code[19:23]=(0x328-offset-23).to_bytes(4,'little',signed=True)
    blob=bytearray(8192);blob[start:start+8]=b'\xe9'+(target-start-5).to_bytes(4,'little',signed=True)+bytes.fromhex('8d4000');blob[target:target+len(code)]=code
    return key,bytes(blob),SimpleNamespace(code_size=4096,data_size=4096),[fixups,[]],[public,container],target

class MusicTailAnchorTests(unittest.TestCase):
    def resolve(self,source,blob,layout,pages,rows,key=('unit','tail.exe')):
        with patch('qualify_c.TARGETS',{key:hashlib.sha256(blob).hexdigest()}),patch('qualify_c.MAP_LOAD_LAYOUT',{key:(0,0,0,0x40c4,0,0,0)}),patch('qualify_c.ENGINE_HELPER_LAYOUTS',rows),patch('qualify_c.parse',return_value=(layout,pages,0)):
            return music_tail_target(blob,*key,source)

    def test_all_four_complete_backend_anchors(self):
        for source in MUSIC_TAIL_ROLES:
            key,blob,layout,pages,rows,target=fixture(source)
            self.assertEqual(self.resolve(source,blob,layout,pages,rows,key),target)

    def test_every_public_and_backend_byte_rejected(self):
        for source in MUSIC_TAIL_ROLES:
            key,blob,layout,pages,rows,target=fixture(source)
            for at in list(range(64,72))+list(range(target,target+len(bytes.fromhex(MUSIC_TAIL_ROLES[source][3])))):
                bad=bytearray(blob);bad[at]^=1
                with self.subTest(source=source,byte=at),self.assertRaises(ValueError):self.resolve(source,bytes(bad),layout,pages,rows,key)

    def test_wrong_record_width_object_missing_duplicate_and_overlapping_writes(self):
        for source in MUSIC_TAIL_ROLES:
            key,blob,layout,pages,rows,target=fixture(source);at,o,slot,w=pages[0][0]
            for p in ([[(at,2,slot,4)]+pages[0][1:],[]],[[(at,1,slot,2)]+pages[0][1:],[]],[pages[0][1:],[]],[pages[0]+[pages[0][0]],[]],[pages[0]+[(63,2,slot,2)],[]],[pages[0]+[(target-1,2,slot,2)],[]]):
                with self.assertRaises(ValueError):self.resolve(source,blob,layout,p,rows,key)

    def test_metadata_identity_bounds_and_duplicate_fields_rejected(self):
        for source in MUSIC_TAIL_ROLES:
            key,blob,layout,pages,rows,target=fixture(source)
            for change in ('call','slot','width','duplicate','container','public_fields'):
                r=copy.deepcopy(rows)
                if change=='call':r[0]['editions'][0]['calls'][next(iter(r[0]['editions'][0]['calls']))]+=4
                elif change=='slot':r[1]['editions'][0]['values'][next(iter(r[1]['editions'][0]['values']))]+=1
                elif change=='width':r[1]['fields'][0]['width']=4
                elif change=='duplicate':r[1]['fields'].append(copy.deepcopy(r[1]['fields'][0]))
                elif change=='container':r[1]['offset']+=4
                else:r[0]['fields']=[dict(symbol='BAD')]
                with self.assertRaises(ValueError):self.resolve(source,blob,layout,pages,r,key)
            small=copy.copy(layout);small.code_size=target
            with self.assertRaises(ValueError):self.resolve(source,blob,small,pages,rows,key)

    def test_canonical_role_symbol_source_offset_and_definition(self):
        for source in MUSIC_TAIL_ROLES:
            e=REPLACEMENTS['src/game/'+source+'.asm'];b=mixed32_bindings(e['mixed32'])[0]
            row=dict(source=source,fields=[])
            with patch('qualify_c.music_tail_target',return_value=30000):
                out=mixed_leaf_targets(Mixed32Fragment(MUSIC_TAIL_TEMPLATE,(b,)),row,{},None,100,'unit','tail.exe',{b.define:29900})
                self.assertEqual(out[2][0]['code_offset'],30000)
                for k,v in (('symbol','other'),('target_source','src/game/'+source+'.asm'),('define','OTHER'),('offset',2),('kind','abs32')):
                    d=vars(b).copy();d[k]=v
                    with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(MUSIC_TAIL_TEMPLATE,(Mixed32Binding(**d),)),row,{},None,100,'unit','tail.exe',{b.define:29900})
                with self.assertRaises(ValueError):mixed_leaf_targets(Mixed32Fragment(MUSIC_TAIL_TEMPLATE,(b,)),row,{},None,100,'unit','tail.exe',{b.define:30000})
