bits 32

; Compare the signature after a real-mode interrupt vector with SpaceWare (R).
; EAX: interrupt number. Return EAX: one for a matching signature, zero otherwise.
; The first three vector bytes are skipped before comparing the signature.
detect_spaceware:
    push strict dword 0x34
    call CHECK_STACK
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x18
    mov dword [ebp - 0x10], eax
    mov dword [ebp - 4], SPACEWARE_SIGNATURE
    mov eax, dword [ebp - 0x10]
    call GET_REAL_MODE_VECTOR
    mov ebx, edx
    mov ecx, eax
    mov word [ebp - 0x14], bx
    mov dword [ebp - 0x18], ecx
    mov dword [ebp - 0xc], 0
    cmp dword [ebp - 0x18], 0
    jne short .skip_vector_jump
    cmp word [ebp - 0x14], 0
    jne short .skip_vector_jump
    mov dword [ebp - 8], 0
    jmp short .return
.skip_vector_jump:
    mov eax, dword [ebp - 0x14]
    add dword [ebp - 0x18], 3
    mov word [ebp - 0x14], ax
.compare_signature:
    mov eax, dword [ebp - 4]
    cmp byte [eax], 0
    je short .signature_done
    cmp dword [ebp - 0xc], 0
    je short .compare_byte
.signature_done:
    jmp short .result
.compare_byte:
    lgs eax, [ebp - 0x18]
    mov edx, dword [ebp - 0x14]
    inc dword [ebp - 0x18]
    mov word [ebp - 0x14], dx
    mov edx, dword [ebp - 4]
    inc dword [ebp - 4]
    mov al, byte gs:[eax]
    cmp al, byte [edx]
    je short .next_byte
    mov dword [ebp - 0xc], 1
.next_byte:
    jmp short .compare_signature
.result:
    cmp dword [ebp - 0xc], 0
    jne short .not_found
    mov dword [ebp - 8], 1
    jmp short .return
.not_found:
    mov dword [ebp - 8], 0
.return:
    mov eax, dword [ebp - 8]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
