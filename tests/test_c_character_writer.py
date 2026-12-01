"""Pin the complete writer body, repeated call identities and OMF records."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import CHARACTER_WRITER_TEMPLATE, extract_leaf, extract_mixed_leaf, mixed32_bindings
from test_c_mixed32 import wrapper
from test_c_leaf_omf import record

CODE = CHARACTER_WRITER_TEMPLATE
SITES = (11, 44, 94, 138)
NAMES = ("errno_", "allocate_", "flush_")
INDICES = (0, 1, 2, 2)
BINDINGS = [dict(kind="rel32", offset=site, symbol=NAMES[index], define="CALL%d" % index,
                 target_source="src/game/call%d.asm" % index) for site,index in zip(SITES,INDICES)]
COMMENTS = [bytes.fromhex(value) for value in ("80a1", "809b33734f63", "80fe44010243", "80fe4f01", "809f6d6174683372")]
FIXUP = bytes.fromhex("a40b5601a42c5602a45e5603a48a5603")

def writer_object(comments=COMMENTS, **changes):
    args = dict(code=CODE, fixup=FIXUP, symbols=NAMES)
    args.update(changes)
    blob = wrapper(**args)
    result, at, segment = [], 0, 0
    while at < len(blob):
        length = int.from_bytes(blob[at+1:at+3], "little") + 3
        data = blob[at+3:at+length-1]
        if blob[at] == 0x99:
            segment += 1
            data = bytes([0x29 if segment == 1 else 0xa9]) + data[1:]
        result.append(record(blob[at], data))
        if at == 0:
            result.extend(record(0x88, value) for value in comments)
        at += length
    return b"".join(result)

def segment_change(number, byte, value):
    blob = writer_object()
    result,at,segment=[],0,0
    while at < len(blob):
        length=int.from_bytes(blob[at+1:at+3],"little")+3
        data=bytearray(blob[at+3:at+length-1])
        if blob[at]==0x99:
            segment+=1
            if segment==number:data[byte]=value
        result.append(record(blob[at],bytes(data)));at+=length
    return b"".join(result)

class CharacterWriterRecordsTests(unittest.TestCase):
    def test_complete_template_and_four_bound_calls(self):
        fragment=extract_mixed_leaf(writer_object(),"convert_",BINDINGS)
        targets={"CALL0":-100,"CALL1":500,"CALL2":900}
        bound=fragment.bind(targets)
        self.assertEqual(len(bound),153)
        for site,index in zip(SITES,INDICES):
            self.assertEqual(site+4+int.from_bytes(bound[site:site+4],"little",signed=True),targets["CALL%d"%index])
        self.assertEqual(fragment.data,CODE)
        with self.assertRaises(ValueError):extract_leaf(writer_object(),"convert_")

    def test_every_instruction_addend_and_fixup_byte_is_pinned(self):
        for site in range(len(CODE)):
            changed=bytearray(CODE);changed[site]^=1
            with self.subTest(code=site),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(code=bytes(changed)),"convert_",BINDINGS)
        for site in range(len(FIXUP)):
            changed=bytearray(FIXUP);changed[site]^=1
            with self.subTest(fixup=site),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(fixup=bytes(changed)),"convert_",BINDINGS)
        for changes in (dict(code=CODE[:-1]),dict(code=CODE+b"\x90"),dict(fixup=FIXUP[:-4]),dict(fixup=FIXUP+FIXUP[-4:]),dict(fixup=None)):
            with self.subTest(changes=changes),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(**changes),"convert_",BINDINGS)

    def test_repeated_identity_and_distinct_helpers(self):
        for key in ("symbol","define","target_source"):
            changed=[dict(item) for item in BINDINGS];changed[3][key]="different"
            with self.subTest(key=key),self.assertRaises(ValueError):mixed32_bindings(changed)
            for a,b in ((0,1),(0,2),(1,2)):
                changed=[dict(item) for item in BINDINGS];changed[a][key]=changed[b][key]
                with self.subTest(key=key,alias=(a,b)),self.assertRaises(ValueError):mixed32_bindings(changed)
        for i in range(4):
            for key,value in (("offset",SITES[i]+1),("kind","abs32")):
                changed=[dict(item) for item in BINDINGS];changed[i][key]=value
                with self.subTest(i=i,key=key),self.assertRaises(ValueError):mixed32_bindings(changed)

    def test_reject_weak_lazy_missing_duplicate_and_changed_comments(self):
        for payload in (bytes.fromhex("80a80301"), bytes.fromhex("80a90301")):
            # Linker weak/lazy external index3 must not alias/fall back to index1.
            with self.subTest(payload=payload),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(extra=record(0x88,payload)),"convert_",BINDINGS)
        for comments in (COMMENTS[:-1],COMMENTS+[COMMENTS[-1]],COMMENTS[::-1],[]):
            with self.subTest(comments=comments),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(comments=comments),"convert_",BINDINGS)
        for i,payload in enumerate(COMMENTS):
            for site in range(len(payload)):
                changed=bytearray(payload);changed[site]^=1
                comments=list(COMMENTS);comments[i]=bytes(changed)
                with self.subTest(comment=i,site=site),self.assertRaises(ValueError):
                    extract_mixed_leaf(writer_object(comments=comments),"convert_",BINDINGS)

    def test_segment_attributes_overlays_publics_and_external_order(self):
        for segment in range(1,6):
            for attr in ((0x49,0xa9) if segment==1 else (0x29,0x89)):
                with self.subTest(segment=segment,attribute=attr),self.assertRaises(ValueError):
                    extract_mixed_leaf(segment_change(segment,0,attr),"convert_",BINDINGS)
            with self.subTest(segment=segment,overlay=10),self.assertRaises(ValueError):
                extract_mixed_leaf(segment_change(segment,-1,10),"convert_",BINDINGS)
        for changes in (dict(symbols=NAMES[::-1]),dict(symbols=NAMES+("unused_",)),dict(group=b"\x0a"),dict(public_type=b"\x01"),dict(extra=record(0xb0,b"\0"))):
            with self.subTest(changes=changes),self.assertRaises(ValueError):
                extract_mixed_leaf(writer_object(**changes),"convert_",BINDINGS)

if __name__=="__main__":unittest.main()
