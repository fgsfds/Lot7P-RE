# Historical toolchains

Tool identities and profile flags are authoritative in `tools/build_c.py`.
Keep binaries, media and recovery logs outside tracked source. Compilers must
be named `binw/wcc386.exe`, with their required sibling runtime/code generator.
Recovery does not establish the game's original compiler identity.

## Watcom 9.01

The pinned frontend reports 9.01. Media:
[Watcom C/C++ 9.01d ZIP](https://archive.org/download/watcom-c-cpp-compilers-collection/watcom-9.01d/Watcom%20-%20C++%209.01d.zip),
SHA-256 `9fb9ab0a405859ad0ac59fc54b15f673155472a09e198101dd341c4bd9489630`.
Original WPACK extracts `01/WCC386.DOS` and `01/386WCGL.WPK`; normalize the results
to `binw/wcc386.exe` and `binw/386wcgl.exe`. Both output pins are checked by
`build_c.py`; this profile does not use DOS/4GW or W32RUN. Local recovered tools
are in ignored `work/toolchain-recovery/binw/`.

## Watcom 9.5b

`tools/recover_watcom95b.py` reconstructs the pinned compiler and DOS/4GW from
local original media, using original BPATCH updates. It does not download/install
software. Hold the exclusive compiler/DOSBox lease and use a fresh output path:

```text
python tools/recover_watcom95b.py <media.zip> work/recovered-95b --wpack <WPACK.EXE> --dosbox <dosbox.exe>
```

| Input | SHA-256 |
| --- | --- |
| `Sybase - Watcom C++ 9.5b.zip` | `7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f` |
| WPACK 1.3 | `bd223fac731fdb087aa4445077abfa78d6ab4adf4f345c73b44ac2e6a08ebf92` |
| DOSBox Staging 0.83.1 | `c519d2bea066a11fae2c3c5baab4ec7c08db5b92200aa7dd7bc348682262e59e` |

Media is preserved in the
[Watcom collection](https://archive.org/details/watcom-c-cpp-compilers-collection)
at `watcom-9.5/discmaster/Sybase - Watcom C++ 9.5b.zip`; the
[preservation checksum index](https://github.com/second-impressions/watcom-compilers/blob/main/scripts/SHA256SUMS)
also identifies it. Supply the separately pinned unpacker explicitly; locally it
is `work/toolchain-recovery/WPACK.EXE`.

The script checks inputs before creating output, runs serialized windowless
unpack/patch phases, and publishes canonical tools only after both hashes match:

| Output | SHA-256 |
| --- | --- |
| `binw/wcc386.exe` | `5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc` |
| `binw/dos4gw.exe` | `580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3` |

`RECOVERY.JSON` records input/output identities; `recovery/` keeps packages,
commands and diagnostics. Failures retain evidence without a success receipt;
existing output paths are never replaced. Freeze inputs and wait/reap each owned
DOSBox process before launching another. The real-media receipt is retained in
ignored `work/toolchain-95b-verified/`; unit fixtures stub DOSBox.

Recovered tools enable probes, not acceptance. Successful compilation, complete
span/LE qualification and five fresh source-only image hashes are still required.
