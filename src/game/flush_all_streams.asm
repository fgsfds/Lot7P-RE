bits 32

; Select all stream flags and fall through to the masked flush entry.
flush_all_streams:
    mov eax, 0xffffffff
