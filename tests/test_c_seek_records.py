"""Pin the seek routine's repeated calls and relocated final CODE record."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import extract_mixed_leaf,mixed32_bindings,SEEK_STREAM_TEMPLATE
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals

SITES=(38,43,72,108,133,152,195,258,275,321,367)
INDICES=(0,1,0,2,3,4,5,2,6,2,2)
NAMES=tuple("seek%d_" % i for i in range(7))
BINDINGS=[dict(kind="rel32",offset=site,symbol=NAMES[i],define="TARGET%d" % i,
               target_source="src/game/seek%d.asm" % i) for site,i in zip(SITES,INDICES)]
FIRST=bytes.fromhex("a4265601a42b5602a4485601a46c5603a4855604a4985605")
SECOND=bytes.fromhex("a4185606a4575603a4685607a4965603")
THIRD=bytes.fromhex("a4155603")


def seek_leaf(code=SEEK_STREAM_TEMPLATE,cut1=171,cut2=346,offset2=171,offset3=346,
              batch=5,first=FIRST,second=SECOND,third=THIRD,order=None,extra=b""):
    base=absolute(code=code,fixup=None,external="placeholder_",extra=extra)
    old=externals(("placeholder_",))+record(0xa1,b"\1"+bytes(4)+code)
    parts=[externals(NAMES[:batch]),record(0xa1,b"\1"+bytes(4)+code[:cut1]),
           record(0x9d,first),externals(NAMES[batch:]),
           record(0xa1,b"\1"+offset2.to_bytes(4,"little")+code[cut1:cut2]),
           record(0x9d,second),record(0xa1,b"\1"+offset3.to_bytes(4,"little")+code[cut2:]),
           record(0x9d,third)]
    assert base.count(old)==1
    return base.replace(old,b"".join(parts[i] for i in (order if order is not None else range(8))))


class SeekRecordTests(unittest.TestCase):
    def test_exact_seek_all_repeated_calls_and_final_fixup(self):
        fragment=extract_mixed_leaf(seek_leaf(),"convert_",BINDINGS)
        self.assertEqual(fragment.data,SEEK_STREAM_TEMPLATE)
        bound=fragment.bind({"TARGET%d" % i:-700+i*200 for i in range(7)})
        for site,i in zip(SITES,INDICES):
            self.assertEqual(int.from_bytes(bound[site:site+4],"little",signed=True),-700+i*200-site-4)
        with self.assertRaisesRegex(ValueError,"OMF external sites/symbols differ"):
            extract_mixed_leaf(seek_leaf(order=tuple(range(7))),"convert_",BINDINGS)

    def test_every_code_and_fixup_byte(self):
        for i in range(len(SEEK_STREAM_TEMPLATE)):
            changed=bytearray(SEEK_STREAM_TEMPLATE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):
                extract_mixed_leaf(seek_leaf(code=bytes(changed)),"convert_",BINDINGS)
        for key,data in (("first",FIRST),("second",SECOND),("third",THIRD)):
            for i in range(len(data)):
                changed=bytearray(data);changed[i]^=1
                with self.subTest(record=key,byte=i),self.assertRaises(ValueError):
                    extract_mixed_leaf(seek_leaf(**{key:bytes(changed)}),"convert_",BINDINGS)

    def test_chunks_batches_and_fixup_contexts(self):
        cases=[dict(cut1=170,offset2=170),dict(cut1=172,offset2=172),
               dict(cut2=345,offset3=345),dict(cut2=347,offset3=347),
               dict(offset2=172),dict(offset3=345),dict(offset3=347),
               dict(batch=4),dict(batch=6),dict(batch=7),
               dict(order=(0,1,3,2,4,5,6,7)),dict(order=(0,1,2,3,4,6,5,7)),
               dict(order=(0,1,2,3,4,5,7,6)),dict(order=(0,1,2,3,4,5,6,7,7)),
               dict(third=THIRD+THIRD),dict(third=b""),
               dict(extra=externals(("unused_",))),
               dict(second=bytes.fromhex("a4c35606a4025603a4135607a4415603"))]
        for options in cases:
            with self.subTest(options=options),self.assertRaises(ValueError):
                extract_mixed_leaf(seek_leaf(**options),"convert_",BINDINGS)

    def test_repeated_identities_and_distinct_helpers(self):
        for index in (2,7,9,10):
            for key in ("symbol","define","target_source","kind","offset"):
                changed=[dict(item) for item in BINDINGS]
                changed[index][key]=changed[index][key]+1 if key=="offset" else changed[index][key]+"x"
                with self.subTest(index=index,key=key),self.assertRaises(ValueError):
                    mixed32_bindings(changed)
        for key in ("symbol","define","target_source"):
            changed=[dict(item) for item in BINDINGS]
            changed[4][key]=changed[1][key]
            with self.subTest(alias=key),self.assertRaises(ValueError):
                mixed32_bindings(changed)


if __name__=="__main__":unittest.main()
