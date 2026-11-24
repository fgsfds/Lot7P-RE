bits 32

; Voice runtime operation at the original retail campaign entry 0x2f680; retain flags, record fields, and callback ordering.
initialize_voice_runtime:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ah, 1
    xor dl, dl
    xor ecx, ecx
    mov byte [VOICE_RUNTIME_ACTIVE], ah
    mov byte [VOICE_RUNTIME_FLAG_1], dl
    mov byte [VOICE_RUNTIME_FLAG_0], dl
    mov eax, VOICE_RECORDS
    jmp short .branch_9a
.branch_25:
    mov word [eax], 0
    mov byte [eax + 2], 0
    mov byte [eax + 3], 0
    mov dword [eax + 4], 0
    mov dword [eax + 0x10], 0
    mov dword [eax + 0xc], 0
    mov dword [eax + 0x18], 0
    mov dword [eax + 0x1c], 0
    mov dword [eax + 0x28], 0
    mov byte [eax + 0x3e], 3
    mov byte [eax + 0x3f], 3
    mov dword [eax + 0xd9], 0
    xor ebx, ebx
.branch_70:
    lea edx, [ebx*4]
    add edx, ebx
    mov dword [nosplit eax + edx*2 + 0x43], 0
    mov dword [nosplit eax + edx*2 + 0x47], 0
    inc ebx
    mov byte [nosplit eax + edx*2 + 0x4b], 0
    cmp ebx, 0xf
    jl short .branch_70
    inc ecx
    add eax, strict dword 0xdd
.branch_9a:
    cmp cx, word [VOICE_COUNT]
    jb short .branch_25
    xor ebx, ebx
    mov eax, VOICE_TIMER_CALLBACK
    mov word [ACTIVE_VOICE_COUNT], bx
    call VOICE_HELPER_355DC
    test eax, eax
    jne short .branch_c8
    mov eax, VOICE_INTERRUPT_CALLBACK
    call VOICE_HELPER_35614
    test eax, eax
    je short .branch_cd
.branch_c8:
    mov eax, 8
.branch_cd:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
