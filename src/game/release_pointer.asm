bits 32

; Free a nonnull allocation and clear its pointer slot.
; EAX: pointer slot. Return -1 for a null pointer, otherwise free, clear, and return zero.
release_pointer:
    push strict dword 0xc
    call CHECK_STACK
    push ebx
    push edx
    mov edx, eax
    mov ebx, dword [eax]
    test ebx, ebx
    jne short .release
    mov eax, 0xffffffff
    pop edx
    pop ebx
    ret
.release:
    mov eax, ebx
    call FREE_MEMORY
    mov dword [edx], 0
    xor eax, eax
    pop edx
    pop ebx
    ret
