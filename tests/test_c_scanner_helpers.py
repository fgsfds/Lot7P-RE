"""Scanner tail ownership, preserved assembly, and exact hexadecimal OMF contracts."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from unittest.mock import patch
import qualify_c
from omf_leaf import extract_relocatable_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record

ROOT=Path(__file__).resolve().parents[1]
NASM=os.environ.get("LOT7P_TEST_NASM") or shutil.which("nasm")
DIGIT=bytes.fromhex("83f8307c0983f8397f0483e830c3e80000000083f8617c0983f8667f0483e857c3b810000000c3")
BINDING=[dict(offset=15,symbol="lower_",define="LOWER",target_source="src/game/lower.asm")]
FIX=bytes.fromhex("a40f5601")


class ScannerHelperTests(unittest.TestCase):
    def test_complete_digit_template_and_all_instruction_fixup_bytes(self):
        blob=absolute(code=DIGIT,fixup=FIX,external="lower_")
        f=extract_relocatable_leaf(blob,"convert_",BINDING)
        b=f.bind({"LOWER":-30699})
        self.assertEqual(19+int.from_bytes(b[15:19],"little",signed=True),-30699)
        for i in range(39):
            bad=bytearray(DIGIT);bad[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):
                extract_relocatable_leaf(absolute(code=bytes(bad),fixup=FIX,external="lower_"),"convert_",BINDING)
        for i in range(4):
            bad=bytearray(FIX);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):
                extract_relocatable_leaf(absolute(code=DIGIT,fixup=bytes(bad),external="lower_"),"convert_",BINDING)
        for bad in (b"",FIX+FIX):
            with self.assertRaises(ValueError):extract_relocatable_leaf(absolute(code=DIGIT,fixup=bad,external="lower_"),"convert_",BINDING)
        for key,value in (("offset",16),("symbol","other_")):
            with self.assertRaises(ValueError):extract_relocatable_leaf(blob,"convert_",[dict(BINDING[0],**{key:value})])

    def test_qualification_rejects_path_alias_that_bypasses_symbol_registry(self):
        # Exercise full relative qualification with a synthetic pinned image;
        # LE parsing is stubbed, while compare/bind and registry checks are real.
        edition=("fixture","test.bin");assembly="src/game/scanner_fixture.asm"
        caller=dict(source="scanner_fixture",offset=0,size=39,fields=[],editions=[dict(version=edition[0],name=edition[1],calls={"LOWER":100})])
        target=dict(source="shared_library_2dcc0",offset=100,size=14,fields=[],editions=[dict(version=edition[0],name=edition[1])])
        def fragment(symbol="lot7p_ascii_lowercase_",source="src/game/shared_library_2dcc0.asm"):
            declaration=[dict(offset=15,symbol=symbol,define="LOWER",target_source=source)]
            return extract_relocatable_leaf(absolute(code=DIGIT,fixup=FIX,external=symbol),"convert_",declaration)
        code=fragment().bind({"LOWER":100});blob=code+bytes(75)
        with TemporaryDirectory(prefix="lot7p-relative-target-")as temporary:
            root=Path(temporary);(root/edition[0]).mkdir();(root/edition[0]/edition[1]).write_bytes(blob)
            with patch.object(qualify_c,"ENGINE_HELPER_LAYOUTS",[caller,target]),patch.dict(qualify_c.MAP_LOAD_LAYOUT,{edition:(0,0,0,0x40c4)}),patch.dict(qualify_c.TARGETS,{edition:hashlib.sha256(blob).hexdigest()}),patch.dict(qualify_c.REPLACEMENTS,{assembly:{"kind":"code"}}),patch.object(qualify_c,"parse",return_value=(None,[],0)):
                self.assertEqual(len(qualify_c.qualify(root,{assembly:fragment()})),1)
                for source,symbol in (("src/game/shared_library_2dcc0.asm","wrong_"),("src/game/../game/shared_library_2dcc0.asm","wrong_"),("src/game/../game/shared_library_2dcc0.asm","lot7p_ascii_lowercase_")):
                    with self.subTest(source=source,symbol=symbol),self.assertRaises(ValueError):
                        qualify_c.qualify(root,{assembly:fragment(symbol,source)})
                for invalid in ({"kind":"data"},{"le_object":2}):
                    with patch.dict(qualify_c.REPLACEMENTS,{"src/game/shared_library_2dcc0.asm":dict(symbol="lot7p_ascii_lowercase_",**invalid)}),self.assertRaises(ValueError):
                        qualify_c.qualify(root,{assembly:fragment()})

    def test_manifest_has_one_owner_per_scanner_byte(self):
        m=json.loads((ROOT/"tools/game_build_manifest.json").read_text())
        count=0
        for image in m["images"]:
            if image["version"]=="shared":continue
            cores=[p for p in image["pieces"]if m["assemblies"][p["assembly"]]["source"]=="src/game/scan_formatted_input.asm"]
            self.assertEqual(len(cores),1);base=cores[0]["offset"]
            pieces=[p for p in image["pieces"]if p["offset"]<base+2678 and p["offset"]+p["size"]>base]
            actual=sorted((p["offset"]-base,p["start"],p["size"],m["assemblies"][p["assembly"]]["source"])for p in pieces)
            self.assertEqual(actual,[(0,0,535,"src/game/scan_formatted_input.asm"),(535,0,205,"src/game/scan_parse_specifier.asm"),(740,0,49,"src/game/scan_skip_whitespace.asm"),(789,0,1820,"src/game/scan_conversion_helpers.asm"),(2609,0,39,"src/game/scan_decode_hex_digit.asm"),(2648,0,30,"src/game/scan_read_limited.asm")])
            self.assertIn("-DSCANNER_PREFIX_ONLY=1",m["assemblies"][cores[0]["assembly"]]["defines"])
            count+=1
        self.assertEqual(count,4)

    @unittest.skipUnless(NASM,"set LOT7P_TEST_NASM to verify preserved default scanner assembly")
    def test_default_full_assembly_equals_core_plus_complete_helpers(self):
        parent=next(r for r in json.loads((ROOT/"tools/music_driver_tail_layouts.json").read_text())if r["source"]=="scan_formatted_input")
        children=json.loads((ROOT/"tools/scanner_helper_layouts.json").read_text())
        self.assertEqual(parent["size"],535)
        with TemporaryDirectory(prefix="lot7p-scanner-helpers-")as temporary:
            directory=Path(temporary)
            def assemble(source,defines,name):
                output=directory/name;path=ROOT/"src/game"/(source+".asm")
                subprocess.run([str(Path(NASM).resolve()),"-f","bin","-I",path.parent.as_posix()+"/",*["-D"+k+"="+str(v)for k,v in defines.items()],str(path),"-o",str(output)],check=True,capture_output=True)
                return output.read_bytes()
            for index,edition in enumerate(parent["editions"]):
                definitions=dict(edition["calls"],**edition["values"],**edition.get("defines",{}))
                full_defines=dict(definitions);full_defines.pop("SCANNER_PREFIX_ONLY");full_defines.pop("SCANNER_ENTRY_ONLY")
                full=assemble(parent["source"],full_defines,"full%d.bin"%index)
                core=assemble(parent["source"],definitions,"core%d.bin"%index)
                output=core
                for child,start in sorted(((x,x["offset"]-parent["offset"])for x in children),key=lambda x:x[1]):
                    e=next(x for x in child["editions"]if(x["version"],x["name"])==(edition["version"],edition["name"]))
                    self.assertEqual(child["offset"],parent["offset"]+start)
                    self.assertEqual(e.get("offset_delta",0),edition.get("offset_delta",0))
                    if child["source"]=="scan_decode_hex_digit":self.assertEqual(e["calls"]["LOWERCASE_BYTE"],edition["calls"]["FUNCTION_2DCC0"]-start)
                    output+=assemble(child["source"],dict(e["calls"],**e["values"]),child["source"]+str(index)+".bin")
                self.assertEqual(len(full),2678);self.assertEqual(len(core),535)
                self.assertEqual(full,output)


if __name__=="__main__":unittest.main()
