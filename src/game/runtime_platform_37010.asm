bits 32

; Runtime platform operation at original retail campaign entry 0x37010; retain registers, port I/O, records, and error paths.
runtime_platform_37010:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ah, byte [ebx + 0x48]
    mov ecx, dword [ebx + 0x14]
    test ah, 1
    je short .branch_26
    mov eax, ecx
    call FUNCTION_35A80
    mov edx, eax
    jmp short .branch_28
.branch_26:
    mov edx, ecx
.branch_28:
    mov eax, edx
    xor ah, dh
    shr edx, 7
    and edx, strict dword 0x1fff
    mov word [ebx + 0x20], dx
    and al, 0x7f
    mov edx, dword [ebx]
    shl eax, 9
    add ecx, edx
    mov dl, byte [ebx + 0x48]
    mov word [ebx + 0x1e], ax
    test dl, 1
    je short .branch_59
    mov eax, ecx
    call FUNCTION_35A80
    mov edx, eax
    jmp short .branch_5b
.branch_59:
    mov edx, ecx
.branch_5b:
    mov eax, edx
    xor ah, dh
    and al, 0x7f
    shl eax, 9
    mov word [ebx + 0x22], ax
    mov eax, edx
    shr eax, 7
    and eax, strict dword 0x1fff
    mov word [ebx + 0x24], ax
    mov al, byte [ebx + 0x34]
    and al, 0xf
    xor ah, ah
    mov dx, word [ebx + 0x22]
    shl eax, 5
    or edx, eax
    mov word [ebx + 0x22], dx
    mov ecx, dword [ebx + 4]
    mov eax, dword [ebx + 0x14]
    mov dh, byte [ebx + 0x48]
    add eax, ecx
    test dh, 1
    je short .branch_9f
    call FUNCTION_35A80
.branch_9f:
    mov edx, eax
    mov eax, edx
    xor ah, dh
    and al, 0x7f
    shl eax, 9
    mov word [ebx + 0x26], ax
    mov al, byte [ebx + 0x34]
    shr edx, 7
    and al, 0xf0
    and edx, strict dword 0x1fff
    xor ah, ah
    mov cx, word [ebx + 0x26]
    add eax, eax
    mov word [ebx + 0x28], dx
    or ecx, eax
    mov word [ebx + 0x26], cx
    mov cl, byte [ebx + 0x48]
    mov eax, dword [ebx + 0x14]
    test cl, 1
    je short .branch_ea
    mov edx, dword [ebx + 0x30]
    sub edx, 2
    add eax, edx
    call FUNCTION_35A80
    mov edx, eax
    jmp short .branch_f0
.branch_ea:
    add eax, dword [ebx + 0x30]
    lea edx, [eax - 1]
.branch_f0:
    mov eax, edx
    xor ah, dh
    and al, 0x7f
    shr edx, 7
    shl eax, 9
    and edx, strict dword 0x1fff
    mov word [ebx + 0x2a], ax
    mov word [ebx + 0x2c], dx
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    mov ax, word [nosplit eax*2 + STATE_3328]
    mov edx, eax
    xor ecx, ecx
    xor eax, eax
    and edx, strict dword 0xffff
    mov ax, word [ebx + 0x1a]
    shl edx, 9
    sar eax, 1
    mov cx, word [ebx + 0x1a]
    add eax, edx
    xor edx, edx
    div ecx
    mov word [ebx + 0x2e], ax
    call VOICE_LEAVE_CRITICAL
    popfw
    xor eax, eax
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
