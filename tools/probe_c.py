"""Run one pinned C probe against assembly; never grant production attribution."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess

from build_c import (ROOT, FLAGS, TOOL_HASHES, LEGACY_FLAGS, LEGACY_386_FLAGS, LEGACY_386_STACK_FLAGS, LEGACY_FRAME_FLAGS, LEGACY_486_FRAME_FLAGS, LEGACY_TOOL_HASHES, RUNTIME_FLAGS, RUNTIME_386_FLAGS, RUNTIME_NATIVE_386_FLAGS, RUNTIME_LOOP_FLAGS, RUNTIME_TOOL_HASHES, compile_replacements, extract_leaf, extract_data_leaf,
                     extract_relocatable_leaf, extract_absolute_leaf, extract_mixed_leaf, bind_replacement)
from omf_leaf import rel32_bindings, abs32_bindings, mixed32_bindings


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def diagnostic_fragment(obj, symbol, storage, expected_size, declarations=None, *, absolute_declarations=None, mixed_declarations=None):
    """Keep raw LEDATA-only size-mismatch diagnostics; never grant acceptance."""
    if sum(item is not None for item in (declarations, absolute_declarations, mixed_declarations)) > 1:
        raise ValueError("Probe cannot mix external binding modes")
    if mixed_declarations is not None:
        return extract_mixed_leaf(obj, symbol, mixed_declarations)
    if absolute_declarations is not None:
        return extract_absolute_leaf(obj, symbol, absolute_declarations)
    if declarations is not None:
        return extract_relocatable_leaf(obj, symbol, declarations)
    if storage == "data":
        try:
            return extract_data_leaf(obj, symbol, expected_size=expected_size)
        except ValueError as bounded_error:
            try:
                # This path still rejects all LIDATA and every unsupported record.
                return extract_data_leaf(obj, symbol)
            except ValueError:
                raise bounded_error
    return extract_leaf(obj, symbol)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("assembly", type=Path)
    parser.add_argument("symbol")
    parser.add_argument("work", type=Path, help="fresh owned scratch directory")
    parser.add_argument("--nasm", type=Path, required=True)
    parser.add_argument("--wcc386", type=Path, required=True)
    parser.add_argument("--dosbox", type=Path, required=True)
    parser.add_argument("--profile", choices=("watcom-10.5", "watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame", "watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops"), default="watcom-10.5")
    parser.add_argument("--kind", choices=("code", "data"), default="code")
    parser.add_argument("--storage", choices=("code", "data"), default="code", help="OMF CODE or writable DATA leaf")
    parser.add_argument("--header", type=Path, action="append", default=[], help="declared src/ header staged with the candidate")
    parser.add_argument("--define", action="append", default=[], metavar="NAME=VALUE")
    external = parser.add_mutually_exclusive_group()
    external.add_argument("--rel32", type=Path, help="explicit JSON declarations for qualified relative binding")
    external.add_argument("--abs32", type=Path, help="explicit JSON declarations for qualified absolute binding")
    external.add_argument("--mixed32", type=Path, help="explicit mixed scanner external declarations")
    args = parser.parse_args()
    candidate, assembly = args.candidate.resolve(strict=True), args.assembly.resolve(strict=True)
    if candidate.suffix != ".c" or assembly.suffix != ".asm" or not assembly.is_relative_to(ROOT / "src"):
        parser.error("expected C candidate and assembly under this repository's src/")
    work = args.work.resolve()
    work.mkdir(parents=True, exist_ok=False)
    name = assembly.relative_to(ROOT).as_posix()
    flags = {"watcom-10.5": FLAGS, "watcom-9.5b": LEGACY_FLAGS, "watcom-9.5b-386": LEGACY_386_FLAGS, "watcom-9.5b-386-frame": LEGACY_FRAME_FLAGS, "watcom-9.5b-386-stack": LEGACY_386_STACK_FLAGS, "watcom-9.5b-frame": LEGACY_486_FRAME_FLAGS,
             "watcom-9.01": RUNTIME_FLAGS, "watcom-9.01-386": RUNTIME_386_FLAGS,
             "watcom-9.01-386-native": RUNTIME_NATIVE_386_FLAGS,
             "watcom-9.01-loops": RUNTIME_LOOP_FLAGS}[args.profile]
    hashes = (dict(LEGACY_TOOL_HASHES, **{"dosbox.exe": TOOL_HASHES["dosbox.exe"]})
              if args.profile in ("watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame") else
              dict(RUNTIME_TOOL_HASHES, **{"dosbox.exe": TOOL_HASHES["dosbox.exe"]})
              if args.profile in ("watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops") else TOOL_HASHES)
    report = dict(status="failed", production_qualified=False, candidate=str(candidate),
                  candidate_sha256=digest(candidate), assembly=name,
                  assembly_sha256=digest(assembly), symbol=args.symbol, kind=args.kind,
                  profile=args.profile, flags=flags, required_tool_sha256=hashes, nasm_sha256=digest(args.nasm),
                  defines=args.define, storage=args.storage, headers=[str(path.absolute()) for path in args.header])
    result = 1
    try:
        expected_path = work / "EXPECTED.BIN"
        subprocess.run([str(args.nasm.resolve(strict=True)), "-f", "bin", "-I",
                        assembly.parent.as_posix()+"/", *("-D"+value for value in args.define),
                        str(assembly), "-o", str(expected_path)], check=True)
        expected = expected_path.read_bytes()
        report.update(expected_size=len(expected), expected_sha256=digest(expected_path))
        declaration_path = args.mixed32 or args.abs32 or args.rel32
        binding_mode = "mixed32" if args.mixed32 else "abs32" if args.abs32 else "rel32"
        declarations = json.loads(declaration_path.read_text(encoding="utf-8")) if declaration_path else None
        template = bytearray(expected)
        if declarations is not None:
            report[binding_mode] = declarations
            for binding in (mixed32_bindings(declarations) if args.mixed32 else
                            abs32_bindings(declarations) if args.abs32 else rel32_bindings(declarations)):
                if binding.offset+4 > len(template):
                    raise ValueError("Declared external operand exceeds expected assembly")
                template[binding.offset:binding.offset+4] = bytes(4)
        report["expected_template_sha256"] = hashlib.sha256(template).hexdigest()
        entries = {name: dict(source=str(candidate), symbol=args.symbol, kind=args.kind, profile=args.profile,
                              size=len(expected), sha256=report["expected_template_sha256"],
                              headers=report["headers"], storage=args.storage)}
        if declarations is not None:
            entries[name][binding_mode] = declarations
        compiled = compile_replacements(args.wcc386, args.dosbox, work, entries,
                                        wcc386_95b=args.wcc386 if args.profile in ("watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame") else None,
                                        wcc386_901=args.wcc386 if args.profile in ("watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops") else None)
        actual = bind_replacement(compiled[name], ["-D"+value for value in args.define])
        if actual != expected:
            raise ValueError("Bound compiler bytes differ from assembly")
        report["status"], result = "probe-exact", 0
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        report["error"] = str(error)
    finally:
        report["staged_headers"] = [
            dict(name=path.name.upper(), sha256=digest(work/"c000"/path.name.upper()))
            for path in args.header if (work/"c000"/path.name.upper()).is_file()]
        staged_source = work/"c000/LEAF.C"
        if staged_source.is_file():
            report["staged_source_sha256"] = digest(staged_source)
        obj = work / "c000/LEAF.OBJ"
        if obj.exists():
            report["object_sha256"] = digest(obj)
            try:
                declarations = report.get("rel32")
                fragment = diagnostic_fragment(obj.read_bytes(), args.symbol, args.storage,
                                               report["expected_size"], declarations,
                                               absolute_declarations=report.get("abs32"),
                                               mixed_declarations=report.get("mixed32"))
                actual = bind_replacement(fragment, ["-D"+value for value in args.define])
                (work / "ACTUAL.BIN").write_bytes(actual)
                report.update(actual_size=len(actual), actual_sha256=hashlib.sha256(actual).hexdigest())
                if (work / "EXPECTED.BIN").exists():
                    expected = (work / "EXPECTED.BIN").read_bytes()
                    first = next((i for i, (a, b) in enumerate(zip(expected, actual)) if a != b), None)
                    if first is None and len(expected) != len(actual):
                        first = min(len(expected), len(actual))
                    report["first_mismatch"] = first
            except ValueError as error:
                report["object_error"] = str(error)
        (work / "PROBE.JSON").write_text(json.dumps(report, indent=2)+"\n",
                                          encoding="utf-8", newline="\n")
    print(f"{report['status']}: {work / 'PROBE.JSON'}")
    if result == 0:
        print("Assembly bytes match. Reference qualification and complete production builds are still required.")
    return result


if __name__ == "__main__":
    raise SystemExit(main())
