bits 32

; Voice runtime operation at the original retail campaign entry 0x2f758; retain flags, record fields, and callback ordering.
write_voice_addresses:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 8
    mov dword [ebp - 0x10], edx
    mov edi, ebx
    mov dword [ebp - 0xc], ecx
    imul esi, eax, 0xdd
    add esi, strict dword VOICE_RECORDS
    call WRITE_VOICE_ADDRESS
    mov ah, byte [esi + 2]
    test ah, 8
    je short .branch_4d
    test ah, 1
    je short .branch_33
    mov eax, dword [esi + 0x3a]
    jmp short .branch_38
.branch_33:
    mov eax, dword [esi + 0x3a]
    shr eax, 1
.branch_38:
    mov edx, dword [ebp - 0x10]
    mov ecx, dword [ebp - 0xc]
    add edx, eax
    mov eax, dword [esi + 0x3f]
    mov ebx, edi
    sar eax, 0x10
    call WRITE_VOICE_ADDRESS
.branch_4d:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret
