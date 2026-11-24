bits 32

; Set the runtime heap growth request to 8000h bytes.
initialize_heap_growth:
    mov dword [HEAP_GROW_SIZE], 0x8000
    ret
