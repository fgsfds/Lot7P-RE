"""Verify the pinned originals and compare reconstructed Lot7P sections."""

import argparse
import hashlib
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from le import LE_OFFSET, PAGE_SIZE, parse, serialize_loader

ROOT = Path(__file__).resolve().parents[1]
RETAIL = "retail-1.00"
PATCH = "patched-1994-11-04"
LAUNCHER_HASH = "a18fe2e87b895212f41b10e4dd25d7322621b98af799e17b678c5215a8fe37e9"
STUB_HASH = "07e5121527210a212101d84253200892b61840fc02925c2638753392cc72c9d4"
TARGETS = {
    (RETAIL, "75.EXE"): LAUNCHER_HASH,
    (PATCH, "75.EXE"): LAUNCHER_HASH,
    (RETAIL, "LAART000.DAT"): "1ce17c96ea042173c9629cfd461e144cdeee20786997678a1f802be1b1f0d0cc",
    (RETAIL, "LTART000.DAT"): "4f9983acf4f653590ca7658e5f89d0bbb29c6895bceeafdc3936c1a050044bc5",
    (PATCH, "LAART000.DAT"): "db9eee12c9e7e7ee84fcbc5d956f5ffc3dbaf641136b0536f0998c783e2dc965",
    (PATCH, "LTART000.DAT"): "5a6c34efd71044fbc323a2609250a7ab9098b071d3e97648e4c58c80bcab2447",
}
LAUNCHER_SPANS = {
    "mz_header": 0,
    "dos_exec": 0x400 + 0x26B5,
    "child_status": 0x400 + 0x4116,
    "main": 0x400 + 0x426F,
    "strings": 0x400 + 0x5374,
}


def compare(blob, offset, expected, label):
    actual = blob[offset:offset + len(expected)]
    if actual != expected:
        first = next((i for i, (a, b) in enumerate(zip(actual, expected)) if a != b),
                     len(actual))
        raise ValueError(f"{label}: first mismatch at file offset {offset + first:#x}")


def assemble(nasm, directory, name):
    source = ROOT / "src" / f"{name}.asm"
    output = directory / (source.stem + ".bin")
    subprocess.run([str(nasm), "-f", "bin", str(source), "-o", str(output)], check=True)
    return output.read_bytes()


def verify(reference, nasm):
    with TemporaryDirectory(prefix="lot7p-re-") as temporary:
        work = Path(temporary)
        launcher = {name: assemble(nasm, work, f"launcher/{name}") for name in LAUNCHER_SPANS}
        runtime = assemble(nasm, work, "game/runtime_entry")
        for (version, name), sha256 in TARGETS.items():
            label = f"{version}/{name}"
            blob = (reference / version / name).read_bytes()
            if hashlib.sha256(blob).hexdigest() != sha256:
                raise ValueError(f"{label}: unexpected SHA-256")
            if name == "75.EXE":
                for span, offset in LAUNCHER_SPANS.items():
                    compare(blob, offset, launcher[span], f"{label} {span}")
                print(f"{label}: {sum(map(len, launcher.values()))} reconstructed bytes")
                continue

            layout, pages, data_at = parse(blob)
            if hashlib.sha256(blob[:LE_OFFSET]).hexdigest() != STUB_HASH:
                raise ValueError(f"{label}: unexpected DOS extender stub")
            loader = serialize_loader(layout, pages)
            if len(loader) != data_at - LE_OFFSET:
                raise ValueError(f"{label}: loader size differs")
            compare(blob, LE_OFFSET, loader, f"{label} LE loader")
            compare(blob, data_at + layout.entry, runtime, f"{label} runtime entry")
            padding = layout.code_pages * PAGE_SIZE - layout.code_size
            compare(blob, data_at + layout.code_size, bytes(padding), f"{label} code padding")
            expected_size = data_at + (len(pages) - 1) * PAGE_SIZE + layout.final_page_size
            if len(blob) != expected_size:
                raise ValueError(f"{label}: trailing page size differs")
            print(f"{label}: {len(runtime)} reconstructed entry bytes, "
                  f"{len(loader)} re-encoded loader bytes, {padding} zero padding bytes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path,
                        help="archive binaries/lot7p directory")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    verify(args.reference, args.nasm.resolve(strict=True))


if __name__ == "__main__":
    main()
