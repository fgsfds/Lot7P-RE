"""Declared C headers must remain reproducible, source-only DOS inputs."""
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from build_c import header_inputs, compile_replacements


class HeaderInputTests(unittest.TestCase):
    def setUp(self):
        temporary = TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        (self.root/"src/c").mkdir(parents=True)
        self.header = self.root/"src/c/types.h"
        self.header.write_bytes(b"typedef unsigned char byte;\n")
        patcher = patch("build_c.ROOT", self.root)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_inputs_capture_exact_bytes_and_canonical_dos_name(self):
        inputs = header_inputs({"headers": ["src/c/types.h"]})
        self.header.write_bytes(b"changed after capture\n")
        self.assertEqual(inputs, [("TYPES.H", "src/c/types.h",
                                   b"typedef unsigned char byte;\n")])

    def test_reject_dos_aliases_and_non_dos_header_names(self):
        other = self.root/"src/other"
        other.mkdir()
        (other/"TYPES.H").write_bytes(b"other")
        cases = [["src/c/types.h", "src/other/TYPES.H"],
                 ["src/c/longtypes.h"], ["src/c/build.bat"]]
        for values in cases:
            with self.subTest(values=values), self.assertRaisesRegex(ValueError, "DOS 8.3"):
                header_inputs({"headers": values})

    def test_reject_headers_outside_source_tree_and_bad_schema(self):
        outside = self.root/"outside.h"
        outside.write_bytes(b"not a declared source input")
        for values in ([str(outside)], "src/c/types.h", [1]):
            with self.subTest(values=values), self.assertRaises(ValueError):
                header_inputs({"headers": values})

    def test_invalid_headers_fail_before_tool_staging_or_compiler_jobs(self):
        work = self.root/"jobs"
        with patch("build_c.subprocess.run") as run, self.assertRaises(ValueError):
            compile_replacements(self.root/"no-wcc.exe", self.root/"no-dosbox.exe",
                                 work, {"leaf.asm": {"headers": "invalid"}})
        run.assert_not_called()
        self.assertFalse(work.exists())


if __name__ == "__main__":
    unittest.main()
