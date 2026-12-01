"""Global resolver primitives with stubbed LE parsing and synthetic pinned identities."""
import ast
from copy import deepcopy
import hashlib
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import sys
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c
from omf_leaf import Mixed32Binding,Mixed32Fragment

EDITION=("retail-1.00","LAART000.DAT")
COORDINATES=[(7821,996640),(7721,998320),(16189,1006640),(16421,1007068)]


def fixture(mode=7821,head=996640,data_at=97):
    stored=mode+500;pages_count=(stored+4095)//4096;last=stored-(pages_count-1)*4096
    layout=SimpleNamespace(code_pages=1,data_pages=pages_count,final_page_size=last,data_size=max(head+100,stored+100))
    start=data_at+4096;blob=bytearray(start+stored);address=start+mode
    blob[address:address+4]=bytes.fromhex("00010000");blob[address+4:address+8]=head.to_bytes(4,"little")
    pages=[[]for _ in range(1+pages_count)];source=4096+mode+4
    pages[source//4096].append((source%4096,2,head,4))
    manifest=dict(format=1,assemblies=[dict(source="src/game/runtime_initialized_state.asm")],images=[dict(version=EDITION[0],program=EDITION[1],size=len(blob),sha256="",pieces=[dict(assembly=0,start=0,size=645,offset=start+mode-637)])])
    return blob,manifest,layout,pages,data_at


def invoke(blob,manifest,layout,pages,data_at,seal=True):
    digest=hashlib.sha256(blob).hexdigest()
    if seal:manifest["images"][0]["sha256"]=digest;manifest["images"][0]["size"]=len(blob)
    with patch.dict(qualify_c.TARGETS,{EDITION:digest}),patch.object(qualify_c,"parse",return_value=(layout,pages,data_at)):
        return qualify_c.runtime_stream_global_targets(blob,manifest,*EDITION)


class StreamGlobalTargetTests(unittest.TestCase):
    def test_independent_coordinates_unaligned_word_and_unstored_slot(self):
        for mode,head in COORDINATES:
            args=fixture(mode,head)
            with self.subTest(mode=mode):
                self.assertEqual(invoke(*args),{"DEFAULT_STREAM_TRANSLATION":(mode,2),"STREAM_LIST":(head,4)})
                self.assertEqual(mode%4,1)
                self.assertGreater(head,len(args[0]))
        args=fixture(data_at=4096)
        self.assertEqual(invoke(*args)["DEFAULT_STREAM_TRANSLATION"],(7821,2))

    def test_reference_and_manifest_identity_and_unique_source(self):
        args=fixture();blob,m,layout,pages,at=args;invoke(*args)
        changed=bytearray(blob);changed[0]^=1
        with patch.dict(qualify_c.TARGETS,{EDITION:hashlib.sha256(blob).hexdigest()}),self.assertRaises(ValueError):
            qualify_c.runtime_stream_global_targets(changed,m,*EDITION)
        for mutate in (lambda x:x.update(format=2),lambda x:x["images"].append(deepcopy(x["images"][0])),
                       lambda x:x["images"][0].update(sha256="0"*64),lambda x:x["images"][0].update(size=len(blob)-1),
                       lambda x:x["images"][0]["pieces"].append(deepcopy(x["images"][0]["pieces"][0])),
                       lambda x:x["images"][0]["pieces"][0].update(size=644),
                       lambda x:x["assemblies"][0].update(source="src/game/other.asm")):
            bad=deepcopy(m);mutate(bad)
            with self.subTest(manifest=bad),self.assertRaises(ValueError):invoke(blob,bad,layout,pages,at,seal=False)

    def test_stored_and_virtual_bounds(self):
        for options in (dict(data_pages=0),dict(final_page_size=0),dict(final_page_size=4097),dict(data_size=100)):
            blob,m,l,p,at=fixture();l=SimpleNamespace(**dict(vars(l),**options))
            with self.subTest(shape=options),self.assertRaises(ValueError):invoke(blob,m,l,p,at)
        for head in (0,8320,1000000):
            blob,m,l,p,at=fixture(head=head);l.data_size=999999
            if head==8320:assert head<7821+500
            with self.subTest(head=head),self.assertRaises(ValueError):invoke(blob,m,l,p,at)
        blob,m,l,p,at=fixture();m["images"][0]["pieces"][0]["offset"]=0
        with self.assertRaises(ValueError):invoke(blob,m,l,p,at)
        blob,m,l,p,at=fixture()
        with self.assertRaises(ValueError):invoke(blob[:-1],m,l,p,at)

    def test_mode_bytes_anchor_tuple_and_intersecting_writes(self):
        blob,m,l,p,at=fixture();address=at+4096+7821
        for i in range(4):
            bad=bytearray(blob);bad[address+i]^=1
            with self.subTest(mode_byte=i),self.assertRaises(ValueError):invoke(bad,deepcopy(m),l,p,at)
        page=(4096+7825)//4096;original=p[page][0]
        variants=[[],[original,original],[(original[0],1,original[2],4)],[(original[0],2,original[2],2)],
                  [(original[0]+1,2,original[2],4)],[(original[0],2,original[2]+4,4)]]
        for records in variants:
            bad=deepcopy(p);bad[page]=records
            with self.subTest(records=records),self.assertRaises(ValueError):invoke(blob,deepcopy(m),l,bad,at)
        bad=deepcopy(p);bad[page].append((original[0]-4,2,1,4))
        with self.assertRaises(ValueError):invoke(blob,deepcopy(m),l,bad,at)
        blob,m,l,p,at=fixture(mode=637,head=1141)
        location=4096+1141;p[location//4096].append((location%4096,2,5,4))
        with self.assertRaises(ValueError):invoke(blob,m,l,p,at)

    def test_grouped_absolute_operands_and_canonical_identity(self):
        globals_={"DEFAULT_STREAM_TRANSLATION":(7821,2),"STREAM_LIST":(996640,4)}
        binding=dict(kind="abs32",symbol="_lot7p_default_stream_translation",define="DEFAULT_STREAM_TRANSLATION",target_source="src/game/runtime_initialized_state.asm")
        bindings=[Mixed32Binding(offset=s,**binding)for s in (83,135)]
        row=dict(fields=[dict(symbol="DEFAULT_STREAM_TRANSLATION",target=2,width=2,delta=None,sites=[83,135])]);edition=dict(values={"DEFAULT_STREAM_TRANSLATION":7821})
        def resolve(items=bindings,r=row,e=edition,d=None):
            return qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(181),tuple(items)),r,e,None,0,*EDITION,{} if d is None else d,b"reference")
        with patch.object(qualify_c,"runtime_stream_global_targets",return_value=globals_)as target:
            result=resolve();self.assertEqual(result[0],{83:(2,7821,2),135:(2,7821,2)});self.assertEqual(target.call_count,1)
            for key,value in (("symbol","_wrong"),("kind","rel32"),("target_source","src/game/../game/runtime_initialized_state.asm")):
                bad=[Mixed32Binding(offset=83,**dict(binding,**{key:value})),bindings[1]]
                with self.subTest(key=key),self.assertRaises(ValueError):resolve(bad)
            with self.assertRaises(ValueError):resolve(e=dict(values={"DEFAULT_STREAM_TRANSLATION":7822}))
            with self.assertRaises(ValueError):resolve(d={"DEFAULT_STREAM_TRANSLATION":7822})
            bad=deepcopy(row);bad["fields"][0]["width"]=4
            with self.assertRaises(ValueError):resolve(r=bad)
            head=Mixed32Binding(kind="abs32",offset=7,symbol="_lot7p_stream_list",define="STREAM_LIST",target_source="src/game/runtime_initialized_state.asm")
            fields=[dict(symbol="STREAM_LIST",target=2,width=4,delta=None,sites=[7])]
            out=qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(47),(head,)),{"fields":fields},{"values":{"STREAM_LIST":996640}},None,0,*EDITION,{},b"reference")
            self.assertEqual(out[0],{7:(2,996640,4)})

    def test_historical_list_definition_uses_the_same_independent_bss_anchor(self):
        binding=Mixed32Binding(kind="abs32",offset=5,symbol="_lot7p_stream_list",define="STATE_F3520",target_source="src/game/runtime_initialized_state.asm")
        field=dict(symbol="STATE_F3520",target=2,width=4,delta=None,sites=[5])
        with patch.object(qualify_c,"runtime_stream_global_targets",return_value={"STREAM_LIST":(996640,4)}) as target:
            out=qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(36),(binding,)),{"fields":[field]},{"values":{"STATE_F3520":996640}},None,0,*EDITION,{},b"reference")
            self.assertEqual(out[0],{5:(2,996640,4)});self.assertEqual(target.call_count,1)
            bad=Mixed32Binding(kind="abs32",offset=5,symbol="_wrong",define="STATE_F3520",target_source="src/game/runtime_initialized_state.asm")
            with self.assertRaises(ValueError):
                qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(36),(bad,)),{"fields":[field]},{"values":{"STATE_F3520":996640}},None,0,*EDITION,{},b"reference")

    def test_replacement_registry_does_not_shadow_source_keys(self):
        tree=ast.parse((Path(__file__).resolve().parents[1]/"tools/build_c.py").read_text())
        value=next(n.value for n in tree.body if isinstance(n,ast.Assign)and any(isinstance(t,ast.Name)and t.id=="REPLACEMENTS"for t in n.targets))
        keys=[ast.literal_eval(k).casefold()for k in value.keys]
        self.assertEqual(len(keys),len(set(keys)))


if __name__=="__main__":unittest.main()
