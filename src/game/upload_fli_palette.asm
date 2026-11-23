bits 32

; Write 256 RGB triples to VGA DAC ports and reset the overscan color.
; EAX: palette chunk data. Entries begin four bytes into the chunk body.
upload_fli_palette:
%if !PATCHED
    push strict dword 0x14
    call CHECK_STACK
%endif
    push ebx
    push ecx
    push edx
    push esi
    mov esi, eax
    mov eax, 0x3c8
    xor edx, edx
    call WRITE_PORT_BYTE
    xor ecx, ecx
.rgb_entry:
    mov ebx, ecx
    shl ebx, 2
    sub ebx, ecx
    movzx edx, byte [esi + ebx + 4]
    mov eax, 0x3c9
    call WRITE_PORT_BYTE
    movzx edx, byte [esi + ebx + 5]
    mov eax, 0x3c9
    call WRITE_PORT_BYTE
    movzx edx, byte [esi + ebx + 6]
    mov eax, 0x3c9
    call WRITE_PORT_BYTE
    inc ecx
    cmp ecx, strict dword 0x100
    jb short .rgb_entry
    mov eax, 0x3da
    call READ_PORT_BYTE
    mov eax, 0x3c0
    mov edx, 0x11
    call WRITE_PORT_BYTE
    mov eax, 0x3c0
    xor edx, edx
    call WRITE_PORT_BYTE
    mov eax, 0x3c0
    mov edx, 0x20
    call WRITE_PORT_BYTE
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
