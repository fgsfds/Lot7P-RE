bits 32

; Music runtime operation at original retail campaign entry 0x31654; preserve channel fields, callbacks, and record ordering.
music_operation_31654:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, edx
    call FUNCTION_33810
    xor ecx, ecx
    jmp short .branch_4a
.branch_1d:
    mov ebx, dword [edx + ecx*4 + 2]
    xor esi, esi
    jmp short .branch_3e
.branch_25:
    mov edi, dword [ebx + 0x14]
    test edi, edi
    je short .branch_3a
    mov eax, edi
    call FUNCTION_30C44
    mov dword [ebx + 0x14], 0
.branch_3a:
    inc esi
    add ebx, 0x49
.branch_3e:
    mov eax, dword [nosplit edx + ecx*2 + 0x10]
    sar eax, 0x10
    cmp esi, eax
    jl short .branch_25
    inc ecx
.branch_4a:
    movsx eax, word [edx]
    cmp ecx, eax
    jl short .branch_1d
    mov eax, edx
    mov word [edx], 0
    call FUNCTION_33908
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
