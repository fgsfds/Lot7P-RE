bits 32

; Runtime platform operation at original retail campaign entry 0x36b20; retain registers, port I/O, records, and error paths.
runtime_platform_36b20:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov ebx, eax
    shl eax, 4
    add eax, ebx
    add eax, strict dword STATE_F5F7C
    mov word [eax + 0xf], dx
    mov ebx, edx
    xor bh, dh
    and bl, 3
    cmp edx, 3
    jg short .branch_45
    mov word [eax + 9], 0xa
    mov word [eax + 0xb], 0xb
    mov word [eax + 0xd], 0xc
    mov ecx, ebx
    add ecx, ebx
    mov word [eax + 5], cx
    mov cx, word [eax + 5]
    or cl, 1
    jmp short .branch_6b
.branch_45:
    mov word [eax + 9], 0xd4
    mov word [eax + 0xb], 0xd6
    mov word [eax + 0xd], 0xd8
    mov ecx, ebx
    shl ecx, 2
    mov esi, ecx
    or esi, strict dword 0xc0
    mov word [eax + 5], si
    or cl, 0xc2
.branch_6b:
    mov word [eax + 7], cx
    mov byte [eax + 1], bl
    or bl, 4
    mov byte [eax], bl
    mov dl, byte [nosplit edx*2 + STATE_33D0]
    mov byte [eax + 2], dl
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
