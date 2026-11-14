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
RUNTIME_GLOBALS = {
    (RETAIL, "LAART000.DAT"): (0x2740, 0x1C60, 0x383C, 0xF603C),
    (RETAIL, "LTART000.DAT"): (0x26DC, 0x1BFC, 0x37CC, 0xF66CC),
    (PATCH, "LAART000.DAT"): (0x47F0, 0x3D10, 0x58EC, 0xF874C),
    (PATCH, "LTART000.DAT"): (0x48D8, 0x3DF8, 0x59C8, 0xF88F8),
}


# Offsets relative to each LE entry. Finalization follows initialization.
STARTUP_CALLS = {
    (RETAIL, "LAART000.DAT"): (0x914A, 0x90FF),
    (RETAIL, "LTART000.DAT"): (0x9152, 0x9107),
    (PATCH, "LAART000.DAT"): (0x916E, 0x9124),
    (PATCH, "LTART000.DAT"): (0x9166, 0x911C),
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


def assemble(nasm, directory, name, *defines):
    source = ROOT / "src" / f"{name}.asm"
    output = directory / (source.stem + ".bin")
    subprocess.run([str(nasm), "-f", "bin", *defines, str(source), "-o", str(output)], check=True)
    return output.read_bytes()


def compare_code_fixups(pages, start, size, expected, label):
    actual = {
        address - start: (target, operand, width)
        for page_index, page in enumerate(pages)
        for source, target, operand, width in page
        if start <= (address := page_index * PAGE_SIZE + source) < start + size
    }
    if actual != expected:
        differing = actual.keys() ^ expected.keys() or {
            offset for offset in actual if actual[offset] != expected[offset]
        }
        raise ValueError(f"{label}: relocation differs at code offset {start + min(differing):#x}")


def verify(reference, nasm):
    with TemporaryDirectory(prefix="lot7p-re-") as temporary:
        work = Path(temporary)
        launcher = {name: assemble(nasm, work, f"launcher/{name}") for name in LAUNCHER_SPANS}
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
            stack_base, env_block, bss_start, bss_end = RUNTIME_GLOBALS[(version, name)]
            init, main_wrapper = STARTUP_CALLS[(version, name)]
            runtime = assemble(nasm, work, "game/runtime_entry",
                               f"-DSTACK_BASE={stack_base}", f"-DENV_BLOCK={env_block}",
                               f"-DENTRY_OFFSET={layout.entry}",
                               f"-DBSS_START={bss_start}", f"-DBSS_END={bss_end}",
                               f"-DINIT_OFFSET={init}", f"-DMAIN_WRAPPER={main_wrapper}",
                               f"-DFINI_OFFSET={init + 0x41}")
            compare(blob, data_at + layout.entry, runtime, f"{label} runtime entry")
            expected_fixups = {
                0x82: stack_base + 8, 0x88: stack_base - 12, 0x92: stack_base,
                0xA2: stack_base + 42, 0xA8: stack_base + 43, 0xDB: env_block,
                0xF0: stack_base, 0x120: env_block + 4, 0x12A: stack_base,
                0x150: stack_base + 34, 0x15F: stack_base + 36,
                0x166: stack_base + 40, 0x16D: stack_base, 0x1A8: stack_base + 40,
                0x1DE: stack_base + 32, 0x1E4: stack_base + 4,
                0x1EA: stack_base - 16, 0x1F4: bss_start,
                0x217: stack_base - 8, 0x21D: stack_base - 4,
            }
            expected = {offset: (2, target, 2) for offset, target in expected_fixups.items()}
            expected[0x70] = (1, 3, 2)
            expected[0x159] = (1, layout.entry + 0x74, 4)
            expected[0x232] = (1, layout.entry + 0x76, 4)
            expected[0x263] = (1, layout.entry + 0x74, 4)
            for offset in (0x172, 0x1EF, 0x20B):
                expected[offset] = (2, bss_end, 4)
            compare_code_fixups(pages, layout.entry, len(runtime), expected, label)

            callbacks = assemble(nasm, work, "game/runtime_callbacks", f"-DBSS_START={bss_start}")
            callback_start = layout.entry + init
            compare(blob, data_at + callback_start, callbacks, f"{label} callback dispatch")
            callback_fixups = {
                0x05: (2, bss_start - 0x60, 2), 0x0A: (2, bss_start - 0x30, 2),
                0x46: (2, bss_start - 0x30, 2), 0x4B: (2, bss_start - 0x24, 2),
            }
            compare_code_fixups(pages, callback_start, len(callbacks), callback_fixups, label)
            padding = layout.code_pages * PAGE_SIZE - layout.code_size
            compare(blob, data_at + layout.code_size, bytes(padding), f"{label} code padding")
            expected_size = data_at + (len(pages) - 1) * PAGE_SIZE + layout.final_page_size
            if len(blob) != expected_size:
                raise ValueError(f"{label}: trailing page size differs")
            print(f"{label}: {len(runtime) + len(callbacks)} reconstructed runtime bytes, "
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
