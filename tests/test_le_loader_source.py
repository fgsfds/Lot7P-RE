"""Exercise loader builds in a checkout containing no verification references."""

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
class SourceOnlyLoaderTests(unittest.TestCase):
    def test_all_loaders_build_without_archive_or_verifier(self):
        with TemporaryDirectory(prefix="lot7p-source-only-") as temporary:
            isolated = Path(temporary)
            (isolated / "tools").mkdir()
            (isolated / "src/game").mkdir(parents=True)
            shutil.copy2(ROOT / "tools/build_le_loader.py", isolated / "tools")
            shutil.copy2(ROOT / "src/game/le_loader.asm", isolated / "src/game")
            shutil.copytree(ROOT / "src/game/loader", isolated / "src/game/loader")
            # Neither le.py, verify.py, nor any archive directory is copied.
            for version in ("retail-1.00", "patched-1994-11-04"):
                for program in ("LAART000.DAT", "LTART000.DAT"):
                    with self.subTest(version=version, program=program):
                        output = isolated / f"{version}-{program}.le-loader.bin"
                        subprocess.run([
                            sys.executable, str(isolated / "tools/build_le_loader.py"),
                            version, program, str(output), "--nasm", str(NASM),
                        ], cwd=isolated, check=True, capture_output=True, text=True)
                        self.assertTrue(output.is_file())
                        self.assertGreater(output.stat().st_size, 0)


if __name__ == "__main__":
    unittest.main()
