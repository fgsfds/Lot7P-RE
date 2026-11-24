"""Run one pinned C probe against assembly; never grant production attribution."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess

from build_c import ROOT, FLAGS, TOOL_HASHES, compile_replacements, extract_leaf


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("assembly", type=Path)
    parser.add_argument("symbol")
    parser.add_argument("work", type=Path, help="fresh owned scratch directory")
    parser.add_argument("--nasm", type=Path, required=True)
    parser.add_argument("--wcc386", type=Path, required=True)
    parser.add_argument("--dosbox", type=Path, required=True)
    parser.add_argument("--kind", choices=("code", "data"), default="code")
    parser.add_argument("--define", action="append", default=[], metavar="NAME=VALUE")
    args = parser.parse_args()
    candidate, assembly = args.candidate.resolve(strict=True), args.assembly.resolve(strict=True)
    if candidate.suffix != ".c" or assembly.suffix != ".asm" or not assembly.is_relative_to(ROOT / "src"):
        parser.error("expected C candidate and assembly under this repository's src/")
    work = args.work.resolve()
    work.mkdir(parents=True, exist_ok=False)
    name = assembly.relative_to(ROOT).as_posix()
    report = dict(status="failed", production_qualified=False, candidate=str(candidate),
                  candidate_sha256=digest(candidate), assembly=name,
                  assembly_sha256=digest(assembly), symbol=args.symbol, kind=args.kind,
                  flags=FLAGS, required_tool_sha256=TOOL_HASHES, nasm_sha256=digest(args.nasm),
                  defines=args.define)
    result = 1
    try:
        expected_path = work / "EXPECTED.BIN"
        subprocess.run([str(args.nasm.resolve(strict=True)), "-f", "bin", "-I",
                        assembly.parent.as_posix()+"/", *("-D"+value for value in args.define),
                        str(assembly), "-o", str(expected_path)], check=True)
        expected = expected_path.read_bytes()
        report.update(expected_size=len(expected), expected_sha256=digest(expected_path))
        entries = {name: dict(source=str(candidate), symbol=args.symbol, kind=args.kind,
                              size=len(expected), sha256=report["expected_sha256"])}
        compile_replacements(args.wcc386, args.dosbox, work, entries)
        report["status"], result = "probe-exact", 0
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        report["error"] = str(error)
    finally:
        obj = work / "c000/LEAF.OBJ"
        if obj.exists():
            report["object_sha256"] = digest(obj)
            try:
                actual = extract_leaf(obj.read_bytes(), args.symbol)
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
