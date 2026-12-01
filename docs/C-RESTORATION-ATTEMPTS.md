# Current C restoration attempts

The string-comparison, bounded-copy, and scanner callback experiments are resolved.
These routines now
qualify with the pinned Watcom 9.01 frontend and code generator. Their accepted
findings are recorded in [Reconstruction notes](RECONSTRUCTION.md). No unresolved
probe from this batch is carried forward.

Full C conversion remains in progress; measured coverage is in [README](../README.md).

## Stream flushing

The 171-byte `flush_stream` remains assembly. Watcom 9.01 with
`-4r -ms -fpc -s -or` matches its complete call-zeroed template except at
`0x55..0x5f`: the compiler assigns `ESI = -1` before storing errno 12,
whereas the original stores errno first. Explicit branch structure, an empty
ESI identity, and a volatile errno store recover the original branch forms
but do not constrain these independent instructions. Replacing `-4r` with
`-3r` produces the same bytes and fixups; changing the target CPU is not a fix.
The four reference spans share this mismatch. Call operands are at offsets
15, 71, 81, and 137, including two references to the errno getter.

Evidence is retained under ignored `work/flush-branch-research/`, particularly
`SCHEDULING-PROOF.JSON`, `CPU-TARGET-PROOF.JSON`, and `esi-volatile.c`.
The next useful hypothesis is an expression or register-lifetime constraint
that creates a real compiler dependency after the errno store without adding
instructions or changing observable memory effects. Instruction shuffling
and accepting a merely equivalent template would not qualify.
