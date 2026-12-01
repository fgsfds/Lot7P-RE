"""Object contracts for packed runtime-global users; no DOS behavior is executed."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from omf_leaf import extract_mixed_leaf,mixed32_bindings,PARSE_MODE_TEMPLATE,FLUSH_MASKED_TEMPLATE,CLOSE_INTERNAL_TEMPLATE
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals

MODE=[dict(kind=k,offset=s,symbol="call%d_"%i,define="CALL%d"%i,target_source="src/game/call%d.asm"%i)
      for k,s,i in (("rel32",18,0),("rel32",38,1),("abs32",83,2),("abs32",135,2))]
MODE_FIX=bytes.fromhex("a4125601a4265602e4535603e4875603")


def mode_leaf(code=PARSE_MODE_TEMPLATE,cut=172,offset=172,fixup=MODE_FIX,order=None):
    base=absolute(code=code,fixup=None,external="placeholder_")
    old=externals(("placeholder_",))+record(0xa1,b"\1"+bytes(4)+code)
    parts=[externals(("call0_","call1_","call2_")),record(0xa1,b"\1"+bytes(4)+code[:cut]),
           record(0x9d,fixup),record(0xa1,b"\1"+offset.to_bytes(4,"little")+code[cut:])]
    return base.replace(old,b"".join(parts[i]for i in (order if order is not None else range(4))))


def single_leaf(code,sites):
    names=tuple("call%d_"%i for i in range(len(sites)))
    bindings=[dict(kind=k,offset=s,symbol=names[i],define="CALL%d"%i,target_source="src/game/call%d.asm"%i)for i,(k,s)in enumerate(sites)]
    fixup=b"".join(bytes((0xe4 if k=="abs32" else 0xa4,s,0x56,i+1))for i,(k,s)in enumerate(sites))
    base=absolute(code=code,fixup=fixup,external="placeholder_")
    return base.replace(externals(("placeholder_",)),externals(names)),bindings,fixup


class StreamGlobalObjectTests(unittest.TestCase):
    def test_complete_parser_and_single_global_users(self):
        f=extract_mixed_leaf(mode_leaf(),"convert_",MODE)
        b=f.bind(dict(CALL0=300,CALL1=400,CALL2=10000))
        for site in (83,135):self.assertEqual(int.from_bytes(b[site:site+4],"little"),10000)
        for code,sites in ((FLUSH_MASKED_TEMPLATE,(("abs32",7),("rel32",31))),
                (CLOSE_INTERNAL_TEMPLATE,tuple(("abs32" if i==0 else "rel32",s)for i,s in enumerate((13,57,66,83,91,107,133,141))))):
            blob,bindings,fixup=single_leaf(code,sites)
            f=extract_mixed_leaf(blob,"convert_",bindings)
            self.assertEqual(f.data,code)
            bound=f.bind({"CALL%d"%i:10000+i*100 for i in range(len(sites))})
            self.assertEqual(int.from_bytes(bound[sites[0][1]:sites[0][1]+4],"little"),10000)
            for i in range(len(code)):
                changed=bytearray(code);changed[i]^=1
                bad,_,_=single_leaf(bytes(changed),sites)
                with self.subTest(size=len(code),byte=i),self.assertRaises(ValueError):
                    extract_mixed_leaf(bad,"convert_",bindings)
            for i in range(len(fixup)):
                changed=bytearray(fixup);changed[i]^=1
                with self.subTest(size=len(code),fixup=i),self.assertRaises(ValueError):
                    extract_mixed_leaf(blob.replace(record(0x9d,fixup),record(0x9d,bytes(changed))),"convert_",bindings)

    def test_parser_code_fixups_and_tail_are_pinned(self):
        for i in range(len(PARSE_MODE_TEMPLATE)):
            changed=bytearray(PARSE_MODE_TEMPLATE);changed[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):
                extract_mixed_leaf(mode_leaf(code=bytes(changed)),"convert_",MODE)
        for i in range(len(MODE_FIX)):
            changed=bytearray(MODE_FIX);changed[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):
                extract_mixed_leaf(mode_leaf(fixup=bytes(changed)),"convert_",MODE)
        for options in (dict(cut=171,offset=171),dict(cut=173,offset=173),dict(offset=171),
                        dict(order=(0,1,3,2)),dict(order=(0,1,2)),dict(order=(0,1,2,3,2))):
            with self.subTest(options=options),self.assertRaises(ValueError):
                extract_mixed_leaf(mode_leaf(**options),"convert_",MODE)

    def test_parser_repeated_global_identity_and_distinct_helpers(self):
        for key in ("symbol","define","target_source","kind","offset"):
            changed=[dict(i)for i in MODE];changed[3][key]=changed[3][key]+1 if key=="offset" else changed[3][key]+"x"
            with self.subTest(key=key),self.assertRaises(ValueError):mixed32_bindings(changed)
        for key in ("symbol","define","target_source"):
            changed=[dict(i)for i in MODE];changed[1][key]=changed[0][key]
            with self.subTest(alias=key),self.assertRaises(ValueError):mixed32_bindings(changed)


if __name__=="__main__":unittest.main()
