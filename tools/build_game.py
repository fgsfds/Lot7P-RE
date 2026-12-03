"""Build all four complete game images and the launcher using tracked source only."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from build_game_prefix import build_game_prefix

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "tools/game_build_manifest.json"


def build_all(nasm, work, destination, c_replacements=None):
    """Assemble declared fragments, reject holes/conflicts, and check full SHA-256s."""
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if manifest.get("format") != 1:
        raise ValueError("Unsupported source-build manifest format")
    work, destination = Path(work), Path(destination)
    work.mkdir(parents=True, exist_ok=True)
    destination.mkdir(parents=True, exist_ok=True)
    cache = {}
    c_replacements = c_replacements or {}
    used_c = set()

    def assemble(index):
        if index not in cache:
            entry = manifest["assemblies"][index]
            source = (ROOT / entry["source"]).resolve(strict=True)
            if not source.is_relative_to((ROOT / "src").resolve()) or source.suffix != ".asm":
                raise ValueError("Assembly source must be a tracked src/*.asm path")
            defines = entry["defines"]
            if not all(isinstance(value, str) and value.startswith("-D") for value in defines):
                raise ValueError("Invalid assembly definitions")
            if entry["source"] in c_replacements:
                from build_c import bind_replacement
                code = bind_replacement(c_replacements[entry["source"]], defines)
                used_c.add(entry["source"])
            else:
                output = work / f"assembly-{index:05}.bin"
                subprocess.run([str(nasm), "-f", "bin", "-I", source.parent.as_posix()+"/",
                                *defines, str(source), "-o", str(output)], check=True)
                code = output.read_bytes()
            if len(code) != entry["size"]:
                raise ValueError(f"{entry['source']}: assembled size differs")
            cache[index] = code
        return cache[index]

    results = []
    for image in manifest["images"]:
        data, written = bytearray(image["size"]), bytearray(image["size"])

        def place(offset, fragment):
            if offset < 0 or offset+len(fragment) > len(data):
                raise ValueError("Fragment lies outside the declared image")
            for index, value in enumerate(fragment, offset):
                if written[index] and data[index] != value:
                    raise ValueError(f"Conflicting source fragments at file offset {index:#x}")
                data[index], written[index] = value, 1

        if image["prefix_size"]:
            prefix = build_game_prefix(nasm, work, image["version"], image["program"])
            if len(prefix) != image["prefix_size"]:
                raise ValueError("Source-built game prefix size differs")
            place(0, prefix)
        for piece in image["pieces"]:
            code = assemble(piece["assembly"])
            first, count = piece["start"], piece["size"]
            if first < 0 or count < 0 or first+count > len(code):
                raise ValueError("Invalid assembly-fragment slice")
            place(piece["offset"], code[first:first+count])
        if not all(written):
            raise ValueError(f"Unspecified image byte at {written.index(0):#x}")
        digest = hashlib.sha256(data).hexdigest()
        if digest != image["sha256"]:
            raise ValueError(f"{image['version']}/{image['program']}: complete SHA-256 differs")
        relative = (Path(image["program"]) if image["version"] == "shared"
                    else Path(image["version"]) / image["program"])
        if relative.is_absolute() or ".." in relative.parts:
            raise ValueError("Invalid output path in manifest")
        output = destination / relative
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(data)
        results.append((output, digest))
    if used_c != set(c_replacements):
        raise ValueError("C replacement was not used by the production manifest")
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory for four games and shared 75.EXE")
    parser.add_argument("--nasm", type=Path, required=True)
    parser.add_argument("--wcc386", type=Path, help="enable qualified C replacements with this compiler")
    parser.add_argument("--wcc386-901", type=Path, help="pinned Watcom 9.01 compiler frontend for string leaves")
    parser.add_argument("--wcc386-95b", type=Path, help="optional pinned Watcom 9.5b profile compiler")
    parser.add_argument("--dosbox", type=Path, help="pinned DOSBox Staging executable for C builds")
    args = parser.parse_args()
    if bool(args.wcc386) != bool(args.dosbox):
        parser.error("C builds require both --wcc386 and --dosbox")
    if (args.wcc386_95b or args.wcc386_901) and not args.wcc386:
        parser.error("additional compiler profiles require C mode with --wcc386 and --dosbox")
    with TemporaryDirectory(prefix="lot7p-complete-source-") as temporary:
        replacements = None
        if args.wcc386:
            from build_c import compile_replacements
            replacements = compile_replacements(args.wcc386, args.dosbox, Path(temporary),
                                                wcc386_95b=args.wcc386_95b, wcc386_901=args.wcc386_901)
        results = build_all(args.nasm.resolve(strict=True), Path(temporary), args.output, replacements)
        from build_c import c_attribution
        report = c_attribution(json.loads(MANIFEST.read_text(encoding="utf-8")), replacements or {})
        (args.output / "C-ATTRIBUTION.JSON").write_text(json.dumps(report, indent=2)+"\n",
                                                      encoding="utf-8", newline="\n")
    for path, digest in results:
        print(f"{path}: {digest}")
    print(f"C attribution: {report['c_percent']:.6f}% of complete file sizes "
          f"({report['c_code_bytes']} instruction bytes, {report['c_data_bytes']} data bytes, "
          f"{report['inline_assembly_instruction_bytes']} inline assembly bytes)")


if __name__ == "__main__":
    main()
