# Lot7P-RE

Matching reconstruction of Legend of the Seven Paladins 3D for DOS.

| Release | Program | Source coverage | Payload share of file |
| --- | --- | ---: | ---: |
| Retail 1.00 | `LAART000.DAT` | 100.00% | 70.79% |
| Retail 1.00 | `LTART000.DAT` | 100.00% | 71.18% |
| 1994-11-04 patch | `LAART000.DAT` | 100.00% | 71.52% |
| 1994-11-04 patch | `LTART000.DAT` | 100.00% | 72.04% |
| Both releases | `75.EXE` | 100.00% | N/A |

Source coverage is the fraction of each original file independently assembled
from tracked declarations and checked byte for byte, including reproducible
padding. Shared ranges count once. It includes the independently built DOS stub and
LE header, tables, fixup records, and loader padding. The payload-share column is
the fraction of each whole file occupied by reconstructed object payloads. It excludes DOS stub and LE loader bytes; values below 100% do not
mean those bytes are missing. Complete source coverage is 100%.
All four complete game images and the shared launcher now build without originals
and match their pinned SHA-256 values. An isolated integration test repeats the
build with neither the archive nor the verifier/parser present. Production C
attribution is currently 0.00%; C replacements must retain these exact outputs.

[Human-readable retail-to-patch changelog](docs/PATCH-1994-11-04.md)

## Build all complete images

```text
python tools/build_game.py /path/to/output-directory --nasm /path/to/nasm
```

This builds both releases of `LAART000.DAT` and `LTART000.DAT`, plus the shared
`75.EXE`. It assembles tracked source, rejects unspecified bytes and conflicting
fragments, and checks each complete SHA-256 before writing the image. No original
executables, archive, LE parser, or verifier are needed by this build.

The static manifest records source paths, NASM definitions, placements, and slices.
To regenerate it during development after qualification against pinned originals:

```text
python tools/record_game_build_manifest.py /path/to/archive/binaries/lot7p --nasm /path/to/nasm
```

Set `LOT7P_TEST_NASM` and run `python -m unittest discover -s tests -v` to exercise
the complete build from an isolated minimal source tree.

## Build the launcher

Run with Python 3.10 or later and NASM.

```text
python tools/build_launcher.py 75.EXE --nasm /path/to/nasm
```

This builds the shared launcher from source and checks its SHA-256 before
writing the executable.

## Build an LE loader fragment

```text
python tools/build_le_loader.py retail-1.00 LAART000.DAT retail-LA.le-loader.bin --nasm /path/to/nasm
```

Choose either release and either game program. This builds and hash-checks
only the LE loader fragment from assembly declarations, without original
files. It excludes the DOS extender stub and object payloads and is not a
runnable game executable.

## Verify

Run with Python 3.10 or later and NASM. Use the archive's `binaries/lot7p`
directory, with both version subdirectories intact.

```text
python tools/verify.py /path/to/archive/binaries/lot7p --nasm /path/to/nasm
```

The verifier checks the complete launcher and the reconstructed game
spans byte for byte against both releases. The four complete game executables also
pass the standalone production build. LE loader fragments are assembled from tracked source
and hash-checked. Reference metadata is still parsed to locate payload spans
and check their fixups; it is not a loader-build input.

[Executable layout and launcher findings](docs/RECONSTRUCTION.md)

Coverage accounting tests:

```text
python -m unittest discover -s tests
```

Set `LOT7P_TEST_NASM` to the NASM executable to enable the isolated prefix
build test. It copies only stub/loader source and their builders into a fresh tree,
without the archive, `le.py`, or `verify.py`, and builds all four variants.

## Build a game prefix

```text
python tools/build_game_prefix.py retail-1.00 LAART000.DAT retail-LA.game-prefix.bin --nasm /path/to/nasm
```

This combines the shared source-built DOS stub and the selected LE loader.
The prefix excludes both game object payloads and is not a complete game.
`build_dos_stub.py` can also build the shared stub separately. The isolated
integration test now builds all four prefixes without reference files.
