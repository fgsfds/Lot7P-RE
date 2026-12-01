"""Pin the complete fixed-point formatter and its split conversion call."""
from pathlib import Path
import sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import FIXED_POINT_TEMPLATE,extract_mixed_leaf,extract_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_character_writer import COMMENTS
CODE=FIXED_POINT_TEMPLATE
BINDING=[dict(kind="rel32",offset=55,symbol="decimal_",define="DECIMAL",target_source="src/game/decimal.asm")]
FIX=bytes.fromhex("a4375601")

def fixed_object(code=CODE,cut=172,offset=172,segment=1,fixup=FIX,tail_fixup=None,comments=COMMENTS,extra=b"",public_type=b"\0",group=bytes.fromhex("0aff02ff03ff04ff05")):
    blob=absolute(code=code,fixup=None,external="decimal_",extra=extra,public_type=public_type,group=group)
    old=record(0xa1,b"\1"+bytes(4)+code);new=record(0xa1,b"\1"+bytes(4)+code[:cut])
    if fixup is not None:new+=record(0x9d,fixup)
    new+=record(0xa1,bytes([segment])+offset.to_bytes(4,"little")+code[cut:])
    if tail_fixup is not None:new+=record(0x9d,tail_fixup)
    assert blob.count(old)==1;blob=blob.replace(old,new)
    result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=blob[at+3:at+length-1]
        if blob[at]==0x99:nseg+=1;data=bytes([0x29 if nseg==1 else 0xa9])+data[1:]
        result.append(record(blob[at],data))
        if at==0:result.extend(record(0x88,p) for p in comments)
        at+=length
    return b"".join(result)

def change_segment(number,byte,value):
    blob=fixed_object();result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=bytearray(blob[at+3:at+length-1])
        if blob[at]==0x99:
            nseg+=1
            if nseg==number:data[byte]=value
        result.append(record(blob[at],bytes(data)));at+=length
    return b"".join(result)

class FixedPointRecordsTests(unittest.TestCase):
    def test_complete_split_and_bound_call(self):
        f=extract_mixed_leaf(fixed_object(),"convert_",BINDING)
        self.assertEqual(f.data,CODE);self.assertEqual(len(f),205)
        self.assertEqual(f.bind({"DECIMAL":-100})[55:59],(-159).to_bytes(4,"little",signed=True))
        self.assertEqual(f.data,CODE)
        with self.assertRaises(ValueError):extract_leaf(fixed_object(),"convert_")

    def test_every_code_and_fixup_byte(self):
        for i in range(205):
            changed=bytearray(CODE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(code=bytes(changed)),"convert_",BINDING)
        for i in range(4):
            changed=bytearray(FIX);changed[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(fixup=bytes(changed)),"convert_",BINDING)

    def test_split_context_length_and_external_changes(self):
        cases=[dict(cut=171,offset=171),dict(cut=173,offset=173),dict(offset=171),dict(offset=173),dict(segment=2),dict(code=CODE[:-1]),dict(code=CODE+b"\x90"),dict(fixup=None),dict(fixup=FIX+FIX),dict(tail_fixup=FIX),dict(public_type=b"\1"),dict(group=b"\x0a"),dict(extra=record(0xa1,b"\1"+bytes(4)))]
        for changes in cases:
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(**changes),"convert_",BINDING)
        for changes in (dict(symbol="wrong_"),dict(offset=54),dict(kind="abs32")):
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(),"convert_",[dict(BINDING[0],**changes)])

    def test_all_segment_attributes_and_overlays(self):
        for n in range(1,6):
            for byte,value in ((0,0x49 if n==1 else 0x29),(-1,10)):
                with self.subTest(n=n,byte=byte),self.assertRaises(ValueError):extract_mixed_leaf(change_segment(n,byte,value),"convert_",BINDING)

    def test_comments_and_weak_lazy_linker_directives(self):
        for comments in ([],COMMENTS[:-1],COMMENTS+[COMMENTS[-1]],COMMENTS[::-1]):
            with self.subTest(comments=comments),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(comments=comments),"convert_",BINDING)
        for payload in ("80a80101","80a90101"):
            with self.subTest(payload=payload),self.assertRaises(ValueError):extract_mixed_leaf(fixed_object(extra=record(0x88,bytes.fromhex(payload))),"convert_",BINDING)

if __name__=="__main__":unittest.main()
