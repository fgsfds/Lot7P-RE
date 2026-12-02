import copy
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from build_c import REPLACEMENTS
from omf_leaf import (EXIT_DISPATCH_PUBLIC,EXIT_DISPATCH_C_TEMPLATE,EXIT_DISPATCH_BINDINGS,
                     exit_dispatch_record_shape,extract_absolute_leaf)
from qualify_c import absolute_leaf_targets,qualify
from verify import ENGINE_HELPER_LAYOUTS,MAP_LOAD_LAYOUT
from test_c_exit_callback_register import fixture,module

NAME='src/game/shared_library_2dc62.asm';ENTRY=REPLACEMENTS[NAME]
def fragment(declarations=None,symbol=EXIT_DISPATCH_PUBLIC,records=None):
    return extract_absolute_leaf(module(exit_dispatch_record_shape() if records is None else records),symbol,ENTRY['abs32'] if declarations is None else declarations)

class ExitCallbackDispatchTests(unittest.TestCase):
    def test_complete_module_three_fields_and_target_before_decrement(self):
        f=fragment();self.assertEqual(len(f),44);self.assertEqual(hashlib.sha256(f.data).hexdigest(),ENTRY['sha256'])
        self.assertEqual(f.bindings,EXIT_DISPATCH_BINDINGS);self.assertEqual(len(exit_dispatch_record_shape()),23)
        raw=f.bind(dict(STATE_F349C=1000,STATE_F34A0=1004))
        self.assertEqual([int.from_bytes(raw[o:o+4],'little') for o in (4,12,32)],[1000,1000,1004])
        self.assertEqual(raw[30:39],bytes.fromhex('8b82ec0300004bffd0'))
        # Equal-size third-probe ordering is not an accepted object form.
        records=exit_dispatch_record_shape();i=next(i for i,(tag,_) in enumerate(records) if tag==0xa1)
        tag,data=records[i];bad=EXIT_DISPATCH_C_TEMPLATE[:30]+b'\x4b'+EXIT_DISPATCH_C_TEMPLATE[30:36]+EXIT_DISPATCH_C_TEMPLATE[37:]
        records[i]=(tag,data[:-44]+bad)
        j=next(i for i,(tag,_) in enumerate(records) if tag==0x9d)
        records[j]=(0x9d,bytes.fromhex('e4045601e40c5601e4215602'))
        with self.assertRaises(ValueError):fragment(records=records)
    def test_every_fixed_module_byte_and_record_boundary(self):
        shape=exit_dispatch_record_shape()
        for i,(tag,data) in enumerate(shape):
            for j in range(len(data)):
                bad=list(shape);item=bytearray(data);item[j]^=1;bad[i]=(tag,bytes(item))
                with self.subTest(record=i,byte=j),self.assertRaises(ValueError):fragment(records=bad)
            for bad in (shape[:i]+shape[i+1:],shape[:i]+[shape[i]]+shape[i:]):
                with self.assertRaises(ValueError):fragment(records=bad)
        for raw in (module(shape)+b'\0',module(shape)[:-1]):
            with self.assertRaises(ValueError):extract_absolute_leaf(raw,ENTRY['symbol'],ENTRY['abs32'])
    def test_only_canonical_declarations_and_public(self):
        for i in range(3):
            for field,value in [('offset',float(ENTRY['abs32'][i]['offset'])),('offset',ENTRY['abs32'][i]['offset']+1),('symbol','other_'),('define','OTHER'),('target_source','src/game/other.asm')]:
                bad=copy.deepcopy(ENTRY['abs32']);bad[i][field]=value
                with self.subTest(binding=i,field=field),self.assertRaises(ValueError):fragment(bad)
        with self.assertRaises(ValueError):fragment(symbol='other_')
    def test_grouped_count_roles_and_independent_target_definitions(self):
        row=next(r for r in ENGINE_HELPER_LAYOUTS if r['source']=='shared_library_2dc62');edition=copy.deepcopy(row['editions'][0]);key=edition['version'],edition['name']
        mapping=MAP_LOAD_LAYOUT[key];start=mapping[0]+mapping[3]-0x40c4+row['offset']
        targets={k:(2,v,4) for k,v in edition['values'].items()}
        def call(r=row,e=edition,d=None):
            # Existing complete-state resolver is stubbed only in this role fixture.
            with patch('qualify_c.exit_callback_targets',return_value=targets):
                return absolute_leaf_targets(fragment(),r,e,mapping,start,*key,{} if d is None else d,b'')
        expected,absolute=call();self.assertEqual(len(absolute),3)
        self.assertEqual([(o,t[0],t[2]) for o,t in expected.items()],[(4,2,4),(12,2,4),(32,2,4)])
        for i in range(2):
            for field,value in [('target',1),('width',2),('delta',0),('sites',[5])]:
                bad=copy.deepcopy(row);bad['fields'][i][field]=value
                with self.assertRaises(ValueError):call(r=bad)
        for name in targets:
            with self.assertRaises(ValueError):call(d={name:targets[name][1]+4})
            bad=copy.deepcopy(edition);bad['values'][name]+=4
            with self.assertRaises(ValueError):call(e=bad)
    def test_qualification_requires_each_canonical_physical_record(self):
        b,m,l,p,a,_=fixture()
        row=dict(source='shared_library_2dc62',size=44,offset=100,fields=[dict(symbol='STATE_F349C',target=2,width=4,delta=None,sites=[4,12]),dict(symbol='STATE_F34A0',target=2,width=4,delta=None,sites=[32])],editions=[dict(version='unit',name='test',values=dict(STATE_F349C=1000,STATE_F34A0=1004),calls={})])
        with tempfile.TemporaryDirectory() as directory:
            ref=Path(directory);(ref/'unit').mkdir();(ref/'unit/test').write_bytes(b)
            def run(pages,blob=b):
                (ref/'unit/test').write_bytes(blob)
                manifest=copy.deepcopy(m);manifest['images'][0]['sha256']=hashlib.sha256(blob).hexdigest()
                # Synthetic fixture stubs the established startup checker, not new checks.
                with patch('qualify_c.TARGETS',{('unit','test'):hashlib.sha256(blob).hexdigest()}),patch('qualify_c.parse',return_value=(l,pages,0)),patch('qualify_c.EXIT_CALLBACK_ANCHORS',{('unit','test'):a}),patch('qualify_c.runtime_errno_target',return_value=0),patch('qualify_c.ENGINE_HELPER_LAYOUTS',[row]),patch('qualify_c.MAP_LOAD_LAYOUT',{('unit','test'):(0,0,0,0x40c4)}),patch('qualify_c.Path.read_text',return_value=json.dumps(manifest)):
                    return qualify(ref,{NAME:fragment()})
            self.assertEqual(run(p)[0]['le_physical_fixup_records'],3)
            for i in range(3):
                bad=copy.deepcopy(p);source,obj,target,width=bad[0].pop(i);bad[1].append((source-4096,obj,target,width))
                with self.subTest(displaced=i),self.assertRaises(ValueError):run(bad)
                bad=copy.deepcopy(p);bad[0].append(bad[0][i])
                with self.assertRaises(ValueError):run(bad)
                bad=copy.deepcopy(p);bad[0].pop(i)
                with self.assertRaises(ValueError):run(bad)
            # Registrar bytes are independent state-invariant evidence even when
            # only the dispatcher fragment is being qualified. Identity is stubbed.
            for at in range(144,194):
                altered=bytearray(b);altered[at]^=1
                with self.subTest(registrar_byte=at-144),self.assertRaises(ValueError):run(p,bytes(altered))
            altered=bytearray(b);altered[171]=0x0d # INC dword -> DEC dword, same operands.
            with self.assertRaises(ValueError):run(p,bytes(altered))
            for i in range(5,11):
                bad=copy.deepcopy(p);source,obj,target,width=bad[0].pop(i)
                bad[1].append((source-4096,obj,target,width))
                with self.subTest(registrar_projection=i-5),self.assertRaises(ValueError):run(bad)

if __name__=='__main__':unittest.main()
