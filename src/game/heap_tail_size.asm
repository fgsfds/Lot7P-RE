bits 32

; Return trailing region size only when it reaches the current program break.
heap_tail_size:
    push edx
    cmp dword [HEAP_BLOCK_HEAD], 0
    je short .no_tail
    mov eax, dword [HEAP_LAST_REGION]
    mov edx, dword [eax]
    add edx, eax
    add edx, 8
    cmp edx, dword [PROGRAM_BREAK]
    jne short .no_tail
    mov eax, dword [eax]
    jmp short .done
.no_tail:
    xor eax, eax
.done:
    pop edx
    ret
