# Lot7P-RE

Matching reconstruction of Legend of the Seven Paladins 3D for DOS.

| Target | Current verification |
| --- | --- |
| Retail 1.00 campaign and prologue | LE loader serialization, entry code, and padding |
| 1994-11-04 patch campaign and prologue | LE loader serialization, entry code, and padding |
| Shared `75.EXE` | MZ header, launcher control flow, DOS EXEC wrapper, status reader, and launch strings |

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
