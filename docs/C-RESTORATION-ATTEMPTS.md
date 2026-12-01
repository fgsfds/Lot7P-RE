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

## Stream block writing

The 346-byte `write_stream_items` remains assembly. Watcom 9.01 with
`-4r -ms -fpc -s -or` matches the complete call-zeroed template of
`work/block-io-candidates/write2.c` except the independent setup moves at
`0x08..0x0e`: the original initializes EDI, saves the EDX item size, then copies
EBX to ESI; the compiler copies EBX to ESI first. The first differing byte is
`0x09`. All eight call sites are unchanged. These moves write distinct register
or stack destinations, do not change flags, and read only incoming arguments.
Equivalent runtime behavior does not qualify the differently ordered span.

Separating the saved item size and count fixes the original frame/body mismatch.
A conservative empty ESI identity with EBX clobbered produces the same object
as that closest candidate. Combining the identity with a post-volatile-save
ESI clobber instead spills the cursor and moves the total to EDI, producing
350 bytes; its first mismatch is also `0x09`. No block-writer candidate earns
production attribution.

Evidence is retained under ignored `work/block-write-probe2/`,
`work/block-write-research/`, and its `combined/` subdirectory. The next bounded
hypothesis is an empty EDI cursor identity accepting the EDX item size and
conservatively clobbering ESI, applied to the closest candidate without a
volatile size local. This would test whether setup order can be constrained
without spilling the cursor. Postcompile instruction reordering is not a fix.
