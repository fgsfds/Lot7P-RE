bits 32

; Voice runtime operation at the original retail campaign entry 0x2fe50; retain flags, record fields, and callback ordering.
voice_operation_2fe50:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov esi, eax
    imul edx, eax, 0xdd
    xor edi, edi
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    add edx, strict dword VOICE_RECORDS
.branch_20:
    lea eax, [edi*4]
    add eax, edi
    mov dword [nosplit edx + eax*2 + 0x43], 0
    mov dword [nosplit edx + eax*2 + 0x47], 0
    inc edi
    mov byte [nosplit edx + eax*2 + 0x4b], 0
    cmp edi, 0xf
    jl short .branch_20
    mov dword [edx + 0x28], 0
    mov word [edx + 0x30], 0
    mov dword [edx + 0x36], 0
    mov eax, dword [edx + 0x18]
    mov dword [edx + 0x32], eax
    mov ah, byte [edx + 2]
    mov word [edx + 0x2e], 0
    test ah, 1
    je short .branch_71
    mov edi, dword [edx + 0x18]
    jmp short .branch_7b
.branch_71:
    mov eax, dword [edx + 0x18]
    call VOICE_HELPER_35A80
    mov edi, eax
.branch_7b:
    mov ecx, 0xa
    mov ebx, 0xb
    mov edx, edi
    mov eax, esi
    call WRITE_VOICE_ADDRESSES
    mov ecx, 2
    mov ebx, 3
    lea edx, [edi - 1]
    mov eax, esi
    call WRITE_VOICE_ADDRESSES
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
    nop
