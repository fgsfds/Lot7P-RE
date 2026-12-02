import hashlib
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from build_c import require_compile_success,compile_replacements,TOOL_HASHES,FLAGS

LATE_ERROR=(b'WATCOM C 386 Optimizing Compiler Version 9.01\r\n'
            b'LEAF.C: 7 lines, 0 warnings, 0 errors\r\n'
            b"LEAF.C(6): Error! E1121: Procedure has invalid return register in #pragma\r\n"
            b'Code size: 17\r\n')
CLEAN=b'WATCOM C 386\nLEAF.C: 1 lines, 0 warnings, 0 errors\nCode size: 1\n'

class CompilerDiagnosticTests(unittest.TestCase):
    def setUp(self):
        temporary=TemporaryDirectory();self.addCleanup(temporary.cleanup)
        self.root=Path(temporary.name);(self.root/'STATUS.TXT').write_text('OK\n')
    def log(self,text):
        (self.root/'COMPILE.LOG').write_bytes(text)
    def test_error_after_zero_error_summary_and_success_status(self):
        self.log(LATE_ERROR)
        (self.root/'LEAF.OBJ').write_bytes(b'partial object')
        with self.assertRaisesRegex(ValueError,'reported errors'):require_compile_success(self.root)
    def test_error_forms_and_nonzero_summaries(self):
        for diagnostic in (b'Error! E1000: error\n',b'C:\\LEAF.C(7): Error! E1121: invalid return\n',
                           b'Fatal error: no memory\n',b'LEAF.C: 7 lines, 1 errors\n',
                           b'LEAF.C: 7 lines, 12 errors\n'):
            self.log(diagnostic)
            with self.subTest(diagnostic=diagnostic),self.assertRaisesRegex(ValueError,'reported errors'):require_compile_success(self.root)
    def test_missing_or_empty_diagnostics_fail(self):
        for content in (None,b'',b'\r\n '):
            if content is not None:self.log(content)
            with self.assertRaisesRegex(ValueError,'Missing compiler diagnostics'):require_compile_success(self.root)
    def test_failed_batch_status_fails(self):
        self.log(CLEAN);(self.root/'STATUS.TXT').write_text('FAILED\n')
        with self.assertRaisesRegex(ValueError,'compilation failed'):require_compile_success(self.root)
    def test_clean_summary_and_warning_are_allowed(self):
        for content in (CLEAN,b'LEAF.C(1): Warning! W001: unused argument\nLEAF.C: 1 lines, 1 warnings, 0 errors\nCode size: 1\n'):
            self.log(content);require_compile_success(self.root)
    def compile(self,diagnostics):
        emulator=self.root/'dosbox.exe';emulator.write_bytes(b'fixture emulator')
        (self.root/'leaf.c').write_text('void leaf(void) {}\n')
        work=self.root/'jobs'
        entry=dict(source='leaf.c',symbol='leaf_',size=1,sha256=hashlib.sha256(b'\xc3').hexdigest())
        def execute(command,**kwargs):
            job=Path(command[2]).parent
            (job/'STATUS.TXT').write_text('OK\n');(job/'COMPILE.LOG').write_bytes(diagnostics)
            (job/'LEAF.OBJ').write_bytes(b'partial or complete object')
            return subprocess.CompletedProcess(command,0)
        with patch('build_c.ROOT',self.root),patch.dict(TOOL_HASHES,{'dosbox.exe':hashlib.sha256(emulator.read_bytes()).hexdigest()}),\
             patch('build_c.compiler_profile',return_value=(self.root/'wcc386.exe',FLAGS,{})),\
             patch('build_c.stage_compiler',return_value=self.root/'mounted'),\
             patch('build_c.subprocess.run',side_effect=execute),patch('build_c.extract_leaf',return_value=b'\xc3') as extract:
            try:return compile_replacements(self.root/'wcc386.exe',emulator,work,{'leaf.asm':entry})
            finally:self.extract_calls=extract.call_count
    def test_pipeline_rejects_partial_object_before_extraction_or_evidence(self):
        with self.assertRaisesRegex(ValueError,'reported errors'):self.compile(LATE_ERROR)
        self.assertEqual(self.extract_calls,0)
        self.assertFalse((self.root/'jobs/c000/LEAF.BIN').exists())
        self.assertFalse((self.root/'jobs/c000/EVIDENCE.JSON').exists())
    def test_pipeline_accepts_clean_object_and_writes_evidence(self):
        self.assertEqual(self.compile(CLEAN),{'leaf.asm':b'\xc3'})
        self.assertEqual(self.extract_calls,1)
        self.assertTrue((self.root/'jobs/c000/EVIDENCE.JSON').is_file())

if __name__=='__main__':unittest.main()
