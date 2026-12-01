"""Character-table anchors and exact OMF shape; LE parsing and identities are stubbed."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
from types import SimpleNamespace
from tempfile import TemporaryDirectory
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c as q
from omf_leaf import SCAN_WHITESPACE_TEMPLATE,ASCII_INTEGER_TEMPLATE,extract_mixed_leaf,mixed32_bindings
from test_c_stream_global_records import single_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record

TABLE=bytes.fromhex("0001010101010101010103030303030101010101010101010101010101010101010a0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c383838383838383838380c0c0c0c0c0c0c58585858585848484848484848484848484848484848484848480c0c0c0c0c0c98989898989888888888888888888888888888888888888888880c0c0c0c010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000")
READER=bytes.fromhex("5351528a10fec20fb6d2f6820000000002740340ebed8a0880f92b740580f92d75014031db8a10fec20fb6d2f6820000000020740f6bdb0a31d28a1001d34083eb30ebe180f92d7502f7db89d85a595bc3")
EDITION=("fixture","scanner.bin")


def fixture():
    at=64;target=3800;blob=bytearray(at+8192+4096)
    blob[at+8192+target:at+8192+target+257]=TABLE
    reader=bytearray(READER)
    for site in (12,46):reader[site:site+4]=target.to_bytes(4,"little")
    blob[at+100:at+181]=reader
    manifest=dict(format=1,assemblies=[dict(source="src/game/shared_data.asm")],images=[dict(version=EDITION[0],program=EDITION[1],size=len(blob),sha256="",pieces=[dict(assembly=0,start=0,size=3985,offset=at+8192+target-3728)])])
    layout=SimpleNamespace(code_pages=2,code_size=8192,data_pages=1,final_page_size=4096,data_size=4096)
    pages=[[(112,2,target,2),(146,2,target,2)],[],[]]
    return blob,manifest,layout,pages,at


def resolve(args,seal=True):
    blob,m,l,p,at=args;digest=hashlib.sha256(blob).hexdigest()
    if seal:m["images"][0].update(size=len(blob),sha256=digest)
    row=dict(source="ascii_to_integer",size=81,offset=100,editions=[dict(version=EDITION[0],name=EDITION[1])])
    with patch.dict(q.TARGETS,{EDITION:digest}),patch.dict(q.MAP_LOAD_LAYOUT,{EDITION:(0,0,0,0x40c4)}),patch.object(q,"ENGINE_HELPER_LAYOUTS",[row]),patch.object(q,"parse",return_value=(l,p,at)):
        return q.runtime_character_class_target(blob,m,*EDITION)


class CharacterTableTests(unittest.TestCase):
    def test_complete_template_and_every_instruction_fixup_byte(self):
        obj,bindings,fix=single_leaf(SCAN_WHITESPACE_TEMPLATE,(("abs32",20),))
        f=extract_mixed_leaf(obj,"convert_",bindings)
        self.assertEqual(f.bind(dict(CALL0=3800))[20:24],(3800).to_bytes(4,"little"))
        for i in range(49):
            bad=bytearray(SCAN_WHITESPACE_TEMPLATE);bad[i]^=1
            badobj,_,_=single_leaf(bytes(bad),(("abs32",20),))
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(badobj,"convert_",bindings)
        for i in range(len(fix)):
            bad=bytearray(fix);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(obj.replace(record(0x9d,fix),record(0x9d,bytes(bad))),"convert_",bindings)
        for bad in (b"",fix+fix):
            with self.assertRaises(ValueError):extract_mixed_leaf(obj.replace(record(0x9d,fix),record(0x9d,bad)),"convert_",bindings)
        for bad in (dict(bindings[0],kind="rel32"),dict(bindings[0],offset=21),dict(bindings[0],symbol="wrong_")):
            with self.assertRaises(ValueError):extract_mixed_leaf(obj,"convert_",[bad])

    def test_complete_table_reader_bytes_and_record_identity(self):
        self.assertEqual(resolve(fixture()),3800)
        for start,size in ((64+8192+3800,257),(64+100,81)):
            for i in range(size):
                args=fixture();args[0][start+i]^=1
                with self.subTest(start=start,byte=i),self.assertRaises(ValueError):resolve(args)
        for records in ([],[(112,2,3800,4),(146,2,3800,2)],[(112,1,3800,2),(146,2,3800,2)],[(112,2,3801,2),(146,2,3800,2)],[(112,2,3800,2),(146,2,3800,2),(112,2,3800,2)],[(112,2,3800,2),(146,2,3800,2),(99,2,3800,2)]):
            args=fixture();args[3][0]=records
            with self.subTest(records=records),self.assertRaises(ValueError):resolve(args)
        for site in (3800-3,3800,3800+256):
            args=fixture();args[3][2].append((site,2,10,2))
            with self.subTest(table_write=site),self.assertRaises(ValueError):resolve(args)

    def test_storage_placement_manifest_and_bounds(self):
        for field,value in (("format",2),):
            args=fixture();args[1][field]=value
            with self.assertRaises(ValueError):resolve(args)
        for changes in (dict(start=3729),dict(size=3984),dict(offset=0)):
            args=fixture();args[1]["images"][0]["pieces"][0].update(changes)
            with self.subTest(changes=changes),self.assertRaises(ValueError):resolve(args)
        args=fixture();args[1]["images"][0]["pieces"]*=2
        with self.assertRaises(ValueError):resolve(args)
        args=fixture();args[1]["assemblies"][0]["source"]="src/game/../game/shared_data.asm"
        with self.assertRaises(ValueError):resolve(args)
        for field,value in (("data_pages",0),("final_page_size",0),("final_page_size",4097),("data_size",4000),("code_size",180)):
            args=fixture();setattr(args[2],field,value)
            with self.subTest(field=field,value=value),self.assertRaises(ValueError):resolve(args)
        args=fixture();args[1]["images"][0]["sha256"]="wrong"
        with self.assertRaises(ValueError):resolve(args,seal=False)

    def test_decimal_parser_complete_object_and_repeated_identity(self):
        bindings=[dict(kind="abs32",offset=site,symbol="_lot7p_character_class",define="CHARACTER_CLASS_TABLE",target_source="src/game/shared_data.asm") for site in (12,46)]
        fix=bytes.fromhex("e40c5601e42e5601")
        def object_bytes(code=READER,fixup=fix):
            return absolute(code=code,fixup=fixup,external="_lot7p_character_class")
        self.assertEqual(ASCII_INTEGER_TEMPLATE,READER)
        fragment=extract_mixed_leaf(object_bytes(),"convert_",bindings)
        self.assertEqual(fragment.bind({"CHARACTER_CLASS_TABLE":3800})[46:50],(3800).to_bytes(4,"little"))
        for i in range(81):
            bad=bytearray(READER);bad[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(object_bytes(bytes(bad)),"convert_",bindings)
        for i in range(8):
            bad=bytearray(fix);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(object_bytes(fixup=bytes(bad)),"convert_",bindings)
        for bad in (b"",fix[:4],fix[4:],fix+fix,fix[4:]+fix[:4]):
            with self.subTest(fixup=bad),self.assertRaises(ValueError):extract_mixed_leaf(object_bytes(fixup=bad),"convert_",bindings)
        for key,value in (("symbol","wrong_"),("define","OTHER_TABLE"),("target_source","src/game/other.asm"),("kind","rel32"),("offset",47)):
            with self.subTest(key=key),self.assertRaises(ValueError):mixed32_bindings([bindings[0],dict(bindings[1],**{key:value})])
        for bad in (READER[:-1],READER+b"\x90"):
            with self.assertRaises(ValueError):extract_mixed_leaf(object_bytes(bad),"convert_",bindings)

    def test_decimal_full_qualification_groups_both_table_sites(self):
        # Full qualification path with synthetic image/layout, registry,
        # manifest and mapping metadata. LE parsing is stubbed; byte, binding,
        # table/reader and relocation comparison checks run normally.
        args=fixture();blob,manifest,layout,pages,data_at=args
        digest=hashlib.sha256(blob).hexdigest();manifest["images"][0].update(size=len(blob),sha256=digest)
        assembly="src/game/ascii_to_integer.asm"
        field=dict(symbol="CHARACTER_CLASS_TABLE",target=2,width=2,delta=None,sites=[12,46])
        edition=dict(version=EDITION[0],name=EDITION[1],values={"CHARACTER_CLASS_TABLE":3800},calls={},types={})
        row=dict(source="ascii_to_integer",size=81,offset=100,fields=[field],editions=[edition])
        bindings=[dict(kind="abs32",offset=site,symbol="_lot7p_character_class",define="CHARACTER_CLASS_TABLE",target_source="src/game/shared_data.asm") for site in (12,46)]
        fragment=extract_mixed_leaf(absolute(code=READER,fixup=bytes.fromhex("e40c5601e42e5601"),external="_lot7p_character_class"),"convert_",bindings)
        with TemporaryDirectory(prefix="lot7p-decimal-qualification-")as temporary:
            root=Path(temporary);(root/EDITION[0]).mkdir();(root/EDITION[0]/EDITION[1]).write_bytes(blob)
            with patch.dict(q.TARGETS,{EDITION:digest}),patch.dict(q.MAP_LOAD_LAYOUT,{EDITION:(0,0,0,0x40c4)}),patch.dict(q.REPLACEMENTS,{assembly:{"kind":"code"}}),patch.object(q,"ENGINE_HELPER_LAYOUTS",[row]),patch.object(q,"parse",return_value=(layout,pages,data_at)),patch.object(Path,"read_text",return_value=json.dumps(manifest)):
                rows=q.qualify(root,{assembly:fragment})
                self.assertEqual(rows[0]["le_fixups"],[dict(offset=site,target_object=2,target_offset=3800,record_width=2)for site in (12,46)])
                self.assertEqual([x["offset"]for x in rows[0]["omf_abs32_targets"]],[12,46])
                for changes in (dict(defines={"CHARACTER_CLASS_TABLE":3801}),dict(fields=[dict(field,sites=[12])]),dict(fields=[dict(field,width=4)])):
                    before=deepcopy(edition);edition.update(changes)
                    with self.subTest(changes=changes),self.assertRaises(ValueError):q.qualify(root,{assembly:fragment})
                    edition.clear();edition.update(before)

    def test_mixed_binding_canonical_symbol_source_and_field(self):
        obj,bindings,_=single_leaf(SCAN_WHITESPACE_TEMPLATE,(("abs32",20),))
        binding=dict(bindings[0],symbol="_lot7p_character_class",define="CHARACTER_CLASS_TABLE",target_source="src/game/shared_data.asm")
        def check(binding,fields=None,target=3800,defines=None):
            fragment=extract_mixed_leaf(absolute(code=SCAN_WHITESPACE_TEMPLATE,fixup=bytes.fromhex("e4145601"),external=binding["symbol"]),"convert_",[binding])
            row=dict(fields=fields if fields is not None else [dict(symbol="CHARACTER_CLASS_TABLE",target=2,width=2,delta=None,sites=[20])])
            edition=dict(values={"CHARACTER_CLASS_TABLE":target})
            with patch.object(q,"runtime_character_class_target",return_value=3800):
                return q.mixed_leaf_targets(fragment,row,edition,None,0,*EDITION,defines or {},b"fixture")
        self.assertEqual(check(binding)[0],{20:(2,3800,2)})
        for bad in (dict(binding,symbol="wrong_"),dict(binding,target_source="src/game/../game/shared_data.asm")):
            with self.assertRaises(ValueError):check(bad)
        with self.assertRaises(ValueError):check(binding,fields=[])
        with self.assertRaises(ValueError):check(binding,target=3801)
        with self.assertRaises(ValueError):check(binding,defines={"CHARACTER_CLASS_TABLE":3801})


if __name__=="__main__":unittest.main()
