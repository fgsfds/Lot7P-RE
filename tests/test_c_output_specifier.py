"""Pin the 250-byte formatter parser, split tail and external shared return."""
import json,os,shutil,subprocess,sys
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import OUTPUT_SPECIFIER_TEMPLATE,extract_mixed_leaf,extract_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_character_writer import COMMENTS

ROOT=Path(__file__).resolve().parents[1]
CODE=OUTPUT_SPECIFIER_TEMPLATE
BINDING=[dict(kind="rel32",offset=16,symbol="flags_",define="FLAGS",target_source="src/game/flags.asm")]
FIX=bytes.fromhex("a4105601")

def parser(code=CODE,cut=171,offset=171,segment=1,fixup=FIX,tail_fixup=None,comments=COMMENTS,extra=b"",public_type=b"\0",group=bytes.fromhex("0aff02ff03ff04ff05")):
    blob=absolute(code=code,fixup=None,external="flags_",extra=extra,public_type=public_type,group=group)
    old=record(0xa1,b"\1"+bytes(4)+code)
    new=record(0xa1,b"\1"+bytes(4)+code[:cut])
    if fixup is not None:new+=record(0x9d,fixup)
    new+=record(0xa1,bytes([segment])+offset.to_bytes(4,"little")+code[cut:])
    if tail_fixup is not None:new+=record(0x9d,tail_fixup)
    assert blob.count(old)==1;blob=blob.replace(old,new)
    result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=blob[at+3:at+length-1]
        if blob[at]==0x99:
            nseg+=1;data=bytes([0x29 if nseg==1 else 0xa9])+data[1:]
        result.append(record(blob[at],data))
        if at==0:result.extend(record(0x88,p) for p in comments)
        at+=length
    return b"".join(result)

class OutputSpecifierRecordsTests(unittest.TestCase):
    def test_complete_split_and_bound_flags_call(self):
        f=extract_mixed_leaf(parser(),"convert_",BINDING)
        self.assertEqual(f.data,CODE);self.assertEqual(len(f),250)
        self.assertEqual(f.bind({"FLAGS":250})[16:20],(230).to_bytes(4,"little"))
        self.assertEqual(f.data[-3:],bytes.fromhex("5e59c3"))
        with self.assertRaises(ValueError):extract_leaf(parser(),"convert_")

    def test_every_instruction_addend_and_fixup_byte(self):
        for i in range(250):
            changed=bytearray(CODE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(parser(code=bytes(changed)),"convert_",BINDING)
        for i in range(4):
            changed=bytearray(FIX);changed[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(parser(fixup=bytes(changed)),"convert_",BINDING)

    def test_split_fixup_comment_and_declaration_changes(self):
        cases=[dict(cut=170,offset=170),dict(cut=172,offset=172),dict(offset=170),dict(offset=172),dict(segment=2),dict(code=CODE[:-1]),dict(code=CODE+b"\x90"),dict(fixup=None),dict(fixup=FIX+FIX),dict(tail_fixup=FIX),dict(public_type=b"\1"),dict(group=b"\x0a"),dict(comments=COMMENTS[:-1]),dict(comments=COMMENTS[::-1]),dict(extra=record(0x88,bytes.fromhex("80a80101"))),dict(extra=record(0xa1,b"\1"+bytes(4)))]
        for changes in cases:
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_mixed_leaf(parser(**changes),"convert_",BINDING)

class SharedFormatterReturnTests(unittest.TestCase):
    def test_four_edition_adjacency_and_nested_flags_return(self):
        nasm=os.environ.get("LOT7P_TEST_NASM") or shutil.which("nasm")
        if not nasm:self.skipTest("NASM unavailable")
        rows=json.loads((ROOT/"tools/shared_audio_layouts.json").read_text())
        parent=next(r for r in rows if r["source"]=="shared_library_2df93")
        flags=next(r for r in rows if r["source"]=="shared_library_2e08d")
        self.assertEqual((parent["size"],flags["size"]),(250,70))
        with TemporaryDirectory() as temporary:
            for i,edition in enumerate(parent["editions"]):
                other=next(e for e in flags["editions"] if (e["version"],e["name"])==(edition["version"],edition["name"]))
                self.assertEqual(flags["offset"]+other.get("offset_delta",0)-parent["offset"]-edition.get("offset_delta",0),250)
                output=[]
                for name,defines in ((parent["source"],edition["calls"]),(flags["source"],other["calls"])):
                    target=Path(temporary)/(str(i)+name+".bin")
                    subprocess.run([nasm,"-f","bin",*["-D%s=%s"%(k,v) for k,v in defines.items()],str(ROOT/"src/game"/(name+".asm")),"-o",str(target)],check=True)
                    output.append(target.read_bytes())
                p,f=output;self.assertEqual(p[-3:],bytes.fromhex("5e59c3"));self.assertEqual(p[:2],bytes.fromhex("5156"))
                self.assertEqual(20+int.from_bytes(p[16:20],"little",signed=True),250)
                self.assertEqual(f[:4],bytes.fromhex("c6421400"))
                site=f.index(bytes.fromhex("80383075"))
                self.assertEqual(site+5+int.from_bytes(f[site+4:site+5],"little",signed=True),-1)
                self.assertEqual((p+f)[249],0xc3)

if __name__=="__main__":unittest.main()
