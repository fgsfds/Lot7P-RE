"""Preserve the wide helper's incoming branches to the C-replaced narrow return."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from verify import ENGINE_HELPER_LAYOUTS

ROOT=Path(__file__).resolve().parents[1]
NASM=os.environ.get("LOT7P_TEST_NASM")or shutil.which("nasm")


class FarStringTailTests(unittest.TestCase):
    @unittest.skipUnless(NASM,"set LOT7P_TEST_NASM to verify the shared far-string return")
    def test_all_editions_preserve_shared_return_and_saved_frame(self):
        narrow=next(r for r in ENGINE_HELPER_LAYOUTS if r["source"]=="shared_library_2e0d3")
        wide=next(r for r in ENGINE_HELPER_LAYOUTS if r["source"]=="shared_library_2e0f5")
        with TemporaryDirectory(prefix="lot7p-far-string-tail-")as temporary:
            directory=Path(temporary)
            for index,e in enumerate(narrow["editions"]):
                w=next(x for x in wide["editions"]if(x["version"],x["name"])==(e["version"],e["name"]))
                self.assertEqual(narrow["offset"]+e.get("offset_delta",0)+34,wide["offset"]+w.get("offset_delta",0))
                self.assertEqual(w["calls"]["FUNCTION_2E0F1"],-4)
                codes=[]
                for row,edition in ((narrow,e),(wide,w)):
                    source=ROOT/"src/game"/(row["source"]+".asm");output=directory/(row["source"]+str(index)+".bin")
                    definitions=dict(edition.get("calls",{}),**edition.get("values",{}),**edition.get("defines",{}))
                    subprocess.run([str(Path(NASM).resolve()),"-f","bin","-I",source.parent.as_posix()+"/",*["-D"+key+"="+str(value)for key,value in definitions.items()],str(source),"-o",str(output)],check=True,capture_output=True)
                    codes.append(output.read_bytes())
                a,b=codes;self.assertEqual(len(a),34);self.assertEqual(len(b),33)
                self.assertEqual(a[:3],b"\x51\x56\x06");self.assertEqual(b[:3],a[:3])
                self.assertEqual(a[30:],b"\x07\x5e\x59\xc3")
                for site in (24,28):
                    self.assertEqual(b[site],0x74)
                    target=34+site+2+int.from_bytes(b[site+1:site+2],"little",signed=True)
                    self.assertEqual(target,30)


if __name__=="__main__":unittest.main()
