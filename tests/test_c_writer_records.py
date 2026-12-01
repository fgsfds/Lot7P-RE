"""Pin the item writer's repeated externals, split CODE and unrelocated tail."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from omf_leaf import extract_mixed_leaf, mixed32_bindings, WRITE_ITEMS_TEMPLATE
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals

SITES=(22,66,138,147,191,221,275,309)
INDICES=(0,1,2,0,3,4,5,4)
NAMES=tuple("writer%d_" % i for i in range(6))
BINDINGS=[dict(kind="rel32",offset=site,symbol=NAMES[i],define="TARGET%d" % i,
               target_source="src/game/writer%d.asm" % i) for site,i in zip(SITES,INDICES)]
FIRST=bytes.fromhex("a4165601a4425602a48a5603a4935601")
SECOND=bytes.fromhex("a4125604a4305605a4665606a4885605")


def writer(code=WRITE_ITEMS_TEMPLATE,cut1=173,cut2=344,offset2=173,offset3=344,
           batch=3,first=FIRST,second=SECOND,tail_fixup=None,order=None,extra=b""):
    base=absolute(code=code,fixup=None,external="placeholder_",extra=extra)
    old=externals(("placeholder_",))+record(0xa1,b"\1"+bytes(4)+code)
    parts=[externals(NAMES[:batch]),record(0xa1,b"\1"+bytes(4)+code[:cut1]),
           record(0x9d,first),externals(NAMES[batch:]),
           record(0xa1,b"\1"+offset2.to_bytes(4,"little")+code[cut1:cut2]),
           record(0x9d,second),
           record(0xa1,b"\1"+offset3.to_bytes(4,"little")+code[cut2:])]
    if tail_fixup is not None:parts.append(record(0x9d,tail_fixup))
    assert base.count(old)==1
    return base.replace(old,b"".join(parts[i] for i in (order if order is not None else range(len(parts)))))


class WriterRecordTests(unittest.TestCase):
    def test_exact_writer_and_repeated_global_call_binding(self):
        fragment=extract_mixed_leaf(writer(),"convert_",BINDINGS)
        self.assertEqual(fragment.data,WRITE_ITEMS_TEMPLATE)
        bound=fragment.bind({"TARGET%d" % i:-500+i*200 for i in range(6)})
        for site,i in zip(SITES,INDICES):
            self.assertEqual(int.from_bytes(bound[site:site+4],"little",signed=True),-500+i*200-site-4)
        self.assertEqual(bound[-2:],b"\x5e\xc3")

    def test_every_instruction_and_fixup_byte(self):
        for i in range(len(WRITE_ITEMS_TEMPLATE)):
            changed=bytearray(WRITE_ITEMS_TEMPLATE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):
                extract_mixed_leaf(writer(code=bytes(changed)),"convert_",BINDINGS)
        for key,data in (("first",FIRST),("second",SECOND)):
            for i in range(len(data)):
                changed=bytearray(data);changed[i]^=1
                with self.subTest(record=key,byte=i),self.assertRaises(ValueError):
                    extract_mixed_leaf(writer(**{key:bytes(changed)}),"convert_",BINDINGS)

    def test_record_boundaries_order_and_tail_are_pinned(self):
        cases=[dict(cut1=172,offset2=172),dict(cut1=174,offset2=174),
               dict(cut2=343,offset3=343),dict(cut2=345,offset3=345),
               dict(offset2=174),dict(offset3=343),dict(offset3=345),
               dict(batch=2),dict(batch=4),dict(batch=6),
               dict(order=(0,1,3,2,4,5,6)),dict(order=(0,1,2,3,4,6,5)),
               dict(order=(0,1,2,3,4,5)),dict(order=(0,1,2,3,4,5,6,6)),
               dict(tail_fixup=b""),dict(tail_fixup=bytes.fromhex("a4005601")),
               dict(extra=externals(("unused_",))),dict(second=SECOND+SECOND[:4])]
        for options in cases:
            with self.subTest(options=options),self.assertRaises(ValueError):
                extract_mixed_leaf(writer(**options),"convert_",BINDINGS)

    def test_repeated_identity_and_distinct_helpers(self):
        for index in (3,7):
            for key in ("symbol","define","target_source","kind","offset"):
                changed=[dict(item) for item in BINDINGS]
                changed[index][key]=changed[index][key]+1 if key=="offset" else changed[index][key]+"x"
                with self.subTest(index=index,key=key),self.assertRaises(ValueError):
                    mixed32_bindings(changed)
        for key in ("symbol","define","target_source"):
            changed=[dict(item) for item in BINDINGS]
            changed[2][key]=changed[1][key]
            with self.subTest(alias=key),self.assertRaises(ValueError):
                mixed32_bindings(changed)


if __name__=="__main__":unittest.main()
