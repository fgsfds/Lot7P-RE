"""Bound the whole uppercase helper and its single TARGET-frame call."""
from pathlib import Path
import sys,unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import extract_leaf,extract_relocatable_leaf,extract_mixed_leaf
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_character_writer import COMMENTS
CODE=bytes.fromhex("5289c2803a00740e31c08a02e800000000880242ebed5ac3")
BINDING=[dict(offset=13,symbol="upper_",define="UPPER",target_source="src/game/upper.asm")]
FIX=bytes.fromhex("a40d5601")

def uppercase(comments=COMMENTS,with_bss=False,**changes):
    args=dict(code=CODE,fixup=FIX,external="upper_",group=bytes.fromhex("0aff02ff03ff04ff05" if with_bss else "0aff02ff03ff04"));args.update(changes)
    blob=absolute(**args);result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=blob[at+3:at+length-1]
        if blob[at]==0x99:
            nseg+=1
            if nseg==5 and not with_bss:
                at+=length
                continue
            data=bytes([0x29 if nseg==1 else 0xa9])+data[1:]
        result.append(record(blob[at],data))
        if at==0:result.extend(record(0x88,p) for p in comments)
        at+=length
    return b"".join(result)

def changed_segment(number,byte,value):
    blob=uppercase();result=[];at=0;nseg=0
    while at<len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3;data=bytearray(blob[at+3:at+length-1])
        if blob[at]==0x99:
            nseg+=1
            if nseg==number:data[byte]=value
        result.append(record(blob[at],bytes(data)));at+=length
    return b"".join(result)

class FormatUppercaseRecordsTests(unittest.TestCase):
    def test_complete_template_and_exact_binding(self):
        f=extract_relocatable_leaf(uppercase(),"convert_",BINDING)
        self.assertEqual(f.data,CODE);self.assertEqual(len(f),24)
        self.assertEqual(f.bind({"UPPER":-100})[13:17],(-117).to_bytes(4,"little",signed=True))
        self.assertEqual(f.data,CODE)
        with self.assertRaises(ValueError):extract_leaf(uppercase(),"convert_")
        with self.assertRaises(ValueError):extract_mixed_leaf(uppercase(),"convert_",[dict(kind="rel32",**BINDING[0])])

    def test_every_code_and_fixup_byte_and_full_length(self):
        for i in range(len(CODE)):
            changed=bytearray(CODE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(code=bytes(changed)),"convert_",BINDING)
        for i in range(4):
            changed=bytearray(FIX);changed[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(fixup=bytes(changed)),"convert_",BINDING)
        for changes in (dict(code=CODE[:-1]),dict(code=CODE+b"\x90"),dict(fixup=None),dict(fixup=FIX+FIX),dict(external="other_"),dict(public_type=b"\1"),dict(group=b"\x0a")):
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(**changes),"convert_",BINDING)

    def test_all_segment_attributes_and_overlays(self):
        for n in range(1,5):
            for byte,value in ((0,0x49 if n==1 else 0x29),(-1,10)):
                with self.subTest(n=n,byte=byte),self.assertRaises(ValueError):extract_relocatable_leaf(changed_segment(n,byte,value),"convert_",BINDING)

    def test_reject_unobserved_extra_bss_segment(self):
        with self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(with_bss=True),"convert_",BINDING)

    def test_comment_order_and_weak_lazy_directives(self):
        for comments in ([],COMMENTS[:-1],COMMENTS+[COMMENTS[-1]],COMMENTS[::-1]):
            with self.subTest(comments=comments),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(comments=comments),"convert_",BINDING)
        for payload in ("80a80101","80a90101"):
            with self.subTest(payload=payload),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(extra=record(0x88,bytes.fromhex(payload))),"convert_",BINDING)

    def test_changed_binding_site_and_external(self):
        for changes in (dict(offset=12),dict(offset=14),dict(symbol="other_")):
            with self.subTest(changes=changes),self.assertRaises(ValueError):extract_relocatable_leaf(uppercase(),"convert_",[dict(BINDING[0],**changes)])

if __name__=="__main__":unittest.main()
