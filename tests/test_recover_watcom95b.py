"""Recovery validation uses synthetic media/tools and a stubbed DOSBox process."""
from contextlib import ExitStack
from io import BytesIO
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import zipfile
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import recover_watcom95b as r


class RecoveryTests(unittest.TestCase):
    def setUp(self):
        self.temporary=TemporaryDirectory(prefix="lot7p-recover95-")
        self.addCleanup(self.temporary.cleanup)
        self.root=Path(self.temporary.name)
        stream=BytesIO()
        with zipfile.ZipFile(stream,"w")as z:
            for name in r.MEDIA:z.writestr(name,b"payload")
            z.writestr("../../escape.txt",b"unused archive member")
        self.archive=self.root/"media.zip";self.archive.write_bytes(stream.getvalue())
        self.wpack=self.root/"wpack.exe";self.wpack.write_bytes(b"unpacker")
        self.dosbox=self.root/"dosbox.exe";self.dosbox.write_bytes(b"emulator")
        self.output=self.root/"recovered"
        self.compiler=b"compiler95b";self.runtime=b"runtime95b"
        self.base=b"basepatcher";self.patched=b"patchedpatcher"
        self.calls=[];self.bad_output=None;self.fail_unpack=False
        self.patches=ExitStack();self.addCleanup(self.patches.close)
        for name,value in dict(ARCHIVE_SHA256=r.sha256(stream.getvalue()),WPACK_SHA256=r.sha256(b"unpacker"),BASE_PATCHER_SHA256=r.sha256(self.base),PATCHED_PATCHER_SHA256=r.sha256(self.patched),TOOL_HASHES={"dosbox.exe":r.sha256(b"emulator")},LEGACY_TOOL_HASHES={"wcc386.exe":r.sha256(self.compiler),"dos4gw.exe":r.sha256(self.runtime)}).items():
            self.patches.enter_context(patch.object(r,name,value))
        self.child=self.patches.enter_context(patch.object(r.subprocess,"run",side_effect=self.emulate))

    def emulate(self,command,**kwargs):
        stage=Path(command[command.index("-conf")+1]).parent
        phase=command[-1].split()[1].split('.')[0].upper()
        self.calls.append(phase)
        self.assertEqual(kwargs["env"]["SDL_VIDEODRIVER"],"dummy")
        self.assertEqual(kwargs["env"]["SDL_AUDIODRIVER"],"dummy")
        self.assertTrue(kwargs["check"]);self.assertEqual(kwargs["timeout"],120)
        self.assertFalse(kwargs.get("shell",False))
        self.assertIn("-noconsole",command)
        batch=(stage/(phase+".BAT")).read_text()
        if phase=="UNPACK":
            self.assertEqual(self.calls,["UNPACK"])
            (stage/"BPATCH.EXE").write_bytes(self.base)
        else:
            self.assertEqual(self.calls,["UNPACK","PATCH"])
            for action in ("bpatch0 -p BPATCHB.A","bpatch -p WCC386D.A","bpatch -p DOS4GW.A","bpatch -p WCC386D.B","bpatch -p DOS4GW.B"):self.assertIn(action,batch)
            (stage/"BPATCH.EXE").write_bytes(b"wrong"if self.bad_output=="patcher"else self.patched)
            (stage/"wcc386.exe").write_bytes(b"wrong"if self.bad_output=="compiler"else self.compiler)
            (stage/"dos4gw.exe").write_bytes(b"wrong"if self.bad_output=="runtime"else self.runtime)
        (stage/(phase+".ST")).write_text("FAILED"if self.fail_unpack else"OK")
        return SimpleNamespace(returncode=0)

    def recover(self):
        return r.recover(self.archive,self.wpack,self.dosbox,self.output)

    def test_complete_receipt_serial_phases_and_exact_outputs(self):
        receipt=self.recover()
        self.assertEqual(self.calls,["UNPACK","PATCH"])
        self.assertEqual((self.output/"binw/wcc386.exe").read_bytes(),self.compiler)
        self.assertEqual((self.output/"binw/dos4gw.exe").read_bytes(),self.runtime)
        self.assertEqual(json.loads((self.output/"RECOVERY.JSON").read_text()),receipt)
        self.assertFalse((self.root/"escape.txt").exists())

    def test_existing_output_is_never_replaced(self):
        self.output.mkdir();sentinel=self.output/"keep";sentinel.write_text("keep")
        with self.assertRaisesRegex(ValueError,"fresh"):self.recover()
        self.assertEqual(sentinel.read_text(),"keep");self.child.assert_not_called()

    def test_dangling_output_link_is_rejected_before_resolution(self):
        # Stub lstat to represent an existing dangling link without requiring
        # Windows symlink privileges. Resolution and execution must not occur.
        import stat
        with patch.object(Path,"lstat",return_value=SimpleNamespace(st_mode=stat.S_IFLNK)),patch.object(Path,"resolve",side_effect=AssertionError("resolved an existing link")),self.assertRaisesRegex(ValueError,"fresh"):
            self.recover()
        self.child.assert_not_called();self.assertFalse(self.output.exists())

    def test_bad_input_hashes_fail_before_output_or_execution(self):
        for path in (self.archive,self.wpack,self.dosbox):
            original=path.read_bytes();path.write_bytes(b"wrong")
            with self.subTest(path=path),self.assertRaisesRegex(ValueError,"identity"):self.recover()
            self.assertFalse(self.output.exists());self.child.assert_not_called();path.write_bytes(original)

    def test_missing_selected_media_fails_before_output(self):
        stream=BytesIO()
        with zipfile.ZipFile(stream,"w")as z:z.writestr("other",b"payload")
        self.archive.write_bytes(stream.getvalue())
        with patch.object(r,"ARCHIVE_SHA256",r.sha256(stream.getvalue())),self.assertRaises(KeyError):self.recover()
        self.assertFalse(self.output.exists());self.child.assert_not_called()

    def test_unpack_failure_does_not_launch_patching(self):
        self.fail_unpack=True
        with self.assertRaisesRegex(ValueError,"UNPACK failed"):self.recover()
        self.assertEqual(self.calls,["UNPACK"]);self.assertFalse((self.output/"binw").exists())

    def test_wrong_final_compiler_cannot_publish_either_tool(self):
        self.bad_output="compiler"
        with self.assertRaisesRegex(ValueError,"recovered wcc386.exe"):self.recover()
        self.assertFalse((self.output/"binw").exists());self.assertFalse((self.output/"RECOVERY.JSON").exists())

    def test_wrong_final_runtime_cannot_publish_correct_compiler(self):
        self.bad_output="runtime"
        with self.assertRaisesRegex(ValueError,"recovered dos4gw.exe"):self.recover()
        self.assertFalse((self.output/"binw").exists());self.assertFalse((self.output/"RECOVERY.JSON").exists())

    def test_wrong_patched_helper_cannot_publish_tools(self):
        self.bad_output="patcher"
        with self.assertRaisesRegex(ValueError,"patched BPATCH"):self.recover()
        self.assertFalse((self.output/"binw").exists())


if __name__=="__main__":unittest.main()
