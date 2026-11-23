bits 32

; Copy pixels through VESA bank switching and VGA plane packing.
copy_display_buffer:
.entry:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, edx
    mov edx, dword [COPY_PHASE]
    add edx, edx
    add eax, eax
    add edx, eax
    mov cl, byte [VESA_BANK_SHIFT]
    shl dx, cl
    cmp dl, byte [CURRENT_VESA_BANK]
    je short .select_even_planes
    mov byte [CURRENT_VESA_BANK], dl
    mov ax, 0x4f05
    xor bx, bx
    int 0x10
.select_even_planes:
    mov eax, 0x3c4
    mov edx, 0x302
    call WRITE_PORT_WORD
    mov edi, 0xa0000
    mov esi, ebp
    mov ecx, 0x1f40
.copy_even_pixels:
    mov al, byte [esi + 4]
    mov ah, byte [esi + 6]
    shl eax, 0x10
    mov al, byte [esi]
    mov ah, byte [esi + 2]
    add esi, 8
    mov dword [edi], eax
    add edi, 4
    dec ecx
    jne short .copy_even_pixels
    mov eax, 0x3c4
    mov edx, 0xc02
    call WRITE_PORT_WORD
    lea esi, [ebp + 1]
    mov edi, 0xa0000
    mov ecx, 0x1f40
.copy_odd_pixels:
    mov al, byte [esi + 4]
    mov ah, byte [esi + 6]
    shl eax, 0x10
    mov al, byte [esi]
    mov ah, byte [esi + 2]
    add esi, 8
    mov dword [edi], eax
    add edi, 4
    dec ecx
    jne short .copy_odd_pixels
    jmp near RETURN_FIVE_REGISTERS
