"""Build the byte-identical Lot7P DOS launcher from assembly source."""

import argparse
from pathlib import Path
from tempfile import TemporaryDirectory

from verify import build_launcher


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="path for the rebuilt 75.EXE")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    nasm = args.nasm.resolve(strict=True)
    with TemporaryDirectory(prefix="lot7p-launcher-") as directory:
        executable = build_launcher(nasm, Path(directory))
    args.output.write_bytes(executable)


if __name__ == "__main__":
    main()
