bits 32

; Allocate bytes and store the pointer through an output argument.
; EAX: pointer slot, EDX: byte count. Return zero on success, -1 on allocation failure.
allocate_pointer:
    push strict dword 8
    call CHECK_STACK
    push ebx
    mov ebx, eax
    mov eax, edx
    call ALLOCATE_MEMORY
    test eax, eax
    jne short .store_pointer
    mov eax, 0xffffffff
    pop ebx
    ret
.store_pointer:
    mov dword [ebx], eax
    xor eax, eax
    pop ebx
    ret
