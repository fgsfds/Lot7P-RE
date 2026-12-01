"""Strict allocation-object and DATA-anchor contracts; LE parser/identities are stubbed."""
from copy import deepcopy
import hashlib
from pathlib import Path
import struct
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c
from omf_leaf import ALLOCATE_SLOT_TEMPLATE, Mixed32Binding, Mixed32Fragment, extract_mixed_leaf, mixed32_bindings
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals
from test_c_stream_global_targets import fixture, COORDINATES, EDITION

SITES = (3,21,30,49,56,76,88,111,118,125)
GROUPS = (0,1,2,3,3,4,1,3,3,2)
BINDINGS = [dict(kind="rel32" if i in (1,2) else "abs32", offset=site,
                symbol="call%d_"%i, define="CALL%d"%i,
                target_source="src/game/globals.asm" if i in (0,3,4) else "src/game/call%d.asm"%i)
            for site,i in zip(SITES,GROUPS)]
FIXUP = bytes.fromhex("e4035601a4155602a41e5603e4315604e4385604e44c5605a4585602e46f5604e4765604a47d5603")


def leaf(code=ALLOCATE_SLOT_TEMPLATE, fixup=FIXUP, names=None):
    base = absolute(code=code,fixup=fixup,external="placeholder_")
    return base.replace(externals(("placeholder_",)),externals(tuple("call%d_"%i for i in range(5)) if names is None else names))


def array_fixture(mode=7821,head=996640):
    blob,m,l,p,at=fixture(mode,head)
    begin=at+4096+mode-521
    blob[begin:begin+520]=b"".join(struct.pack("<6IH",0,0,0,flags,handle,0,0)
                                    for handle,flags in enumerate((1,2,2,3,2)))+bytes(390)
    blob[begin+520]=0x61
    return blob,m,l,p,at


def resolve(args,seal=True):
    blob,m,l,p,at=args;digest=hashlib.sha256(blob).hexdigest()
    if seal:m["images"][0].update(sha256=digest,size=len(blob))
    with patch.dict(qualify_c.TARGETS,{EDITION:digest}),patch.object(qualify_c,"parse",return_value=(l,p,at)):
        return qualify_c.runtime_standard_stream_targets(blob,m,*EDITION)


class StreamAllocateObjectTests(unittest.TestCase):
    def test_complete_leaf_and_every_code_or_fixup_byte(self):
        f=extract_mixed_leaf(leaf(),"convert_",BINDINGS)
        bound=f.bind({"CALL%d"%i:10000+i*1000 for i in range(5)})
        for item in BINDINGS:
            site=item["offset"];expected=10000+int(item["define"][4:])*1000
            value=int.from_bytes(bound[site:site+4],"little",signed=item["kind"]=="rel32")
            self.assertEqual(value+(site+4 if item["kind"]=="rel32" else 0),expected)
        for i in range(140):
            bad=bytearray(ALLOCATE_SLOT_TEMPLATE);bad[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(leaf(code=bytes(bad)),"convert_",BINDINGS)
        for i in range(len(FIXUP)):
            bad=bytearray(FIXUP);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(leaf(fixup=bytes(bad)),"convert_",BINDINGS)
        for bad in (b"",FIXUP[:-4],FIXUP+FIXUP[:4]):
            with self.assertRaises(ValueError):extract_mixed_leaf(leaf(fixup=bad),"convert_",BINDINGS)

    def test_repeated_groups_and_distinct_data_and_code_identities(self):
        for index in range(10):
            for key in ("symbol","define","target_source"):
                bad=[dict(x)for x in BINDINGS];bad[index][key]="different"
                # Unique allocator/errno symbols and defines are repeated elsewhere;
                # all globals share their source; only their unique labels may vary.
                if index in (0,5) and key in ("symbol","define"):continue
                with self.subTest(index=index,key=key),self.assertRaises(ValueError):mixed32_bindings(bad)
            bad=[dict(x)for x in BINDINGS];bad[index]["kind"]="abs32" if bad[index]["kind"]=="rel32" else "rel32"
            with self.subTest(index=index,kind=True),self.assertRaises(ValueError):mixed32_bindings(bad)
        for key in ("symbol","define"):
            bad=[dict(x)for x in BINDINGS];bad[5][key]=bad[0][key]
            with self.assertRaises(ValueError):mixed32_bindings(bad)
        for names in (("call1_","call0_","call2_","call3_","call4_"),tuple("call%d_"%i for i in range(6))):
            with self.assertRaises(ValueError):extract_mixed_leaf(leaf(names=names),"convert_",BINDINGS)


class StandardStreamTargetTests(unittest.TestCase):
    def test_full_array_bounds_for_all_four_coordinate_pairs(self):
        for mode,head in COORDINATES:
            with self.subTest(mode=mode):
                self.assertEqual(resolve(array_fixture(mode,head)),{"STANDARD_STREAMS":(mode-521,2),"STANDARD_STREAMS_END":(mode-1,2)})

    def test_all_array_bytes_marker_and_intersecting_relocations(self):
        args=array_fixture();blob,m,l,p,at=args;begin=at+4096+7821-521
        for i in range(521):
            bad=bytearray(blob);bad[begin+i]^=1
            with self.subTest(array_byte=i),self.assertRaises(ValueError):resolve((bad,deepcopy(m),l,p,at))
        for delta in (-3,-1,0,25,519,520):
            pages=deepcopy(p);address=4096+7821-521+delta
            pages[address//4096].append((address%4096,2,996640,4))
            with self.subTest(write=delta),self.assertRaises(ValueError):resolve((blob,deepcopy(m),l,pages,at))

    def test_array_placement_and_mode_anchor_must_agree(self):
        args=array_fixture();blob,m,l,p,at=args;resolve(args)
        # Keep the original mode/BSS placement, then use a separate source slice
        # covering only the array, which the mode resolver correctly ignores.
        array=dict(assembly=0,start=116,size=521,offset=at+4096+7300)
        original=m["images"][0]["pieces"][0];original.update(start=637,size=8,offset=at+4096+7821)
        m["images"][0]["pieces"].append(array)
        self.assertEqual(resolve(args)["STANDARD_STREAMS"],(7300,2))
        for change in (dict(start=117),dict(size=520),dict(offset=0),dict(offset=array["offset"]+1)):
            bad=deepcopy(m);bad["images"][0]["pieces"][1].update(change)
            with self.subTest(change=change),self.assertRaises(ValueError):resolve((blob,bad,l,p,at))
        bad=deepcopy(m);bad["images"][0]["pieces"].append(deepcopy(array))
        with self.assertRaises(ValueError):resolve((blob,bad,l,p,at))
        # A second exact array at another stored address must still reject when
        # its end does not abut the independently verified mode-word anchor.
        badblob=bytearray(blob);duplicate=at+4096+1000
        badblob[duplicate:duplicate+521]=blob[at+4096+7300:at+4096+7821]
        bad=deepcopy(m);bad["images"][0]["pieces"][1]["offset"]=duplicate
        with self.assertRaises(ValueError):resolve((badblob,bad,l,p,at))

    def test_mixed_array_definitions_use_canonical_symbols_and_widths(self):
        fields=[dict(symbol=d,target=2,width=2,delta=None,sites=[site])for d,site in (("STATE_1C84",3),("STATE_1E8C",76))]
        bindings=tuple(Mixed32Binding(kind="abs32",offset=site,symbol=s,define=d,target_source="src/game/runtime_initialized_state.asm")
                       for site,s,d in ((3,"_lot7p_standard_streams","STATE_1C84"),(76,"_lot7p_standard_streams_end","STATE_1E8C")))
        with patch.object(qualify_c,"runtime_stream_global_targets",return_value={"STREAM_LIST":(996640,4)}),patch.object(qualify_c,"runtime_standard_stream_targets",return_value={"STANDARD_STREAMS":(7300,2),"STANDARD_STREAMS_END":(7820,2)}) as anchor:
            out=qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(140),bindings),{"fields":fields},{"values":{"STATE_1C84":7300,"STATE_1E8C":7820}},None,0,*EDITION,{},b"reference")
            self.assertEqual(out[0],{3:(2,7300,2),76:(2,7820,2)});self.assertEqual(anchor.call_count,1)
            bad=list(bindings);bad[0]=Mixed32Binding(kind="abs32",offset=3,symbol="_wrong",define="STATE_1C84",target_source="src/game/runtime_initialized_state.asm")
            with self.assertRaises(ValueError):qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(140),tuple(bad)),{"fields":fields},{"values":{"STATE_1C84":7300,"STATE_1E8C":7820}},None,0,*EDITION,{},b"reference")


if __name__ == "__main__":
    unittest.main()
