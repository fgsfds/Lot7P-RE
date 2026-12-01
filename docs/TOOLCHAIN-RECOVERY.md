# Recovering the pinned Watcom 9.5b research tools

The optional `watcom-9.5b` compiler profile already exists in `tools/build_c.py`.
`tools/recover_watcom95b.py` reconstructs its exact compiler and DOS/4GW runtime
from local original media. It does not download or install software. Compiler
binaries, media and detailed logs remain outside tracked source.

Required inputs:

| Input | SHA-256 |
| --- | --- |
| `Sybase - Watcom C++ 9.5b.zip` | `7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f` |
| Existing WPACK 1.3 unpacker (`work/toolchain-recovery/WPACK.EXE` here) | `bd223fac731fdb087aa4445077abfa78d6ab4adf4f345c73b44ac2e6a08ebf92` |
| Pinned DOSBox Staging 0.83.1 executable | `c519d2bea066a11fae2c3c5baab4ec7c08db5b92200aa7dd7bc348682262e59e` |

The archive is preserved in the
[Watcom compiler media collection](https://archive.org/details/watcom-c-cpp-compilers-collection)
as `watcom-9.5/discmaster/Sybase - Watcom C++ 9.5b.zip`. Its archive hash also
appears in the preservation project's
[checksum index](https://github.com/second-impressions/watcom-compilers/blob/main/scripts/SHA256SUMS).
Supply the separately pinned unpacker explicitly. The later preservation
project's metadata identifies media; the final tool pins establish identity.

Hold the workspace's exclusive compiler/DOSBox lease for this command, as for
other compiler jobs. Separate invocations are not serialized by the recovery
script. Use a fresh output path:

```text
python tools/recover_watcom95b.py /path/to/media.zip work/recovered-95b --wpack /path/to/WPACK.EXE --dosbox /path/to/dosbox.exe
```

The script checks every input before creating output, rejects existing leaf
paths including dangling links, and reads only fixed archive members. The first
windowless DOSBox phase unpacks WCC386, DOS4GW and BPATCH. The second applies the
original BPATCH update and compiler/runtime A/B patches with `-p`, the original
patcher's noninteractive switch. Each owned process is waited/reaped before the
next phase begins. The caller must keep inputs frozen during execution.

It verifies both final hashes before writing either canonical `binw` tool:

| Output | SHA-256 |
| --- | --- |
| `binw/wcc386.exe` | `5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc` |
| `binw/dos4gw.exe` | `580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3` |

`RECOVERY.JSON` records profile flags and input/output identities; `recovery/`
retains the original packages, patcher, batches and logs. A failure leaves that
evidence without a success receipt. Existing output paths are never replaced.

Use the recovered frontend with `tools/probe_c.py --profile watcom-9.5b
--wcc386 <output>/binw/wcc386.exe`. This restores the existing research route;
it does not identify the game's original compiler or qualify a C replacement.
A legal compilation, full span/LE comparisons and all five current-source hashes
remain necessary. An object emitted after a compiler error is diagnostic only.

A real-media run is retained at ignored `work/toolchain-95b-verified/`. Unit
fixtures use synthetic media and stub `subprocess.run`; they test validation,
ordering and failure handling, not DOS emulation. The dangling-link fixture
stubs filesystem metadata so it does not require Windows symlink privileges.
