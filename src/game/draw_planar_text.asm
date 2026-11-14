bits 32

%define GRAPHICS_INDEX 0x3ce
%define GRAPHICS_DATA 0x3cf
%define FRAMEBUFFER 0xa0000
%define NARROW_FONT (SPRITES - 0x4f508)
%define WIDE_FONT (NARROW_FONT + 0x400)
%define RETURN_POP_8 (-0xa699)

; Draw an eight-row glyph string in planar VGA write mode 2.
draw_planar_text:
    push esi
    push edi
    push ebp
    sub esp, 0x24
    push edx
    push ebx
    push ecx
    mov [esp + 0x20], eax
    mov edx, GRAPHICS_INDEX
    mov eax, 0x5
    out dx, al
    mov edx, GRAPHICS_DATA
    in al, dx
    and eax, 0xfc
    add eax, 0x2
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edx, GRAPHICS_INDEX
    mov eax, 0x8
    out dx, al
    cmp byte [esp + 0x44], 0x1
    jnz short .wide_font
    mov dword [esp + 0x1c], NARROW_FONT
    mov dword [esp + 0xc], 0x4
    jmp short .begin_text
.wide_font:
    mov dword [esp + 0x1c], WIDE_FONT
    mov dword [esp + 0xc], 0x8
.begin_text:
    xor edi, edi
    mov [esp + 0x18], edi
.next_character:
    mov eax, [esp + 0x40]
    mov ebp, [esp + 0x18]
    add eax, ebp
    mov dl, [eax]
    test dl, dl
    jz near .restore_write_mode
    mov [esp + 0x2c], dl

    ; Compute the mask for the current bit position.
    mov ecx, [esp + 0x20]
    xor ch, ch
    and cl, 0x7
    lea eax, [ebp + 0x1]
    mov [esp + 0x18], eax
    mov eax, 0x8
    sub eax, ecx
    mov ecx, eax
    mov eax, 0x1
    shl eax, cl
    dec eax
    mov [esp + 0x28], eax
    mov eax, [esp + 0x8]
    shl eax, 0x4
    lea eax, [eax + eax*4]
    mov ebx, [esp + 0x20]
    sar ebx, 0x3
    add ebx, eax
    add ebx, FRAMEBUFFER

    ; Byte-aligned glyphs need only one framebuffer byte per row.
    test byte [esp + 0x20], 0x7
    jnz near .begin_unaligned
    xor ebp, ebp
    mov ecx, [esp]
.aligned_row:
    test cx, cx
    jl short .aligned_foreground
    mov edx, GRAPHICS_DATA
    mov eax, 0xff
    out dx, al
    cmp dword [esp + 0xc], 0x4
    jnz short .write_aligned_background
    mov edx, GRAPHICS_DATA
    mov eax, 0x7c
    out dx, al
.write_aligned_background:
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    movsx eax, word [esp]
    mov edi, ebx
    mov [edi], al
.aligned_foreground:
    xor eax, eax
    mov al, [esp + 0x2c]
    shl eax, 0x3
    add eax, ebp
    mov esi, [esp + 0x1c]
    add esi, eax
    mov al, [esi]
    mov edx, GRAPHICS_DATA
    and eax, 0xff
    out dx, al
    cmp dword [esp + 0xc], 0x4
    jnz short .write_aligned_foreground
    mov al, [esi]
    and al, 0x7c
    and eax, 0xff
    mov edx, GRAPHICS_DATA
    out dx, al
.write_aligned_foreground:
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    movsx eax, word [esp + 0x4]
    mov [edi], al
    add ebx, 0x50
    inc ebp
    cmp ebp, 0x8
    jl short .aligned_row
    jmp near .advance_x

    ; Split each unaligned glyph row across two framebuffer bytes.
.begin_unaligned:
    xor ebp, ebp
.unaligned_row:
    cmp word [esp], 0x0
    jl near .unaligned_foreground
    lea esi, [ebx + 0x1]
    cmp dword [esp + 0xc], 0x8
    jnz short .narrow_background
    mov edx, GRAPHICS_DATA
    movsx eax, word [esp + 0x28]
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    movsx eax, word [esp]
    mov [edi], al
    movsx eax, word [esp + 0x28]
    mov ecx, 0xff
    sub ecx, eax
    mov eax, ecx
    jmp short .write_second_background_byte
.narrow_background:
    mov eax, [esp + 0x20]
    and eax, 0x7
    mov [esp + 0x10], eax
    mov cl, [esp + 0x10]
    mov eax, 0x7c
    sar eax, cl
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    movsx eax, word [esp]
    mov [edi], al
    mov ecx, 0x8
    sub ecx, [esp + 0x10]
    mov eax, 0x7c
    shl eax, cl
.write_second_background_byte:
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edi, esi
    xor eax, eax
    mov al, [edi]
    mov edi, esi
    movsx eax, word [esp]
    mov [edi], al
.unaligned_foreground:
    xor eax, eax
    mov al, [esp + 0x2c]
    shl eax, 0x3
    add eax, ebp
    add eax, [esp + 0x1c]
    mov cl, [eax]
    lea esi, [ebx + 0x1]
    mov eax, [esp + 0x20]
    and eax, 0x7
    mov edx, 0x8
    sub edx, eax
    mov [esp + 0x24], edx
    cmp dword [esp + 0xc], 0x8
    jnz short .narrow_foreground
    xor edx, edx
    mov dl, cl
    mov [esp + 0x10], edx
    mov cl, al
    mov eax, edx
    sar eax, cl
    movsx edx, word [esp + 0x28]
    mov [esp + 0x14], edx
    and eax, edx
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    movsx eax, word [esp + 0x4]
    mov [edi], al
    mov cl, [esp + 0x24]
    mov eax, [esp + 0x10]
    shl eax, cl
    mov ecx, 0xff
    sub ecx, [esp + 0x14]
    and eax, ecx
    jmp short .write_second_foreground_byte
.narrow_foreground:
    mov ah, cl
    and ah, 0x7c
    xor edx, edx
    mov dl, ah
    mov [esp + 0x14], edx
    mov cl, al
    mov eax, edx
    sar eax, cl
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    movsx eax, word [esp + 0x4]
    mov [edi], al
    mov cl, [esp + 0x24]
    mov eax, [esp + 0x14]
    shl eax, cl
.write_second_foreground_byte:
    mov edx, GRAPHICS_DATA
    out dx, al
    mov edi, esi
    xor eax, eax
    mov al, [edi]
    mov edi, esi
    movsx eax, word [esp + 0x4]
    mov [edi], al
    add ebx, 0x50
    inc ebp
    cmp ebp, 0x8
    jl near .unaligned_row
.advance_x:
    mov eax, [esp + 0xc]
    add [esp + 0x20], eax
    jmp near .next_character

    ; Restore VGA write mode 0.
.restore_write_mode:
    mov edx, GRAPHICS_INDEX
    mov eax, 0x5
    out dx, al
    mov edx, GRAPHICS_DATA
    in al, dx
    and eax, 0xfc
    mov edx, GRAPHICS_DATA
    out dx, al
    add esp, 0x30
    jmp near RETURN_POP_8

; Draw a fixed-width message padded to 56 characters.
draw_status_message:
    push ebx
    push ecx
    push edx
    sub esp, 0x3c
    mov ebx, eax
    xor eax, eax
.copy_character:
    lea edx, [ebx + eax]
    mov cl, [edx]
    test cl, cl
    jz short .begin_padding
    cmp eax, 0x38
    jnl short .begin_padding
    mov [esp + eax], cl
    inc eax
    jmp short .copy_character
.begin_padding:
    mov ch, 0x20
.pad_character:
    cmp eax, 0x38
    jnl short .draw_message
    mov [esp + eax], ch
    inc eax
    jmp short .pad_character
.draw_message:
    xor al, al
    mov [esp + 0x38], al
    push dword 0x0
    lea eax, [esp + 0x4]
    push eax
    mov eax, 0xb8
    mov edx, 0x8
    xor ebx, ebx
    mov ecx, 0x6
    call draw_planar_text
    add esp, 0x3c
    pop edx
    pop ecx
    pop ebx
    ret
