# Lot7P-RE

Matching reconstruction of Legend of the Seven Paladins 3D for DOS.

| Release | Program | Restoration |
| --- | --- | ---: |
| Retail 1.00 | `LAART000.DAT` | 3.33% |
| Retail 1.00 | `LTART000.DAT` | 3.58% |
| 1994-11-04 patch | `LAART000.DAT` | 3.34% |
| 1994-11-04 patch | `LTART000.DAT` | 3.49% |
| Both releases | `75.EXE` | 26.89% |

Restoration is the fraction of each original file independently reproduced
and checked byte for byte, including reproducible padding. The verifier
reports LE loader bytes separately because it still reads their relocation
records from the originals.

## Verify

Run with Python 3.10 or later and NASM. Use the archive's `binaries/lot7p`
directory, with both version subdirectories intact.

```text
python tools/verify.py /path/to/archive/binaries/lot7p --nasm /path/to/nasm
```

The verifier pins the original files by SHA-256 and compares the assembled
spans byte for byte. The four LE loaders are re-encoded from metadata and
fixups read from the originals. Full standalone builds are still in progress.

[Executable layout and launcher findings](docs/RECONSTRUCTION.md)
