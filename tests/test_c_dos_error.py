"""Exact DOS-error records and independent anchors; LE parsing/identities are stubbed."""
from copy import deepcopy
import hashlib
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import qualify_c
from omf_leaf import SET_DOS_ERROR_TEMPLATE, Mixed32Binding, Mixed32Fragment, extract_mixed_leaf
from test_c_stream_global_records import single_leaf
from test_c_leaf_omf import record
from test_c_handle_flags import fixture as handle_fixture, EDITION

TABLE=bytes.fromhex("000901010b06040505050203ffff0708060801ff")


def fixture(count=10120,slot=968488):
    blob,m,l,p,at=handle_fixture(count);l.data_size=slot+100
    data_start=at+8192;major=count-30;table=count-24
    m["assemblies"] += [dict(source="src/game/sound_driver_data.asm"),dict(source="src/game/runtime_entry.asm"),dict(source="src/game/dos_error_address.asm")]
    m["images"][0]["pieces"] += [dict(assembly=1,start=0,size=2044,offset=data_start+major-2042),
                                 dict(assembly=2,start=0,size=174,offset=at+100),
                                 dict(assembly=3,start=0,size=6,offset=at+400)]
    blob[data_start+table:data_start+table+20]=TABLE
    writer=at+250;getter=at+400
    blob[writer:writer+24]=bytes.fromhex("bb524148502bc0b430cd21a2")+major.to_bytes(4,"little")+bytes.fromhex("8825")+(major+1).to_bytes(4,"little")+bytes.fromhex("8bc8")
    blob[getter:getter+6]=b"\xb8"+slot.to_bytes(4,"little")+b"\xc3"
    p[0] += [(262,2,major,2),(268,2,major+1,2),(401,2,slot,4)]
    l.code_size=8192
    return blob,m,l,p,at


def resolve(args,seal=True):
    blob,m,l,p,at=args;digest=hashlib.sha256(blob).hexdigest()
    if seal:m["images"][0].update(size=len(blob),sha256=digest)
    with patch.dict(qualify_c.TARGETS,{EDITION:digest}),patch.object(qualify_c,"parse",return_value=(l,p,at)):
        return qualify_c.runtime_dos_error_targets(blob,m,*EDITION)


class DosErrorTests(unittest.TestCase):
    def test_complete_object_and_every_code_fixup_byte(self):
        sites=(("abs32",10),("abs32",24),("abs32",70),("rel32",89))
        blob,bindings,fixup=single_leaf(SET_DOS_ERROR_TEMPLATE,sites)
        f=extract_mixed_leaf(blob,"convert_",bindings)
        b=f.bind({"CALL0":968488,"CALL1":10090,"CALL2":10096,"CALL3":-33849})
        self.assertEqual(int.from_bytes(b[10:14],"little"),968488)
        self.assertEqual(93+int.from_bytes(b[89:93],"little",signed=True),-33849)
        for i in range(103):
            bad=bytearray(SET_DOS_ERROR_TEMPLATE);bad[i]^=1;obj,_,_=single_leaf(bytes(bad),sites)
            with self.subTest(code=i),self.assertRaises(ValueError):extract_mixed_leaf(obj,"convert_",bindings)
        for i in range(len(fixup)):
            bad=bytearray(fixup);bad[i]^=1
            with self.subTest(fixup=i),self.assertRaises(ValueError):extract_mixed_leaf(blob.replace(record(0x9d,fixup),record(0x9d,bytes(bad))),"convert_",bindings)

    def test_four_independent_coordinate_sets(self):
        for count,slot in ((10120,968488),(10020,970168),(18488,978488),(18720,978916)):
            self.assertEqual(resolve(fixture(count,slot)),{"DOS_ERROR_VALUE":(slot,4),"DOS_MAJOR_VERSION":(count-30,2),"DOS_ERROR_TABLE":(count-24,2)})

    def test_each_table_version_writer_and_getter_byte_is_pinned(self):
        blob,m,l,p,at=fixture();base=at+8192
        for address,size in ((base+10096,20),(base+10090,2),(at+250,24),(at+400,6)):
            for i in range(size):
                bad=bytearray(blob);bad[address+i]^=1
                with self.subTest(address=address,byte=i),self.assertRaises(ValueError):resolve((bad,deepcopy(m),l,p,at))

    def test_anchor_relocations_bss_bounds_and_intersections(self):
        args=fixture();blob,m,l,p,at=args;original=p[0][:]
        for site in (262,268,401):
            for change in ("missing","duplicate","object","width","shift"):
                pages=deepcopy(p);entry=next(x for x in original if x[0]==site)
                pages[0]=[x for x in pages[0]if x[0]!=site]
                if change=="duplicate":pages[0]+=[entry,entry]
                if change=="object":pages[0].append((site,1,entry[2],entry[3]))
                if change=="width":pages[0].append((site,2,entry[2],2 if entry[3]==4 else 4))
                if change=="shift":pages[0].append((site-1,2,entry[2],entry[3]))
                with self.subTest(site=site,change=change),self.assertRaises(ValueError):resolve((blob,deepcopy(m),l,pages,at))
        for slot in (10000,968489):
            with self.subTest(slot=slot),self.assertRaises(ValueError):resolve(fixture(slot=slot))
        blob,m,l,p,at=fixture();l.data_size=968491
        with self.assertRaises(ValueError):resolve((blob,m,l,p,at))
        blob,m,l,p,at=fixture()
        for pos in (8192+10096-3,8192+10090,250-3):
            pages=deepcopy(p);pages[pos//4096].append((pos%4096,2,0,2))
            with self.subTest(write=pos),self.assertRaises(ValueError):resolve((blob,deepcopy(m),l,pages,at))

    def test_missing_duplicate_or_shifted_canonical_placements(self):
        args=fixture();blob,m,l,p,at=args;resolve(args)
        for index in (1,2,3):
            for change in ("missing","duplicate","offset","short"):
                bad=deepcopy(m);pieces=bad["images"][0]["pieces"]
                if change=="missing":pieces.pop(index)
                elif change=="duplicate":pieces.append(deepcopy(pieces[index]))
                elif change=="offset":pieces[index]["offset"]+=1
                else:pieces[index]["size"]-=1
                with self.subTest(piece=index,change=change),self.assertRaises(ValueError):resolve((blob,bad,l,p,at))

    def test_mixed_data_anchor_symbols_and_record_widths(self):
        targets={"DOS_ERROR_VALUE":(968488,4),"DOS_MAJOR_VERSION":(10090,2),"DOS_ERROR_TABLE":(10096,2)}
        bindings=tuple(Mixed32Binding(kind="abs32",offset=site,symbol=qualify_c.DOS_ERROR_ANCHORS[d][0],define=d,target_source=qualify_c.DOS_ERROR_ANCHORS[d][1])for site,d in ((10,"DOS_ERROR_VALUE"),(24,"DOS_MAJOR_VERSION"),(70,"DOS_ERROR_TABLE")))
        fields=[dict(symbol=b.define,target=2,width=targets[b.define][1],delta=None,sites=[b.offset])for b in bindings]
        edition={"values":{k:v[0]for k,v in targets.items()}}
        def call(bs=bindings,fs=fields):return qualify_c.mixed_leaf_targets(Mixed32Fragment(bytes(103),bs),{"fields":fs},edition,None,0,*EDITION,{},b"reference")
        with patch.object(qualify_c,"runtime_dos_error_targets",return_value=targets)as anchor:
            out=call();self.assertEqual(anchor.call_count,1);self.assertEqual(out[0],{10:(2,968488,4),24:(2,10090,2),70:(2,10096,2)})
            for index in range(3):
                b=bindings[index]
                for key,value in (("symbol","_wrong"),("target_source","src/game/other.asm"),("kind","rel32")):
                    bad=list(bindings);bad[index]=Mixed32Binding(**dict(vars(b),**{key:value}))
                    with self.subTest(index=index,key=key),self.assertRaises(ValueError):call(tuple(bad))
            bad=deepcopy(fields);bad[0]["width"]=2
            with self.assertRaises(ValueError):call(fs=bad)


if __name__=="__main__":unittest.main()
