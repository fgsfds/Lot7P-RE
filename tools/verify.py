"""Verify the pinned originals and compare reconstructed Lot7P sections."""

import argparse
import hashlib
from pathlib import Path
import subprocess
from struct import pack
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


# Wrapper-relative call targets and the data-object address of argv.
MAIN_WRAPPER_LAYOUTS = {
    (RETAIL, "LAART000.DAT"): (0xF5D98, -0x2DDBC, -0xAD04),
    (RETAIL, "LTART000.DAT"): (0xF6428, -0x25FBF, -0xACE4),
    (PATCH, "LAART000.DAT"): (0xF84A8, -0x2DD7A, -0xAD45),
    (PATCH, "LTART000.DAT"): (0xF8654, -0x26051, -0xAD15),
}


# Callback order in the data object. For corresponding Watcom routine
# targets, most patched offsets move by the same amount within each program.
RETAIL_CALLBACKS = {
    "LAART000.DAT": (
        0x2E7B4, 0x25F8C, 0x2EE24, 0x348EE, 0x366EE, 0x30E00, 0x36995, 0x3774B,
        0x3492B, 0x30E05, 0x2F680, 0x30A64, 0x316D0, 0x35CBC, 0x36140, 0x37160,
    ),
    "LTART000.DAT": (
        0x26A94, 0x1E264, 0x27104, 0x2CC6D, 0x2E9CE, 0x290E0, 0x2EC75, 0x2FA2B,
        0x2CCAA, 0x290E5, 0x27960, 0x28D44, 0x299B0, 0x2DF9C, 0x2E420, 0x2F440,
    ),
}
CALLBACK_SECTION_SHIFT = {"LAART000.DAT": -0x130, "LTART000.DAT": -0x20}
CALLBACK_PRIORITY = (32, 32, 32, 32, 32, 1, 2, 32, 32, 1, 1, 0, 2, 0, 0, 0)


def callback_targets(version, name):
    if version == RETAIL:
        return RETAIL_CALLBACKS[name]
    targets = [address + CALLBACK_SECTION_SHIFT[name] for address in RETAIL_CALLBACKS[name]]
    targets[1] = {"LAART000.DAT": 0x25E38, "LTART000.DAT": 0x1E230}[name]
    return targets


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


def compare_fixups(pages, start, size, expected, label):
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
        raise ValueError(f"{label}: relocation differs at mapped offset {start + min(differing):#x}")


def verify_callback_data(blob, data_at, layout, pages, bss_start, targets, label):
    table = b"".join(pack("<BBI", 0, priority, target)
                     for priority, target in zip(CALLBACK_PRIORITY, targets, strict=True))
    start = layout.code_pages * PAGE_SIZE + bss_start - len(table)
    # The final high byte is supplied by the loader's zero-filled page tail.
    stored_end = layout.code_pages * PAGE_SIZE + (layout.data_pages - 1) * PAGE_SIZE + layout.final_page_size
    stored_size = stored_end - start
    if stored_size != len(table) - 1 or table[-1] != 0:
        raise ValueError(f"{label}: unexpected callback table truncation")
    compare(blob, data_at + start, table[:stored_size], f"{label} callback tables")
    expected = {6 * index + 2: (1, target, 4)
                for index, target in enumerate(targets)}
    compare_fixups(pages, start, len(table), expected, label)
    return stored_size


def verify(reference, nasm):
    with TemporaryDirectory(prefix="lot7p-re-") as temporary:
        work = Path(temporary)
        launcher = {name: assemble(nasm, work, f"launcher/{name}") for name in LAUNCHER_SPANS}
        thunks = assemble(nasm, work, "game/runtime_callback_thunks")
        for (version, name), sha256 in TARGETS.items():
            label = f"{version}/{name}"
            blob = (reference / version / name).read_bytes()
            if hashlib.sha256(blob).hexdigest() != sha256:
                raise ValueError(f"{label}: unexpected SHA-256")
            if name == "75.EXE":
                for span, offset in LAUNCHER_SPANS.items():
                    compare(blob, offset, launcher[span], f"{label} {span}")
                matched = sum(map(len, launcher.values()))
                print(f"{label}: {matched}/{len(blob)} restored bytes ({matched / len(blob):.2%})")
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
                0x288: stack_base + 34, 0x291: stack_base + 34,
            }
            expected = {offset: (2, target, 2) for offset, target in expected_fixups.items()}
            expected[0x70] = (1, 3, 2)
            expected[0x159] = (1, layout.entry + 0x74, 4)
            expected[0x232] = (1, layout.entry + 0x76, 4)
            expected[0x263] = (1, layout.entry + 0x74, 4)
            for offset in (0x172, 0x1EF, 0x20B):
                expected[offset] = (2, bss_end, 4)
            compare_fixups(pages, layout.entry, len(runtime), expected, label)

            arguments, game_main, runtime_exit = MAIN_WRAPPER_LAYOUTS[(version, name)]
            retail = version == RETAIL
            wrapper = assemble(nasm, work, "game/main_wrapper",
                               f"-DSTACK_BASE={stack_base}", f"-DARGUMENTS={arguments}",
                               f"-DSTACK_AVAILABLE={0x35A + retail}",
                               f"-DPREPARE_ARGS={0x6345 + retail}", f"-DGAME_MAIN={game_main}",
                               f"-DRUNTIME_EXIT={runtime_exit}", f"-DRETAIL_BUILD={int(retail)}")
            if len(wrapper) != init - main_wrapper:
                raise ValueError(f"{label}: wrapper does not end at initializer")
            wrapper_start = layout.entry + main_wrapper
            compare(blob, data_at + wrapper_start, wrapper, f"{label} main wrapper")
            compare_fixups(pages, wrapper_start, len(wrapper), {
                0x06: (2, stack_base + 12, 2), 0x25: (2, stack_base + 12, 2),
                0x2C: (2, stack_base + 16, 2), 0x37: (2, arguments, 4),
                0x3C: (2, arguments + 4, 4),
            }, label)

            callbacks = assemble(nasm, work, "game/runtime_callbacks", f"-DBSS_START={bss_start}")
            callback_start = layout.entry + init
            compare(blob, data_at + callback_start, callbacks, f"{label} callback dispatch")
            callback_fixups = {
                0x05: (2, bss_start - 0x60, 2), 0x0A: (2, bss_start - 0x30, 2),
                0x46: (2, bss_start - 0x30, 2), 0x4B: (2, bss_start - 0x24, 2),
            }
            compare_fixups(pages, callback_start, len(callbacks), callback_fixups, label)
            targets = callback_targets(version, name)
            table_bytes = verify_callback_data(blob, data_at, layout, pages, bss_start, targets, label)
            selector = assemble(nasm, work, "game/save_stack_selector", f"-DENV_BLOCK={env_block}")
            compare(blob, data_at + targets[1], selector, f"{label} save stack selector")
            compare_fixups(pages, targets[1], len(selector), {2: (2, env_block + 16, 2)}, label)
            compare(blob, data_at + targets[5], thunks, f"{label} runtime callback thunks")
            compare_fixups(pages, targets[5], len(thunks), {}, label)
            padding = layout.code_pages * PAGE_SIZE - layout.code_size
            compare(blob, data_at + layout.code_size, bytes(padding), f"{label} code padding")
            expected_size = data_at + (len(pages) - 1) * PAGE_SIZE + layout.final_page_size
            if len(blob) != expected_size:
                raise ValueError(f"{label}: trailing page size differs")
            matched = len(runtime) + len(wrapper) + len(callbacks) + table_bytes + len(selector) + len(thunks) + padding
            print(f"{label}: {matched}/{len(blob)} restored bytes ({matched / len(blob):.2%}), "
                  f"{len(loader)} loader bytes checked separately")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path,
                        help="archive binaries/lot7p directory")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    verify(args.reference, args.nasm.resolve(strict=True))


if __name__ == "__main__":
    main()
