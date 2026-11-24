"""Build a pinned LE loader fragment from assembly, without original files.

The fragment starts at file offset 0x28B8. It excludes the DOS extender stub
and both object payloads, and is not a complete or runnable game executable.
"""

import argparse
import hashlib
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
LOADER_TARGETS = {
    ("retail-1.00", "LAART000.DAT"): (
        0, 98_632, "cae15e525fb8c059583f74a75cc0e6efbae4632f5e2b610e8033d35b8711aafd"),
    ("retail-1.00", "LTART000.DAT"): (
        1, 83_272, "ebb0f5eadd329863957a3cdd629b7d9ec7bb7f2c289f2c459162568be4adf0b9"),
    ("patched-1994-11-04", "LAART000.DAT"): (
        2, 98_120, "89456ee6cf9f7c465802a9ae5ce03eb6ce7a25a12a482f89aa9719d7aedb226f"),
    ("patched-1994-11-04", "LTART000.DAT"): (
        3, 82_760, "02ca3ad4fac5db9c725da7918a1c1613731ff414ba8eefbd819927ad9d5de1fe"),
}


def build_le_loader(nasm, work, version, name):
    """Assemble declarations and require the pinned fragment size and SHA-256."""
    variant, size, expected_hash = LOADER_TARGETS[version, name]
    source = ROOT / "src/game/le_loader.asm"
    output = Path(work) / f"le-loader-{variant}.bin"
    subprocess.run([str(nasm), "-f", "bin", "-I", source.parent.as_posix() + "/",
                    f"-DLOADER_VARIANT={variant}", str(source), "-o", str(output)],
                   check=True)
    fragment = output.read_bytes()
    if len(fragment) != size:
        raise ValueError(f"{version}/{name}: wrong LE loader size")
    if hashlib.sha256(fragment).hexdigest() != expected_hash:
        raise ValueError(f"{version}/{name}: LE loader SHA-256 differs")
    return fragment


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", choices=sorted({key[0] for key in LOADER_TARGETS}))
    parser.add_argument("program", choices=sorted({key[1] for key in LOADER_TARGETS}))
    parser.add_argument("output", type=Path, help="output fragment, not a game executable")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    nasm = args.nasm.resolve(strict=True)
    with TemporaryDirectory(prefix="lot7p-le-loader-") as temporary:
        fragment = build_le_loader(nasm, Path(temporary), args.version, args.program)
    args.output.write_bytes(fragment)


if __name__ == "__main__":
    main()
