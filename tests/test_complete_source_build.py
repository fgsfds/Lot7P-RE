"""Require complete pinned images from an isolated tree with no references/verifier."""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
NASM_COMMAND = os.environ.get("LOT7P_TEST_NASM") or shutil.which("nasm")
NASM = str(Path(NASM_COMMAND).resolve(strict=True)) if NASM_COMMAND else None
WCC386 = os.environ.get("LOT7P_TEST_WCC386")
DOSBOX = os.environ.get("LOT7P_TEST_DOSBOX")
WCC386_901 = os.environ.get("LOT7P_TEST_WCC386_901")
WCC386_95B = os.environ.get("LOT7P_TEST_WCC386_95B")
TARGETS = {
    "retail-1.00/LAART000.DAT": "1ce17c96ea042173c9629cfd461e144cdeee20786997678a1f802be1b1f0d0cc",
    "retail-1.00/LTART000.DAT": "4f9983acf4f653590ca7658e5f89d0bbb29c6895bceeafdc3936c1a050044bc5",
    "patched-1994-11-04/LAART000.DAT": "db9eee12c9e7e7ee84fcbc5d956f5ffc3dbaf641136b0536f0998c783e2dc965",
    "patched-1994-11-04/LTART000.DAT": "5a6c34efd71044fbc323a2609250a7ab9098b071d3e97648e4c58c80bcab2447",
    "75.EXE": "a18fe2e87b895212f41b10e4dd25d7322621b98af799e17b678c5215a8fe37e9",
}


@unittest.skipUnless(NASM, "set LOT7P_TEST_NASM to run complete isolated builds")
class CompleteSourceBuildTests(unittest.TestCase):
    def test_all_complete_images_without_archive_or_verifier(self):
        self.build_isolated([])

    @unittest.skipUnless(WCC386 and WCC386_901 and WCC386_95B and DOSBOX,
                         "set LOT7P_TEST_WCC386, LOT7P_TEST_WCC386_901, LOT7P_TEST_WCC386_95B and LOT7P_TEST_DOSBOX for C mode")
    def test_c_replacements_without_archive_or_verifier(self):
        self.build_isolated(["--wcc386", WCC386, "--wcc386-901", WCC386_901, "--wcc386-95b", WCC386_95B, "--dosbox", DOSBOX])

    def build_isolated(self, compiler_arguments):
        with TemporaryDirectory(prefix="lot7p-complete-isolated-") as temporary:
            isolated = Path(temporary)
            shutil.copytree(ROOT / "src", isolated / "src")
            (isolated / "tools").mkdir()
            for name in ("build_game.py", "game_build_manifest.json", "build_game_prefix.py",
                         "build_dos_stub.py", "build_le_loader.py", "build_c.py", "omf_leaf.py"):
                shutil.copy2(ROOT / "tools" / name, isolated / "tools")
            # No archive, le.py, verify.py, or analysis scripts are available here.
            subprocess.run([sys.executable, str(isolated / "tools/build_game.py"),
                            str(isolated / "images"), "--nasm", NASM, *compiler_arguments], cwd=isolated,
                           check=True, capture_output=True, text=True)
            for name, digest in TARGETS.items():
                with self.subTest(image=name):
                    self.assertEqual(hashlib.sha256((isolated / "images" / name).read_bytes()).hexdigest(), digest)
            report = json.loads((isolated / "images/C-ATTRIBUTION.JSON").read_text(encoding="utf-8"))
            if compiler_arguments:
                self.assertEqual(report["mode"], "mixed-c-assembly")
                self.assertGreater(report["c_code_bytes"], 400)
                self.assertEqual(report["compiler_profiles"], ["watcom-10.5", "watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops", "watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame"])
                self.assertGreater(report["c_data_bytes"], 0)
            else:
                self.assertEqual(report["mode"], "assembly")
                self.assertEqual(report["c_total_bytes"], 0)


if __name__ == "__main__":
    unittest.main()
