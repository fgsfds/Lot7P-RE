bits 32

; Blit a tile within a supplied inclusive clip rectangle and screen bounds.
; Draw four columns per batch, then handle the remaining columns.
draw_clipped_tile:
    push esi
    push edi
    push ebp
    sub esp, 0x78
    mov esi, eax
    mov edi, ebx
    movsx eax, bx
    add eax, eax
    cmp word [eax + TILE_WIDTHS], 0
    jle near .done
    cmp word [eax + TILE_HEIGHTS], 0
    jle near .done
    test cl, cl
    jge short .clamp_shade
    xor cl, cl
.clamp_shade:
    movsx ax, cl
    cmp ax, word [SHADE_COUNT]
    jl short .select_palette
    mov cl, byte [SHADE_COUNT]
    dec cl
.select_palette:
    mov eax, dword [TILE_PALETTE]
    movsx ebx, cl
    shl ebx, 8
    mov eax, dword [eax*4 + PALETTE_TABLES]
    add eax, ebx
    mov dword [esp + 0x60], eax
    movsx eax, di
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .tile_ready
    call LOAD_TILE
.tile_ready:
    movsx ebx, di
    mov eax, dword [ebx*4 + TILE_CACHE]
    mov dword [esp + 0x4c], eax
    mov eax, ebx
    movsx ebx, word [nosplit ebx*2 + TILE_WIDTHS]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    mov dword [esp + 0x6c], eax
    mov dword [esp + 0x48], esi
    mov dword [esp + 0x50], edx
    lea eax, [esi + ebx]
    add edx, dword [esp + 0x6c]
    mov dword [esp + 0x54], esi
    test esi, esi
    jge short .screen_right
    xor ebp, ebp
    mov dword [esp + 0x54], ebp
.screen_right:
    mov dword [esp + 0x40], eax
    cmp eax, 0x140
    jle short .screen_top
    mov dword [esp + 0x40], 0x140
.screen_top:
    mov eax, dword [esp + 0x50]
    mov dword [esp + 0x68], eax
    test eax, eax
    jge short .screen_bottom
    xor ecx, ecx
    mov dword [esp + 0x68], ecx
.screen_bottom:
    mov dword [esp + 0x64], edx
    cmp edx, 0xc8
    jle short .clip_left
    mov dword [esp + 0x64], 0xc8
; Intersect screen-clipped bounds with the caller's inclusive rectangle.
.clip_left:
    mov eax, dword [esp + 0x54]
    mov edi, dword [esp + 0x88]
    cmp eax, edi
    jge short .clip_right
    mov dword [esp + 0x54], edi
.clip_right:
    mov eax, dword [esp + 0x90]
    inc eax
    cmp eax, dword [esp + 0x40]
    jge short .clip_top
    mov dword [esp + 0x40], eax
.clip_top:
    mov eax, dword [esp + 0x68]
    mov edx, dword [esp + 0x8c]
    cmp eax, edx
    jge short .clip_bottom
    mov dword [esp + 0x68], edx
.clip_bottom:
    mov eax, dword [esp + 0x94]
    inc eax
    cmp eax, dword [esp + 0x64]
    jge short .reject_empty
    mov dword [esp + 0x64], eax
.reject_empty:
    mov ecx, dword [esp + 0x40]
    test ecx, ecx
    jl near .done
    mov esi, dword [esp + 0x54]
    cmp esi, 0x140
    jge near .done
    cmp ecx, esi
    jle near .done
    mov ebp, dword [esp + 0x64]
    test ebp, ebp
    jl near .done
    mov eax, dword [esp + 0x68]
    cmp eax, 0xc8
    jge near .done
    cmp ebp, eax
    jle near .done
    xor edx, edx
; Prepare four source pointers, shade pointers, and unit texture steps.
.initialize_batch:
    mov ebx, dword [esp + 0x60]
    mov dword [esp + edx*4 + 0x30], ebx
    mov dword [esp + edx*4 + 0x20], 0x1000000
    inc edx
    cmp edx, 4
    jl short .initialize_batch
    mov dword [esp + 0x44], 4
    cmp byte [DRAW_MODE], 1
    jne short .initialize_pages
    mov dword [esp + 0x44], 1
.initialize_pages:
    xor edi, edi
    mov dword [esp + 0x58], edi
    jmp near .check_pages
.draw_page:
    mov bh, byte [DRAW_MODE]
    test bh, bh
    jne near .banked_page
    xor eax, eax
    mov dword [esp + 0x5c], eax
.select_plane:
    mov cl, byte [esp + 0x5c]
    mov eax, 0x100
    shl eax, cl
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    mov eax, dword [esp + 0x54]
    mov edi, dword [esp + 0x5c]
    add eax, edi
    mov dword [esp + 0x74], eax
    mov eax, dword [esp + 0x68]
    shl eax, 4
    lea eax, [eax + eax*4]
    mov edx, dword [esp + 0x74]
    sar edx, 2
    add eax, edx
    mov ebp, dword [esp + 0x58]
    shl ebp, 0xe
    add eax, 0xa0000
    add ebp, eax
    mov eax, dword [esp + 0x74]
    sub eax, dword [esp + 0x48]
    imul eax, dword [esp + 0x6c]
    mov edx, dword [esp + 0x4c]
    add edx, eax
    mov eax, dword [esp + 0x68]
    sub eax, dword [esp + 0x50]
    add edx, eax
    mov dword [esp + 0x70], edx
; Batch four columns separated by four screen pixels on the active VGA plane.
.planar_batch:
    mov eax, dword [esp + 0x40]
    sub eax, 0xc
    cmp eax, dword [esp + 0x74]
    jle short .planar_tail
    mov eax, dword [esp + 0x70]
    mov dword [esp], eax
    mov eax, dword [esp + 0x6c]
    shl eax, 2
    mov edx, dword [esp + 0x70]
    add edx, eax
    mov dword [esp + 4], edx
    add edx, eax
    mov dword [esp + 8], edx
    add edx, eax
    mov dword [esp + 0xc], edx
    add edx, eax
    mov dword [esp + 0x70], edx
    xor edi, edi
    mov dword [esp + 0x10], edi
    mov dword [esp + 0x14], edi
    mov dword [esp + 0x18], edi
    mov dword [esp + 0x1c], edi
    mov eax, dword [esp + 0x64]
    sub eax, dword [esp + 0x68]
    shl eax, 8
    lea ecx, [eax - 0xe8]
    lea eax, [esp + 0x10]
    lea ebx, [esp + 0x20]
    mov edx, esp
    lea esi, [esp + 0x30]
    mov edi, ebp
    call DRAW_FOUR_COLUMNS
    add ebp, 4
    add dword [esp + 0x74], 0x10
    jmp short .planar_batch
.planar_tail:
    mov eax, dword [esp + 0x74]
    cmp eax, dword [esp + 0x40]
    jge short .next_plane
    mov ecx, dword [esp + 0x64]
    sub ecx, dword [esp + 0x68]
    shl ecx, 8
    sub ecx, 0xe8
    mov eax, 0x1000000
    mov ebx, dword [esp + 0x60]
    xor edx, edx
    mov esi, dword [esp + 0x70]
    mov edi, ebp
    call DRAW_SPRITE_COLUMN
    mov eax, dword [esp + 0x6c]
    shl eax, 2
    add dword [esp + 0x70], eax
    inc ebp
    add dword [esp + 0x74], 4
    jmp short .planar_tail
.next_plane:
    mov ebp, dword [esp + 0x5c]
    inc ebp
    mov dword [esp + 0x5c], ebp
    cmp ebp, 4
    jl near .select_plane
.next_page:
    inc dword [esp + 0x58]
.check_pages:
    mov eax, dword [esp + 0x58]
    cmp eax, dword [esp + 0x44]
    jl near .draw_page
    cmp byte [DRAW_MODE], 2
    jne short .restore_mode_three
    mov eax, dword [DISPLAY_BANK]
    shl eax, 4
    add eax, dword [DISPLAY_BANK]
    mov edx, 0x3cd
    out dx, al
; Restore the display bank after all drawing pages are complete.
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
    add esp, 0x78
    jmp near RESTORE_REGISTERS
.banked_page:
    cmp bh, 2
    jne short .select_mode_three
    shl eax, 4
    add eax, dword [esp + 0x58]
    mov edx, 0x3cd
    out dx, al
.select_mode_three:
    cmp byte [DRAW_MODE], 3
    jne short .select_mode_four
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, dword [esp + 0x58]
    shl eax, 4
    mov edx, 0x3cf
    out dx, al
.select_mode_four:
    cmp byte [DRAW_MODE], 4
    jne short .linear_page
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov edx, 0x3d5
    mov eax, dword [esp + 0x58]
    out dx, al
.linear_page:
    mov eax, dword [esp + 0x54]
    mov dword [esp + 0x74], eax
    sub eax, dword [esp + 0x48]
    imul eax, dword [esp + 0x6c]
    mov edx, dword [esp + 0x4c]
    add edx, eax
    mov eax, dword [esp + 0x68]
    sub eax, dword [esp + 0x50]
    add edx, eax
    mov dword [esp + 0x70], edx
    mov eax, dword [esp + 0x68]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x54]
    mov ebp, dword [FRAMEBUFFER]
    add ebp, eax
; Batch four adjacent columns in a linear or banked destination.
.linear_batch:
    mov eax, dword [esp + 0x40]
    sub eax, 3
    cmp eax, dword [esp + 0x74]
    jle short .linear_tail
    mov eax, dword [esp + 0x70]
    mov dword [esp], eax
    mov ebx, dword [esp + 0x6c]
    add eax, ebx
    mov dword [esp + 4], eax
    add eax, ebx
    mov dword [esp + 8], eax
    add eax, ebx
    mov dword [esp + 0xc], eax
    add eax, ebx
    mov dword [esp + 0x70], eax
    xor eax, eax
    mov dword [esp + 0x10], eax
    mov dword [esp + 0x14], eax
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x64]
    sub eax, dword [esp + 0x68]
    shl eax, 8
    lea ecx, [eax - 0xe8]
    lea eax, [esp + 0x10]
    lea ebx, [esp + 0x20]
    mov edx, esp
    lea esi, [esp + 0x30]
    mov edi, ebp
    call DRAW_FOUR_COLUMNS
    add ebp, 4
    add dword [esp + 0x74], 4
    jmp short .linear_batch
.linear_tail:
    mov eax, dword [esp + 0x74]
    cmp eax, dword [esp + 0x40]
    jge near .next_page
    mov ecx, dword [esp + 0x64]
    sub ecx, dword [esp + 0x68]
    shl ecx, 8
    sub ecx, 0xe8
    mov eax, 0x1000000
    mov ebx, dword [esp + 0x60]
    xor edx, edx
    mov esi, dword [esp + 0x70]
    mov edi, ebp
    call DRAW_SPRITE_COLUMN
    mov eax, dword [esp + 0x6c]
    add dword [esp + 0x70], eax
    inc ebp
    inc dword [esp + 0x74]
    jmp short .linear_tail
