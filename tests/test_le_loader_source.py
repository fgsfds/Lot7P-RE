"""Exercise game-prefix builds in a checkout containing no verification references."""

import hashlib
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


@unittest.skipUnless(NASM, "set LOT7P_TEST_NASM to run isolated loader builds")
class SourceOnlyPrefixTests(unittest.TestCase):
    def test_all_prefixes_build_without_archive_or_verifier(self):
        with TemporaryDirectory(prefix="lot7p-source-only-") as temporary:
            isolated = Path(temporary)
            (isolated / "tools").mkdir()
            (isolated / "src/game").mkdir(parents=True)
            for tool in ("build_le_loader.py", "build_dos_stub.py", "build_game_prefix.py"):
                shutil.copy2(ROOT / "tools" / tool, isolated / "tools")
            shutil.copy2(ROOT / "src/game/dos_stub.asm", isolated / "src/game")
            shutil.copy2(ROOT / "src/game/le_loader.asm", isolated / "src/game")
            shutil.copytree(ROOT / "src/game/loader", isolated / "src/game/loader")
            # Neither le.py, verify.py, nor any archive directory is copied.
            for version in ("retail-1.00", "patched-1994-11-04"):
                for program in ("LAART000.DAT", "LTART000.DAT"):
                    with self.subTest(version=version, program=program):
                        output = isolated / f"{version}-{program}.game-prefix.bin"
                        subprocess.run([
                            sys.executable, str(isolated / "tools/build_game_prefix.py"),
                            version, program, str(output), "--nasm", str(NASM),
                        ], cwd=isolated, check=True, capture_output=True, text=True)
                        self.assertTrue(output.is_file())
                        expected_sizes = {
                            ("retail-1.00", "LAART000.DAT"): 0x1AA00,
                            ("retail-1.00", "LTART000.DAT"): 0x16E00,
                            ("patched-1994-11-04", "LAART000.DAT"): 0x1A800,
                            ("patched-1994-11-04", "LTART000.DAT"): 0x16C00,
                        }
                        prefix = output.read_bytes()
                        self.assertEqual(len(prefix), expected_sizes[version, program])
                        self.assertEqual(hashlib.sha256(prefix[:0x28B8]).hexdigest(),
                            "07e5121527210a212101d84253200892b61840fc02925c2638753392cc72c9d4")


if __name__ == "__main__":
    unittest.main()
