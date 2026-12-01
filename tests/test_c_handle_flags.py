"""Handle object/DATA contracts; target fixtures stub LE parsing and pinned identities."""
from copy import deepcopy
import hashlib
from pathlib import Path
from types import SimpleNamespace
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c
from omf_leaf import GET_HANDLE_FLAGS_TEMPLATE, Mixed32Binding, Mixed32Fragment, extract_mixed_leaf, mixed32_bindings
from test_c_abs32 import absolute
from test_c_leaf_omf import record
from test_c_split_mixed import externals

EDITION=("retail-1.00","LAART000.DAT")
BINDINGS=[dict(kind=k,offset=o,symbol="call%d_"%i,define="CALL%d"%i,target_source="src/game/data.asm" if i<2 else "src/game/terminal.asm")
          for k,o,i in (("abs32",6,0),("abs32",24,1),("rel32",46,2),("abs32",55,1),("abs32",65,1))]
FIX=bytes.fromhex("e4065601e4185602a42e5603e4375602e4415602")


def leaf(code=GET_HANDLE_FLAGS_TEMPLATE,fixup=FIX):
    return absolute(code=code,fixup=fixup,external="placeholder_").replace(externals(("placeholder_",)),externals(("call0_","call1_","call2_")))


def fixture(count=10120):
    at=91;stored=count+200;pages_count=(stored+4095)//4096
    l=SimpleNamespace(code_pages=2,data_pages=pages_count,final_page_size=stored-(pages_count-1)*4096,data_size=stored+100)
    begin=at+8192;address=begin+count;blob=bytearray(begin+stored)
    initial=[20]+[1,2,2,3,2]+[0]*15
    blob[address:address+84]=b"".join(x.to_bytes(4,"little")for x in initial)
    blob[address+84:address+88]=(count+4).to_bytes(4,"little")
    p=[[]for _ in range(2+pages_count)];site=8192+count+84;p[site//4096].append((site%4096,2,count+4,2))
    m=dict(format=1,assemblies=[dict(source="src/game/runtime_file_and_opl_data.asm")],images=[dict(version=EDITION[0],program=EDITION[1],size=len(blob),sha256="",pieces=[dict(assembly=0,start=0,size=116,offset=address-28)])])
    return blob,m,l,p,at


def resolve(args,seal=True):
    blob,m,l,p,at=args;digest=hashlib.sha256(blob).hexdigest()
    if seal:m["images"][0].update(sha256=digest,size=len(blob))
    with patch.dict(qualify_c.TARGETS,{EDITION:digest}),patch.object(qualify_c,"parse",return_value=(l,p,at)):
        return qualify_c.runtime_handle_targets(blob,m,*EDITION)


class HandleObjectTests(unittest.TestCase):
    def test_complete_object_and_every_code_fixup_byte(self):
        f=extract_mixed_leaf(leaf(),"convert_",BINDINGS)
        bound=f.bind({"CALL0":10120,"CALL1":10204,"CALL2":-161})
        for site in (24,55,65):self.assertEqual(int.from_bytes(bound[site:site+4],"little"),10204)
        self.assertEqual(50+int.from_bytes(bound[46:50],"little",signed=True),-161)
        for i in range(75):
            bad=bytearray(GET_HANDLE_FLAGS_TEMPLATE);bad[i]^=1
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(leaf(code=bytes(bad)),"convert_",BINDINGS)
        for i in range(len(FIX)):
            bad=bytearray(FIX);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(leaf(fixup=bytes(bad)),"convert_",BINDINGS)
        for bad in (b"",FIX[:-4],FIX+FIX[:4]):
            with self.assertRaises(ValueError):extract_mixed_leaf(leaf(fixup=bad),"convert_",BINDINGS)

    def test_operand_groups_and_global_source_identity(self):
        for index in (1,3,4):
            for key in ("symbol","define","target_source"):
                bad=[dict(x)for x in BINDINGS];bad[index][key]="different"
                with self.subTest(index=index,key=key),self.assertRaises(ValueError):mixed32_bindings(bad)
        for key in ("symbol","define"):
            bad=[dict(x)for x in BINDINGS];bad[0][key]=bad[1][key]
            with self.assertRaises(ValueError):mixed32_bindings(bad)
        for index in range(5):
            bad=[dict(x)for x in BINDINGS];bad[index]["kind"]="rel32" if index!=2 else "abs32"
            with self.assertRaises(ValueError):mixed32_bindings(bad)


class HandleTargetTests(unittest.TestCase):
    def test_four_independent_coordinate_pairs(self):
        for count in (10120,10020,18488,18720):
            self.assertEqual(resolve(fixture(count)),{"HANDLE_TABLE_COUNT":(count,2),"HANDLE_FLAGS_POINTER":(count+84,2)})

    def test_all_initial_bytes_pointer_tuple_and_intersections(self):
        blob,m,l,p,at=fixture();address=at+8192+10120
        for i in range(88):
            bad=bytearray(blob);bad[address+i]^=1
            with self.subTest(byte=i),self.assertRaises(ValueError):resolve((bad,deepcopy(m),l,p,at))
        site=8192+10120+84;page=site//4096;original=p[page][0]
        for replacement in ([],[original,original],[(original[0],1,original[2],2)],[(original[0],2,original[2],4)],[(original[0]-1,2,original[2],2)]):
            pages=deepcopy(p);pages[page]=replacement
            with self.subTest(relocations=replacement),self.assertRaises(ValueError):resolve((blob,deepcopy(m),l,pages,at))
        for delta in (-3,-1,0,83):
            pages=deepcopy(p);offset=8192+10120+delta;pages[offset//4096].append((offset%4096,2,0,2))
            with self.subTest(write=delta),self.assertRaises(ValueError):resolve((blob,deepcopy(m),l,pages,at))

    def test_manifest_bounds_alignment_and_width_are_pinned(self):
        args=fixture();blob,m,l,p,at=args;resolve(args)
        for mutate in (lambda x:x.update(format=2),lambda x:x["images"].append(deepcopy(x["images"][0])),
                       lambda x:x["images"][0].update(sha256="0"*64),lambda x:x["images"][0].update(size=1),
                       lambda x:x["assemblies"][0].update(source="src/game/other.asm"),
                       lambda x:x["images"][0]["pieces"].append(deepcopy(x["images"][0]["pieces"][0])),
                       lambda x:x["images"][0]["pieces"][0].update(start=29),lambda x:x["images"][0]["pieces"][0].update(size=115),
                       lambda x:x["images"][0]["pieces"][0].update(offset=0)):
            bad=deepcopy(m);mutate(bad)
            with self.subTest(manifest=bad),self.assertRaises(ValueError):resolve((blob,bad,l,p,at),seal=False)
        for values in (dict(data_pages=0),dict(final_page_size=0),dict(final_page_size=4097),dict(data_size=100)):
            layout=SimpleNamespace(**dict(vars(l),**values))
            with self.subTest(layout=values),self.assertRaises(ValueError):resolve((blob,deepcopy(m),layout,p,at))
        with self.assertRaises(ValueError):resolve((blob[:-1],deepcopy(m),l,p,at))
        for count in (10121,65536):
            with self.subTest(count=count),self.assertRaises(ValueError):resolve(fixture(count))

    def test_grouped_pointer_and_canonical_data_symbols(self):
        symbols={"HANDLE_TABLE_COUNT":"_lot7p_handle_table_count","HANDLE_FLAGS_POINTER":"_lot7p_handle_flags"}
        bindings=tuple(Mixed32Binding(kind="abs32",offset=o,symbol=symbols[d],define=d,target_source="src/game/runtime_file_and_opl_data.asm")for o,d in ((6,"HANDLE_TABLE_COUNT"),(24,"HANDLE_FLAGS_POINTER"),(55,"HANDLE_FLAGS_POINTER"),(65,"HANDLE_FLAGS_POINTER")))
        fields=[dict(symbol=d,target=2,width=2,delta=None,sites=sites)for d,sites in (("HANDLE_TABLE_COUNT",[6]),("HANDLE_FLAGS_POINTER",[24,55,65]))]
        edition={"values":{"HANDLE_TABLE_COUNT":10120,"HANDLE_FLAGS_POINTER":10204}}
        with patch.object(qualify_c,"runtime_handle_targets",return_value={"HANDLE_TABLE_COUNT":(10120,2),"HANDLE_FLAGS_POINTER":(10204,2)})as target:
            out=qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(75),bindings),{"fields":fields},edition,None,0,*EDITION,{},b"reference")
            self.assertEqual(out[0],{6:(2,10120,2),24:(2,10204,2),55:(2,10204,2),65:(2,10204,2)});self.assertEqual(target.call_count,1)
            bad=list(bindings);bad[0]=Mixed32Binding(kind="abs32",offset=6,symbol="_wrong",define="HANDLE_TABLE_COUNT",target_source="src/game/runtime_file_and_opl_data.asm")
            with self.assertRaises(ValueError):qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(75),tuple(bad)),{"fields":fields},edition,None,0,*EDITION,{},b"reference")
            wrong=deepcopy(fields);wrong[1]["width"]=4
            with self.assertRaises(ValueError):qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(75),bindings),{"fields":wrong},edition,None,0,*EDITION,{},b"reference")


if __name__=="__main__":unittest.main()
