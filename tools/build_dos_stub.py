"""Build the shared DOS stub from source; this is not a complete game image."""

import argparse
import hashlib
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
STUB_SIZE = 0x28B8
STUB_SHA256 = "07e5121527210a212101d84253200892b61840fc02925c2638753392cc72c9d4"


def build_dos_stub(nasm, work):
    output = Path(work) / "dos-stub.bin"
    subprocess.run([str(nasm), "-f", "bin", str(ROOT / "src/game/dos_stub.asm"),
                    "-o", str(output)], check=True)
    stub = output.read_bytes()
    if len(stub) != STUB_SIZE or hashlib.sha256(stub).hexdigest() != STUB_SHA256:
        raise ValueError("DOS stub differs from its pinned size or SHA-256")
    return stub


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    nasm = args.nasm.resolve(strict=True)
    with TemporaryDirectory(prefix="lot7p-dos-stub-") as directory:
        stub = build_dos_stub(nasm, Path(directory))
    args.output.write_bytes(stub)


if __name__ == "__main__":
    main()
