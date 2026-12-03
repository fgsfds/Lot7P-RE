# Lot7P-RE

Byte-identical reconstruction of Legend of the Seven Paladins 3D for DOS.
Both releases of `LAART000.DAT` (campaign), `LTART000.DAT` (prologue), and the
shared `75.EXE` launcher build entirely from tracked source.

C conversion is on [`c-restoration`](https://github.com/fgsfds/Lot7P-RE/tree/c-restoration).
The complete assembly baseline is
[`95d1638`](https://github.com/fgsfds/Lot7P-RE/commit/95d1638e7067c37d363ccc94b3bad8846a7a3617).

## Current coverage

All five complete output hashes match in both assembly and C modes. The C build
uses 150 code registrations and nine data registrations; the launcher remains assembly.

| Classification across all five files | Bytes |
| --- | ---: |
| C instructions | 38,776 |
| C data | 29,208 |
| Remaining known assembly instructions | 869,648 |
| Unclassified data, instructions or padding | 498,432 |

C supplies 67,984 of 1,436,064 complete-file bytes (4.734051%). Remaining assembly
is **95.731509–97.243783% of instruction bytes**, depending on how unclassified
bytes are assigned. This includes the launcher and the C build's 84 handwritten
inline instruction bytes, counted as assembly above. Shared ranges count once.

## Build

Requires Python 3.10+ and NASM. Assembly mode needs no original binaries:

```text
python tools/build_game.py out --nasm <nasm>
```

For C mode, also supply the pinned Watcom 10.5, 9.01 and 9.5b tools and DOSBox
Staging 0.83.1. Each compiler must be named `wcc386.exe` under `binw`:

```text
python tools/build_game.py out --nasm <nasm> --wcc386 <watcom105>/binw/wcc386.exe --wcc386-901 <watcom901>/binw/wcc386.exe --wcc386-95b <watcom95b>/binw/wcc386.exe --dosbox <dosbox>
```

The builder checks tool identities and every complete output hash, then writes
`C-ATTRIBUTION.JSON`. Missing profiles or unsupported objects fail; C mode has
no silent assembly fallback. See [tool recovery](docs/TOOLCHAIN-RECOVERY.md).

## Verify and continue

The reference directory must contain `retail-1.00` and `patched-1994-11-04`:

```text
python tools/verify.py <references> --nasm <nasm>
python -m unittest discover -s tests
```

Set `LOT7P_TEST_NASM` to enable isolated assembly builds in the test suite.
C qualification, optional C integration tests and partial builders are documented
in the [workflow](docs/RESTORATION-WORKFLOW.md).

- [Restoration workflow and compiler profiles](docs/RESTORATION-WORKFLOW.md)
- [Executable layout, source references and porting pitfalls](docs/RECONSTRUCTION.md)
- [Unresolved compiler attempts](docs/C-RESTORATION-ATTEMPTS.md)
- [Research/review routing](docs/RESTORATION-AGENTS.md)
- [Historical source licenses](LICENSES/README.md)
