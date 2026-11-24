bits 32

; Zero alignment before the heap allocator.
runtime_padding_8:
    times 1 db 0
