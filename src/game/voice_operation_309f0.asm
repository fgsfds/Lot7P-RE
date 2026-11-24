bits 32

; Voice runtime operation at the original retail campaign entry 0x309f0; retain flags, record fields, and callback ordering.
voice_operation_309f0:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov esi, edx
    xor ecx, ecx
    jmp short .branch_25
.branch_16:
    mov eax, ebx
    inc esi
    xor edx, edx
    inc ecx
    mov dl, byte [esi - 1]
    inc ebx
    call VOICE_HELPER_363EC
.branch_25:
    cmp ecx, 0xf
    jb short .branch_16
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
