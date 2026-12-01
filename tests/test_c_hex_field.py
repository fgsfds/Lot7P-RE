"""Pin the complete loop-profile hexadecimal formatter and TARGET-frame call."""
from pathlib import Path
import sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import extract_leaf,extract_relocatable_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_character_writer import COMMENTS
CODE=bytes.fromhex("5156575589e55253bb100000008b7dfce800000000068cd88ec029c94931c0f2aef7d149078b7dfc8b5dfc8b55fc8b45f889ce4801ca01c3eb084a4e8a0a48880b4b39fa75f48b55fc01c285c07c0748c602304aebf58b45fc0345f8c6000089ec5d5f5e59c3")
BINDING=[dict(offset=17,symbol="convert_int_",define="CONVERT",target_source="src/game/convert_int.asm")]
FIX=bytes.fromhex("a4115601")

def hex_object(comments=COMMENTS,**changes):
    args=dict(code=CODE,fixup=FIX,external="convert_int_");args.update(changes)
    blob=absolute(**args);result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=blob[at+3:at+length-1]
        if blob[at]==0x99:nseg+=1;data=bytes([0x29 if nseg==1 else 0xa9])+data[1:]
        result.append(record(blob[at],data))
        if at==0:result.extend(record(0x88,p) for p in comments)
        at+=length
    return b"".join(result)

def mutate_segment(number,byte,value):
    blob=hex_object();result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=bytearray(blob[at+3:at+length-1])
        if blob[at]==0x99:
            nseg+=1
            if nseg==number:data[byte]=value
        result.append(record(blob[at],bytes(data)));at+=length
    return b"".join(result)

class HexFieldRecordsTests(unittest.TestCase):
    def test_complete_body_and_bound_conversion(self):
        f=extract_relocatable_leaf(hex_object(),"convert_",BINDING)
        self.assertEqual(f.data,CODE);self.assertEqual(len(f),102)
        self.assertEqual(f.bind({"CONVERT":-100})[17:21],(-121).to_bytes(4,"little",signed=True))
        self.assertEqual(f.data,CODE)
        with self.assertRaises(ValueError):extract_leaf(hex_object(),"convert_")

    def test_every_code_and_fixup_byte(self):
        for i in range(len(CODE)):
            changed=bytearray(CODE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(code=bytes(changed)),"convert_",BINDING)
        for i in range(4):
            changed=bytearray(FIX);changed[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(fixup=bytes(changed)),"convert_",BINDING)

    def test_length_fixup_public_and_external_changes(self):
        for changes in (dict(code=CODE[:-1]),dict(code=CODE+b"\x90"),dict(fixup=None),dict(fixup=FIX+FIX),dict(external="wrong_"),dict(public_type=b"\1"),dict(group=b"\x0a")):
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(**changes),"convert_",BINDING)
        for changes in (dict(offset=16),dict(offset=18),dict(symbol="other_")):
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(),"convert_",[dict(BINDING[0],**changes)])

    def test_segment_attributes_overlays_and_groups(self):
        for n in range(1,6):
            for byte,value in ((0,0x49 if n==1 else 0x29),(-1,10)):
                with self.subTest(n=n,byte=byte),self.assertRaises(ValueError):extract_relocatable_leaf(mutate_segment(n,byte,value),"convert_",BINDING)
        with self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(group=bytes.fromhex("0aff02ff03ff04")),"convert_",BINDING)

    def test_comment_sequence_and_weak_lazy_directives(self):
        for comments in ([],COMMENTS[:-1],COMMENTS+[COMMENTS[-1]],COMMENTS[::-1]):
            with self.subTest(comments=comments),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(comments=comments),"convert_",BINDING)
        for payload in ("80a80101","80a90101"):
            with self.subTest(payload=payload),self.assertRaises(ValueError):extract_relocatable_leaf(hex_object(extra=record(0x88,bytes.fromhex(payload))),"convert_",BINDING)

if __name__=="__main__":unittest.main()
