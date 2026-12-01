# Current C restoration attempts

The string-comparison, bounded-copy, and scanner callback experiments are resolved.
These routines now
qualify with the pinned Watcom 9.01 frontend and code generator. Their accepted
findings are recorded in [Reconstruction notes](RECONSTRUCTION.md). No unresolved
probe from this batch is carried forward.

Full C conversion remains in progress; measured coverage is in [README](../README.md).

The stream-flush scheduling blocker is also resolved. An empty conservative
ESI-clobber declaration after the volatile errno write preserves the original
store/result order without emitting instructions. The accepted fix and its
fresh production evidence are recorded in [Reconstruction notes](RECONSTRUCTION.md).
