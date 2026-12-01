"""Strict specifier split-object/qualification fixtures; synthetic LE parsing metadata."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c as q
from omf_leaf import SCAN_SPECIFIER_TEMPLATE,extract_mixed_leaf,mixed32_bindings
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_character_table import fixture,EDITION

CODE=SCAN_SPECIFIER_TEMPLATE
FIX=bytes.fromhex("e4465601e46c5601")
BINDINGS=[dict(kind="abs32",offset=site,symbol="_lot7p_character_class",define="CHARACTER_CLASS_TABLE",target_source="src/game/shared_data.asm")for site in (70,108)]


def specifier_object(code=CODE,fixup=FIX,cut=171,offset=171,order=(0,1,2),attributes=(0x29,0xa9,0xa9,0xa9,0xa9),overlays=(1,1,1,1,1)):
    base=absolute(code=code,fixup=None,external="_lot7p_character_class")
    at=0;segments=0;records=[]
    while at<len(base):
        tag=base[at];length=int.from_bytes(base[at+1:at+3],"little");payload=bytearray(base[at+3:at+2+length])
        if tag==0x99:
            payload[0]=attributes[segments];payload[-1]=overlays[segments];segments+=1
        records.append(record(tag,bytes(payload)));at+=3+length
    base=b"".join(records)
    whole=record(0xa1,b"\1"+bytes(4)+code)
    parts=[record(0xa1,b"\1"+bytes(4)+code[:cut]),record(0x9d,fixup),record(0xa1,b"\1"+offset.to_bytes(4,"little")+code[cut:])]
    return base.replace(whole,b"".join(parts[i]for i in order))


class SpecifierTests(unittest.TestCase):
    def test_complete_object_and_every_code_fixup_byte(self):
        f=extract_mixed_leaf(specifier_object(),"convert_",BINDINGS)
        self.assertEqual(len(f),205)
        self.assertEqual([int.from_bytes(f.bind({"CHARACTER_CLASS_TABLE":5280})[site:site+4],"little")for site in (70,108)],[5280,5280])
        for i in range(205):
            bad=bytearray(CODE);bad[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(code=bytes(bad)),"convert_",BINDINGS)
        for i in range(8):
            bad=bytearray(FIX);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(fixup=bytes(bad)),"convert_",BINDINGS)
        for bad in (b"",FIX[:4],FIX[4:],FIX+FIX,FIX[4:]+FIX[:4]):
            with self.subTest(fixup=bad),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(fixup=bad),"convert_",BINDINGS)
        for key,value in (("kind","rel32"),("offset",109),("symbol","other_"),("define","OTHER"),("target_source","src/game/other.asm")):
            with self.subTest(key=key),self.assertRaises(ValueError):mixed32_bindings([BINDINGS[0],dict(BINDINGS[1],**{key:value})])

    def test_split_record_boundaries_context_and_complete_length(self):
        for kwargs in (dict(cut=170),dict(cut=172),dict(offset=170),dict(offset=172),dict(order=(0,2,1)),dict(order=(1,0,2)),dict(order=(0,1)),dict(order=(0,1,2,2)),dict(code=CODE[:-1]),dict(code=CODE+b"\x90")):
            with self.subTest(kwargs=kwargs),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(**kwargs),"convert_",BINDINGS)
        # A contiguous 205-byte LEDATA object is deliberately outside this form.
        with self.assertRaises(ValueError):extract_mixed_leaf(absolute(code=CODE,fixup=FIX,external="_lot7p_character_class"),"convert_",BINDINGS)

    def test_exact_segment_attributes_and_empty_overlays(self):
        for i in range(5):
            attrs=[0x29,0xa9,0xa9,0xa9,0xa9];attrs[i]^=0x80
            with self.subTest(segment=i),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(attributes=attrs),"convert_",BINDINGS)
            overlays=[1]*5;overlays[i]=2
            with self.subTest(overlay=i),self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(overlays=overlays),"convert_",BINDINGS)
        with self.assertRaises(ValueError):extract_mixed_leaf(specifier_object(attributes=(0x35,0xa9,0xa9,0xa9,0xa9)),"convert_",BINDINGS)

    def test_full_qualification_with_distinct_decimal_reader_anchor(self):
        # Synthetic pinned image/layout, mappings, registry and manifest;
        # real object extraction, byte binding and LE comparison checks.
        blob,manifest,layout,pages,data_at=fixture()
        f=extract_mixed_leaf(specifier_object(),"convert_",BINDINGS)
        blob[data_at+500:data_at+705]=f.bind({"CHARACTER_CLASS_TABLE":3800})
        pages[0]+=[(570,2,3800,2),(608,2,3800,2)]
        digest=hashlib.sha256(blob).hexdigest();manifest["images"][0].update(size=len(blob),sha256=digest)
        edition=dict(version=EDITION[0],name=EDITION[1],values={"CHARACTER_CLASS_TABLE":3800},calls={})
        field=dict(symbol="CHARACTER_CLASS_TABLE",target=2,width=2,delta=None,sites=[70,108])
        row=dict(source="scan_parse_specifier",size=205,offset=500,fields=[field],editions=[edition])
        anchor=dict(source="ascii_to_integer",size=81,offset=100,editions=[dict(version=EDITION[0],name=EDITION[1])])
        assembly="src/game/scan_parse_specifier.asm"
        with TemporaryDirectory(prefix="lot7p-specifier-qualification-")as temporary:
            root=Path(temporary);(root/EDITION[0]).mkdir();(root/EDITION[0]/EDITION[1]).write_bytes(blob)
            with patch.dict(q.TARGETS,{EDITION:digest}),patch.dict(q.MAP_LOAD_LAYOUT,{EDITION:(0,0,0,0x40c4)}),patch.dict(q.REPLACEMENTS,{assembly:{"kind":"code"}}),patch.object(q,"ENGINE_HELPER_LAYOUTS",[anchor,row]),patch.object(q,"parse",return_value=(layout,pages,data_at)),patch.object(Path,"read_text",return_value=json.dumps(manifest)):
                actual=q.qualify(root,{assembly:f})
                self.assertEqual(actual[0]["le_fixups"],[dict(offset=site,target_object=2,target_offset=3800,record_width=2)for site in (70,108)])
                for changes in (dict(defines={"CHARACTER_CLASS_TABLE":3801}),dict(fields=[dict(field,sites=[70])]),dict(fields=[dict(field,width=4)])):
                    before=deepcopy(edition);edition.update(changes)
                    with self.subTest(changes=changes),self.assertRaises(ValueError):q.qualify(root,{assembly:f})
                    edition.clear();edition.update(before)
                for write in ((499,2,3800,2),(704,2,3800,2),(570,2,3800,2)):
                    pages[0].append(write)
                    with self.subTest(write=write),self.assertRaises(ValueError):q.qualify(root,{assembly:f})
                    pages[0].pop()


if __name__=="__main__":unittest.main()
