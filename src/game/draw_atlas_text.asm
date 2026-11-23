bits 32

; Draw zero-terminated text using an 8-by-8 glyph atlas in a cached tile.
; Planar mode selects VGA write planes; banked modes restore the display bank.
; Palette index 255 is transparent unless a background color is supplied.
draw_atlas_text:
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    push eax
    push edx
    push ebx
    movsx eax, cx
    cmp dword [eax*4 + TILE_CACHE_OFFSETS], -1
    jne short .tile_ready
    call LOAD_TILE
.tile_ready:
    movsx eax, cx
    mov eax, dword [eax*4 + TILE_CACHE_OFFSETS]
    mov dword [esp + 0x14], eax
    mov dword [esp + 0xc], 4
    cmp byte [DRAW_MODE], 1
    jne short .initialize_pages
    mov dword [esp + 0xc], 1
.initialize_pages:
    xor esi, esi
    mov dword [esp + 0x10], esi
    jmp near .check_pages
.draw_page:
    cmp byte [DRAW_MODE], 0
    jne short .linear_page
    mov eax, dword [esp + 4]
    shl eax, 4
    lea eax, [eax + eax*4]
    mov ebx, dword [esp + 8]
    sar ebx, 2
    add eax, ebx
    mov ebp, dword [esp + 0x10]
    shl ebp, 0xe
    add eax, 0xa0000
    add ebp, eax
    mov al, byte [esp + 8]
    and al, 3
    mov byte [esp + 0x24], al
    mov dword [esp + 0x18], 0x50
    jmp near .begin_text
.linear_page:
    mov eax, dword [esp + 4]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 8]
    mov ebp, dword [FRAMEBUFFER]
    add ebp, eax
    mov dword [esp + 0x18], 0x140
    cmp byte [DRAW_MODE], 2
    jne short .select_mode_three
    mov eax, dword [esp + 0x10]
    shl eax, 4
    add eax, dword [esp + 0x10]
    mov edx, 0x3cd
    out dx, al
.select_mode_three:
    cmp byte [DRAW_MODE], 3
    jne short .select_mode_four
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, dword [esp + 0x10]
    shl eax, 4
    mov edx, 0x3cf
    out dx, al
.select_mode_four:
    cmp byte [DRAW_MODE], 4
    jne short .begin_text
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov edx, 0x3d5
    mov eax, dword [esp + 0x10]
    out dx, al
.begin_text:
    xor ecx, ecx
    mov dword [esp + 0x20], ecx
.next_character:
    movsx eax, word [esp + 0x20]
    add eax, dword [esp]
    mov dl, byte [eax]
    test dl, dl
    je near .next_page
    mov al, dl
    and eax, 0xff
    mov ebx, eax
    and ebx, 0xf
    shl ebx, 9
    add ebx, dword [esp + 0x14]
    sar eax, 4
    shl eax, 3
    add ebx, eax
    xor esi, esi
    mov dword [esp + 0x1c], esi
.glyph_column:
    mov esi, ebp
    cmp byte [DRAW_MODE], 0
    jne short .choose_background
    mov cl, byte [esp + 0x24]
    and cl, 3
    mov eax, 0x100
    shl eax, cl
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
.choose_background:
    cmp byte [esp + 0x38], 0xff
    jne short .opaque_column
    xor edx, edx
.transparent_pixel:
    mov al, byte [ebx]
    cmp al, 0xff
    je short .advance_transparent_row
    and eax, 0xff
    mov edi, esi
    mov byte [edi], al
.advance_transparent_row:
    movsx eax, word [esp + 0x18]
    add esi, eax
    inc ebx
    inc edx
    cmp dx, 8
    jl short .transparent_pixel
    jmp short .advance_column
.opaque_column:
    xor edx, edx
.opaque_pixel:
    mov al, byte [ebx]
    cmp al, 0xff
    jne short .store_opaque_pixel
    mov al, byte [esp + 0x38]
.store_opaque_pixel:
    mov edi, esi
    and eax, 0xff
    mov byte [edi], al
    movsx eax, word [esp + 0x18]
    add esi, eax
    inc ebx
    inc edx
    cmp dx, 8
    jl short .opaque_pixel
.advance_column:
    lea eax, [ebp + 1]
    cmp byte [DRAW_MODE], 0
    jne short .advance_framebuffer
    mov dl, byte [esp + 0x24]
    inc dl
    mov byte [esp + 0x24], dl
    test dl, 3
    jne short .check_glyph_columns
.advance_framebuffer:
    mov ebp, eax
.check_glyph_columns:
    add ebx, 0x38
    mov edi, dword [esp + 0x1c]
    inc edi
    mov dword [esp + 0x1c], edi
    cmp di, 8
    jl near .glyph_column
    inc dword [esp + 0x20]
    jmp near .next_character
.next_page:
    inc dword [esp + 0x10]
.check_pages:
    mov eax, dword [esp + 0x10]
    cmp eax, dword [esp + 0xc]
    jl near .draw_page
    cmp byte [DRAW_MODE], 2
    jne short .restore_mode_three
    mov eax, dword [DISPLAY_BANK]
    shl eax, 4
    add eax, dword [DISPLAY_BANK]
    mov edx, 0x3cd
    out dx, al
.restore_mode_three:
    cmp byte [DRAW_MODE], 3
    jne short .restore_mode_four
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 4
    mov edx, 0x3cf
    out dx, al
.restore_mode_four:
    cmp byte [DRAW_MODE], 4
    jne short .done
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    mov edx, 0x3d5
    out dx, al
.done:
    add esp, 0x28
    jmp near RESTORE_REGISTERS
