# Lot7P-RE

Matching reconstruction of Legend of the Seven Paladins 3D for DOS.

| Release | Program | Restoration |
| --- | --- | ---: |
| Retail 1.00 | `LAART000.DAT` | 25.10% |
| Retail 1.00 | `LTART000.DAT` | 34.11% |
| 1994-11-04 patch | `LAART000.DAT` | 24.65% |
| 1994-11-04 patch | `LTART000.DAT` | 33.26% |
| Both releases | `75.EXE` | 100.00% |

Restoration is the fraction of each original file independently reproduced
and checked byte for byte, including reproducible padding. Shared ranges
checked by multiple routines count once. The verifier
reports LE loader bytes separately because it still reads their relocation
records from the originals.

## Build the launcher

Run with Python 3.10 or later and NASM.

```text
python tools/build_launcher.py 75.EXE --nasm /path/to/nasm
```

This builds the shared launcher from source and checks its SHA-256 before
writing the executable.

## Verify

Run with Python 3.10 or later and NASM. Use the archive's `binaries/lot7p`
directory, with both version subdirectories intact.

```text
python tools/verify.py /path/to/archive/binaries/lot7p --nasm /path/to/nasm
```

The verifier checks the complete launcher and the reconstructed game
spans byte for byte against both releases. The four game executables
remain in progress. Their LE loaders are re-encoded from metadata and
fixups read from the originals.

[Executable layout and launcher findings](docs/RECONSTRUCTION.md)

Coverage accounting tests:

```text
python -m unittest discover -s tests
```
