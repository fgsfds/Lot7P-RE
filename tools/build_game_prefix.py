"""Build the source-only MZ stub plus LE loader, excluding game payloads."""

import argparse
from pathlib import Path
from tempfile import TemporaryDirectory

from build_dos_stub import build_dos_stub
from build_le_loader import LOADER_TARGETS, build_le_loader


def build_game_prefix(nasm, work, version, name):
    return build_dos_stub(nasm, work) + build_le_loader(nasm, work, version, name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", choices=sorted({k[0] for k in LOADER_TARGETS}))
    parser.add_argument("program", choices=sorted({k[1] for k in LOADER_TARGETS}))
    parser.add_argument("output", type=Path, help="prefix fragment, not a complete game")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="lot7p-game-prefix-") as directory:
        prefix = build_game_prefix(args.nasm.resolve(strict=True), Path(directory),
                                   args.version, args.program)
    args.output.write_bytes(prefix)


if __name__ == "__main__":
    main()
