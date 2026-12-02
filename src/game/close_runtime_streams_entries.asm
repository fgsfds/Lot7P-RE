bits 32

; Preserve both original public entries and their fallthrough into the C helper.
close_runtime_streams:
    xor eax, eax
    jmp short close_runtime_streams_entry_end
close_nonstandard_runtime_streams:
    mov eax, 5
close_runtime_streams_entry_end:
