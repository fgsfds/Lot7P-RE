"""Compiler profiles must keep their own flags and validate the actual runtime."""
from contextlib import ExitStack
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from build_c import (compiler_profile, stage_compiler, compile_replacements, FLAGS, LEGACY_FLAGS, LEGACY_386_FLAGS, LEGACY_386_STACK_FLAGS, LEGACY_FRAME_FLAGS, LEGACY_486_FRAME_FLAGS,
                     TOOL_HASHES, LEGACY_TOOL_HASHES, RUNTIME_FLAGS, RUNTIME_386_FLAGS, RUNTIME_NATIVE_386_FLAGS, RUNTIME_LOOP_FLAGS, RUNTIME_TOOL_HASHES)


class CompilerProfileTests(unittest.TestCase):
    def setUp(self):
        temporary = TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.default = self.root / "default/binw/wcc386.exe"
        self.legacy = self.root / "legacy/binw/wcc386.exe"
        self.runtime = self.root / "runtime/binw/wcc386.exe"
        self.files = {}
        for compiler, runtime, label in ((self.default, "w32run.exe", b"new"),
                                          (self.legacy, "dos4gw.exe", b"old"),
                                          (self.runtime, "386wcgl.exe", b"runtime")):
            compiler.parent.mkdir(parents=True)
            compiler.write_bytes(label+b"-compiler")
            compiler.with_name(runtime).write_bytes(label+b"-runtime")
            self.files[compiler] = compiler.read_bytes()
            self.files[compiler.with_name(runtime)] = compiler.with_name(runtime).read_bytes()
        digest = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
        stack = ExitStack()
        self.addCleanup(stack.close)
        stack.enter_context(patch.dict(TOOL_HASHES, {
            "wcc386.exe": digest(self.default),
            "w32run.exe": digest(self.default.with_name("w32run.exe"))}))
        stack.enter_context(patch.dict(LEGACY_TOOL_HASHES, {
            "wcc386.exe": digest(self.legacy),
            "dos4gw.exe": digest(self.legacy.with_name("dos4gw.exe"))}))

        stack.enter_context(patch.dict(RUNTIME_TOOL_HASHES, {
            "wcc386.exe": digest(self.runtime),
            "386wcgl.exe": digest(self.runtime.with_name("386wcgl.exe"))}))

    def test_profiles_do_not_inherit_each_others_flags_or_runtime(self):
        compiler, flags, tools = compiler_profile("watcom-10.5", self.default, self.legacy)
        self.assertEqual(compiler, self.default)
        self.assertEqual(flags, FLAGS)
        self.assertIn("-os", flags)
        self.assertEqual(set(tools), {"wcc386.exe", "w32run.exe"})
        compiler, flags, tools = compiler_profile("watcom-9.5b", self.default, self.legacy)
        self.assertEqual(compiler, self.legacy)
        self.assertEqual(flags, LEGACY_FLAGS)
        self.assertIn("-or", flags)
        self.assertNotIn("-os", flags)
        self.assertEqual(set(tools), {"wcc386.exe", "dos4gw.exe"})
        self.assertEqual(compiler_profile("watcom-10.5", self.default)[1], FLAGS)
        compiler, flags, tools = compiler_profile("watcom-9.01", self.default, self.legacy, self.runtime)
        self.assertEqual(compiler, self.runtime)
        self.assertEqual(flags, RUNTIME_FLAGS)
        self.assertEqual(set(tools), {"wcc386.exe", "386wcgl.exe"})
        self.assertNotIn("-ot", flags)

    def test_386_profile_is_explicit_and_shares_only_the_pinned_tool_pair(self):
        compiler, flags, hashes = compiler_profile("watcom-9.01-386", self.default, wcc386_901=self.runtime)
        self.assertEqual(compiler, self.runtime)
        self.assertEqual(flags, ("-3r", "-ms", "-fpc", "-s", "-or"))
        self.assertEqual(flags, RUNTIME_386_FLAGS)
        self.assertEqual(hashes, RUNTIME_TOOL_HASHES)
        self.assertEqual(compiler_profile("watcom-9.01", self.default, wcc386_901=self.runtime)[1], RUNTIME_FLAGS)
        self.assertEqual(RUNTIME_FLAGS[0], "-4r")
        for path in (self.runtime, self.runtime.with_name("386wcgl.exe")):
            original = path.read_bytes(); path.write_bytes(b"changed")
            with self.subTest(tool=path.name), self.assertRaisesRegex(ValueError,"tool identity"):
                compiler_profile("watcom-9.01-386", self.default, wcc386_901=self.runtime)
            path.write_bytes(original)
        with self.assertRaisesRegex(ValueError,"wcc386-901"):
            compiler_profile("watcom-9.01-386", self.default)

    def test_native_386_profile_keeps_software_profiles_unchanged(self):
        compiler,flags,hashes=compiler_profile("watcom-9.01-386-native",self.default,wcc386_901=self.runtime)
        self.assertEqual(compiler,self.runtime)
        self.assertEqual(flags,("-3r","-ms","-fpi","-s","-or"))
        self.assertEqual(flags,RUNTIME_NATIVE_386_FLAGS)
        self.assertEqual(hashes,RUNTIME_TOOL_HASHES)
        for profile in ("watcom-9.01","watcom-9.01-386","watcom-9.01-loops"):
            self.assertIn("-fpc",compiler_profile(profile,self.default,wcc386_901=self.runtime)[1])
        for path in (self.runtime,self.runtime.with_name("386wcgl.exe")):
            original=path.read_bytes();path.write_bytes(b"changed")
            with self.subTest(tool=path.name),self.assertRaisesRegex(ValueError,"tool identity"):
                compiler_profile("watcom-9.01-386-native",self.default,wcc386_901=self.runtime)
            path.write_bytes(original)
        with patch("build_c.subprocess.run") as run,self.assertRaisesRegex(ValueError,"wcc386-901"):
            compile_replacements(self.default,self.root/"dosbox.exe",self.root/"jobs",{"leaf.asm":{"profile":"watcom-9.01-386-native"}})
        run.assert_not_called()

    def test_stack_checked_386_profile_is_explicit_and_pinned(self):
        compiler,flags,hashes=compiler_profile("watcom-9.5b-386-stack",self.default,wcc386_95b=self.legacy)
        self.assertEqual(compiler,self.legacy)
        self.assertEqual(flags,("-3r","-mf","-ot","-or"))
        self.assertEqual(flags,LEGACY_386_STACK_FLAGS)
        self.assertEqual(hashes,LEGACY_TOOL_HASHES)
        for profile in ("watcom-9.5b","watcom-9.5b-386","watcom-9.5b-386-frame","watcom-9.5b-frame"):
            self.assertIn("-s",compiler_profile(profile,self.default,wcc386_95b=self.legacy)[1])
        for path in (self.legacy,self.legacy.with_name("dos4gw.exe")):
            original=path.read_bytes();path.write_bytes(b"changed")
            with self.subTest(tool=path.name),self.assertRaisesRegex(ValueError,"tool identity"):
                compiler_profile("watcom-9.5b-386-stack",self.default,wcc386_95b=self.legacy)
            path.write_bytes(original)
        with patch("build_c.subprocess.run") as run,self.assertRaisesRegex(ValueError,"wcc386-95b"):
            compile_replacements(self.default,self.root/"dosbox.exe",self.root/"jobs",{"leaf.asm":{"profile":"watcom-9.5b-386-stack"}})
        run.assert_not_called()

    def test_loop_profile_is_explicit_pinned_and_preflighted(self):
        compiler,flags,hashes=compiler_profile("watcom-9.01-loops",self.default,wcc386_901=self.runtime)
        self.assertEqual(compiler,self.runtime)
        self.assertEqual(flags,("-4r","-ms","-fpc","-s","-or","-ol"))
        self.assertEqual(flags,RUNTIME_LOOP_FLAGS)
        self.assertEqual(hashes,RUNTIME_TOOL_HASHES)
        self.assertNotIn("-ol",compiler_profile("watcom-9.01",self.default,wcc386_901=self.runtime)[1])
        self.assertNotIn("-ol",compiler_profile("watcom-9.01-386",self.default,wcc386_901=self.runtime)[1])
        for path in (self.runtime,self.runtime.with_name("386wcgl.exe")):
            original=path.read_bytes();path.write_bytes(b"changed")
            with self.subTest(tool=path.name),self.assertRaisesRegex(ValueError,"tool identity"):
                compiler_profile("watcom-9.01-loops",self.default,wcc386_901=self.runtime)
            path.write_bytes(original)
        with patch("build_c.subprocess.run") as run,self.assertRaisesRegex(ValueError,"wcc386-901"):
            compile_replacements(self.default,self.root/"dosbox.exe",self.root/"jobs",{"leaf.asm":{"profile":"watcom-9.01-loops"}})
        run.assert_not_called()

    def test_case_variant_compiler_hashes_the_supplied_executable(self):
        uppercase = self.legacy.with_name("WCC386.EXE")
        self.legacy.rename(uppercase)
        compiler, _, _ = compiler_profile("watcom-9.5b", self.default, uppercase)
        self.assertEqual(compiler, uppercase.resolve(strict=True))

    def test_staging_copies_only_the_verified_pair(self):
        compiler, _, hashes = compiler_profile("watcom-9.5b", self.default, self.legacy)
        compiler.with_name("unrelated.exe").write_bytes(b"not a tool input")
        destination = stage_compiler(compiler, hashes, self.root/"staged")
        self.assertEqual({p.name for p in (destination/"binw").iterdir()},
                         {"wcc386.exe", "dos4gw.exe"})
        compiler.write_bytes(b"changed original after staging")
        self.assertEqual((destination/"binw/wcc386.exe").read_bytes(), self.files[self.legacy])

    def test_staging_rejects_changes_after_preflight(self):
        compiler, _, hashes = compiler_profile("watcom-9.5b", self.default, self.legacy)
        compiler.with_name("dos4gw.exe").write_bytes(b"changed runtime")
        with self.assertRaisesRegex(ValueError, "changed after validation"):
            stage_compiler(compiler, hashes, self.root/"staged")

    def test_reject_missing_and_unknown_profiles(self):
        with self.assertRaisesRegex(ValueError, "wcc386-95b"):
            compiler_profile("watcom-9.5b", self.default)
        with self.assertRaisesRegex(ValueError, "wcc386-901"):
            compiler_profile("watcom-9.01", self.default)
        with self.assertRaisesRegex(ValueError, "Unknown"):
            compiler_profile("unqualified", self.default, self.legacy)

    def test_legacy_compiler_and_runtime_are_both_pinned(self):
        for path in (self.legacy, self.legacy.with_name("dos4gw.exe")):
            with self.subTest(path=path):
                path.write_bytes(b"changed")
                with self.assertRaisesRegex(ValueError, "tool identity"):
                    compiler_profile("watcom-9.5b", self.default, self.legacy)
                self.assertEqual(compiler_profile("watcom-10.5", self.default)[0], self.default)
                path.write_bytes(self.files[path])

    def test_missing_profile_fails_before_any_job_or_source_copy(self):
        work = self.root / "jobs"
        with patch("build_c.subprocess.run") as run:
            for profile in ("watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.01", "watcom-9.01-386", "unqualified"):
                with self.subTest(profile=profile), self.assertRaises(ValueError):
                    compile_replacements(self.default, self.root/"absent-dosbox.exe", work,
                                         {"leaf.asm": {"profile": profile}})
            run.assert_not_called()
        self.assertFalse(work.exists())

    def test_legacy_386_profile_keeps_regular_flags_and_tools(self):
        _, flags, tools = compiler_profile("watcom-9.5b-386", self.default, self.legacy)
        self.assertEqual(flags, LEGACY_386_FLAGS)
        self.assertEqual(flags, ("-3r", "-mf", "-s", "-ot", "-or"))
        _, regular, same_tools = compiler_profile("watcom-9.5b", self.default, self.legacy)
        self.assertEqual(regular, LEGACY_FLAGS)
        self.assertEqual(tools, same_tools)
        with self.assertRaisesRegex(ValueError, "wcc386-95b"):
            compiler_profile("watcom-9.5b-386", self.default)

    def test_486_frame_profile_pins_tools_and_keeps_386_profile_unchanged(self):
        compiler,flags,tools=compiler_profile('watcom-9.5b-frame',self.default,self.legacy)
        self.assertEqual(compiler,self.legacy)
        self.assertEqual(flags,('-4r','-mf','-s','-ot','-or','-of+'))
        self.assertEqual(flags,LEGACY_486_FRAME_FLAGS)
        self.assertEqual(tools,LEGACY_TOOL_HASHES)
        self.assertEqual(compiler_profile('watcom-9.5b-386-frame',self.default,self.legacy)[1],LEGACY_FRAME_FLAGS)
        for path in (self.legacy,self.legacy.with_name('dos4gw.exe')):
            original=path.read_bytes();path.write_bytes(b'changed')
            with self.assertRaisesRegex(ValueError,'tool identity'):compiler_profile('watcom-9.5b-frame',self.default,self.legacy)
            path.write_bytes(original)
        with patch('build_c.subprocess.run') as run,self.assertRaisesRegex(ValueError,'wcc386-95b'):
            compile_replacements(self.default,self.root/'dosbox.exe',self.root/'486-frame-jobs',{'leaf.asm':{'profile':'watcom-9.5b-frame'}})
        run.assert_not_called()
        self.assertFalse((self.root/'486-frame-jobs').exists())

    def test_frame_profile_is_explicit_isolated_and_pins_both_legacy_tools(self):
        compiler,flags,tools=compiler_profile('watcom-9.5b-386-frame',self.default,self.legacy)
        self.assertEqual(compiler,self.legacy)
        self.assertEqual(flags,('-3r','-mf','-s','-ot','-or','-of+'))
        self.assertEqual(flags,LEGACY_FRAME_FLAGS)
        self.assertEqual(tools,LEGACY_TOOL_HASHES)
        self.assertEqual(compiler_profile('watcom-9.5b-386',self.default,self.legacy)[1],LEGACY_386_FLAGS)
        self.assertNotIn('-of+',compiler_profile('watcom-9.5b',self.default,self.legacy)[1])
        for path in (self.legacy,self.legacy.with_name('dos4gw.exe')):
            original=path.read_bytes();path.write_bytes(b'changed')
            with self.assertRaisesRegex(ValueError,'tool identity'):
                compiler_profile('watcom-9.5b-386-frame',self.default,self.legacy)
            path.write_bytes(original)
        with patch('build_c.subprocess.run') as run,self.assertRaisesRegex(ValueError,'wcc386-95b'):
            compile_replacements(self.default,self.root/'dosbox.exe',self.root/'frame-jobs',{'leaf.asm':{'profile':'watcom-9.5b-386-frame'}})
        run.assert_not_called()
        self.assertFalse((self.root/'frame-jobs').exists())

    def test_runtime_frontend_and_codegen_are_both_pinned(self):
        for path in (self.runtime, self.runtime.with_name("386wcgl.exe")):
            with self.subTest(path=path):
                path.write_bytes(b"changed")
                with self.assertRaisesRegex(ValueError, "tool identity"):
                    compiler_profile("watcom-9.01", self.default, wcc386_901=self.runtime)
                self.assertEqual(compiler_profile("watcom-9.5b", self.default, self.legacy)[0], self.legacy)
                path.write_bytes(self.files[path])

    def test_runtime_stage_contains_frontend_and_codegen_only(self):
        compiler, _, hashes = compiler_profile("watcom-9.01", self.default, wcc386_901=self.runtime)
        compiler.with_name("dos4gw.exe").write_bytes(b"unused")
        mounted = stage_compiler(compiler, hashes, self.root/"runtime-stage")
        self.assertEqual({p.name for p in (mounted/"binw").iterdir()},
                         {"wcc386.exe", "386wcgl.exe"})

    def test_emulator_is_pinned_before_compiler_jobs(self):
        emulator = self.root/"dosbox.exe"
        emulator.write_bytes(b"unqualified emulator")
        with patch("build_c.subprocess.run") as run, self.assertRaisesRegex(ValueError, "dosbox.exe"):
            compile_replacements(self.default, emulator, self.root/"jobs",
                                 {"leaf.asm": {"profile": "watcom-9.5b"}},
                                 wcc386_95b=self.legacy)
        run.assert_not_called()


if __name__ == "__main__":
    unittest.main()
