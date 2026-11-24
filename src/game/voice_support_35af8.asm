bits 32

; Write the voice address registers under saved interrupt flags.
voice_support_35af8:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 4
    mov esi, eax
    pushfw
    cli
    call FUNCTION_35BFB
    mov eax, edx
    shr eax, 7
    xor dh, dh
    and eax, strict dword 0x1fff
    and dl, 0x7f
    mov edi, eax
    shl edx, 9
    xor eax, eax
    mov dword [ebp - 0xc], edx
    mov ax, word [VOICE_SELECT_PORT]
    mov edx, esi
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, di
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, word [ebp - 0xc]
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    call FUNCTION_35C22
    popfw
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret
