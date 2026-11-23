bits 32

; Draw a tile on screen with palette shading, optional centering and view scaling.
; Clip to the viewport and dispatch opaque or translucent texture columns.
draw_screen_tile:
    push esi
    push edi
    push ebp
    sub esp, 0x2c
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
    mov dword [esp + 0x18], eax
    movsx eax, di
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .tile_ready
    call LOAD_TILE
.tile_ready:
    movsx ebx, di
    mov eax, ebx
    shl eax, 2
    mov ecx, dword [eax + TILE_CACHE]
    mov dword [esp + 8], ecx
    movsx ecx, word [nosplit ebx*2 + TILE_WIDTHS]
    mov dword [esp + 0xc], ecx
    movsx ebx, word [nosplit ebx*2 + TILE_HEIGHTS]
    mov dword [esp + 0x24], ebx
    mov dword [esp + 0x14], esi
    mov dword [esp + 0x28], edx
    mov bl, byte [esp + 0x3c]
    and bl, 1
    test bl, bl
    jbe short .check_view_scaling
    mov ebx, dword [eax + TILE_ANIMATION]
    sar ebx, 8
    and ebx, 0xff
    movsx ebx, bl
    sar ecx, 1
    add ebx, ecx
    sub esi, ebx
    mov dword [esp + 0x14], esi
    mov eax, dword [eax + TILE_ANIMATION]
    sar eax, 0x10
    and eax, 0xff
    movsx ebx, al
    mov eax, dword [esp + 0x24]
    sar eax, 1
    add eax, ebx
    sub edx, eax
    mov dword [esp + 0x28], edx
; Convert coordinates around the viewport center when view scaling is requested.
.check_view_scaling:
    mov al, byte [esp + 0x3c]
    and al, 2
    test al, al
    jbe near .scale_dimensions
    cmp dword [VIEW_WIDTH], 0x140
    je short .full_width_center
    mov esi, dword [VIEW_LEFT]
    add esi, dword [VIEW_RIGHT]
    inc esi
    sar esi, 1
    mov ebx, dword [VIEW_SCALE]
    mov eax, dword [esp + 0x14]
    sub eax, 0xa0
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov dword [esp + 0x14], esi
    mov esi, dword [VIEW_TOP]
    add esi, dword [VIEW_BOTTOM]
    inc esi
    sar esi, 1
    mov ebx, dword [VIEW_SCALE]
    mov eax, dword [esp + 0x28]
    sub eax, 0x64
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov dword [esp + 0x28], esi
    jmp short .scale_dimensions
.full_width_center:
    mov eax, dword [VIEW_TOP]
    add eax, dword [VIEW_BOTTOM]
    inc eax
    sar eax, 1
    sub eax, 0x64
    add dword [esp + 0x28], eax
.scale_dimensions:
    mov al, byte [esp + 0x3c]
    and al, 2
    test al, al
    jbe short .unscaled_bounds
    cmp dword [VIEW_WIDTH], 0x140
    je short .unscaled_bounds
    mov ebx, dword [VIEW_SCALE]
    mov eax, dword [esp + 0xc]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, dword [esp + 0x14]
    add esi, eax
    mov ebx, dword [VIEW_SCALE]
    mov eax, dword [esp + 0x24]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov edx, dword [esp + 0x28]
    add edx, eax
    mov dword [esp], edx
    jmp short .horizontal_bounds
.unscaled_bounds:
    mov esi, dword [esp + 0x14]
    add esi, dword [esp + 0xc]
    mov eax, dword [esp + 0x28]
    mov ebp, dword [esp + 0x24]
    add eax, ebp
    mov dword [esp], eax
; Clip screen X to the viewport, then to the physical screen.
.horizontal_bounds:
    mov ebp, dword [esp + 0x14]
    mov dword [esp + 0x10], esi
    mov al, byte [esp + 0x3c]
    and al, 2
    test al, al
    jbe short .clip_screen_left
    mov ecx, dword [VIEW_LEFT]
    cmp ebp, ecx
    jge short .clip_right
    mov ebp, ecx
.clip_right:
    mov eax, dword [esp + 0x10]
    mov esi, dword [VIEW_RIGHT]
    cmp eax, esi
    jle short .check_horizontal_span
    mov dword [esp + 0x10], esi
    jmp short .check_horizontal_span
.clip_screen_left:
    test ebp, ebp
    jge short .clip_screen_right
    xor ebp, ebp
.clip_screen_right:
    cmp dword [esp + 0x10], 0x140
    jle short .check_horizontal_span
    mov dword [esp + 0x10], 0x140
.check_horizontal_span:
    mov edi, dword [esp + 0x10]
    cmp ebp, edi
    jge near .done
    test edi, edi
    jl near .done
    cmp ebp, 0x140
    jg near .done
    mov eax, dword [VIEW_TOP]
    add eax, dword [VIEW_BOTTOM]
    inc eax
    sar eax, 1
    mov edx, 0x64
    sub edx, eax
    mov dword [esp + 0x1c], edx
    mov al, byte [esp + 0x3c]
    and al, 2
    test al, al
    jbe short .unscaled_step
    mov eax, dword [VIEW_HEIGHT]
    shl eax, 8
    mov dword [esp + 0x20], eax
    jmp near .check_columns
.unscaled_step:
    mov dword [esp + 0x20], 0x1000000
    jmp near .check_columns
; Select per-column view clipping or full-screen bounds.
.draw_column:
    mov bl, byte [esp + 0x3c]
    and bl, 2
    mov esi, ebp
    sub esi, dword [esp + 0x14]
    mov eax, dword [esp + 0x24]
    imul eax, esi
    add eax, dword [esp + 8]
    test bl, bl
    jbe near .source_column
    cmp dword [VIEW_WIDTH], 0x140
    jne short .scaled_view_bottom
    mov edi, eax
    jmp short .vertical_bounds
.scaled_view_bottom:
    mov ebx, dword [VIEW_HEIGHT]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    cmp eax, dword [esp + 0xc]
    jge near .done
    imul eax, dword [esp + 0x24]
    mov edi, dword [esp + 8]
    add edi, eax
.vertical_bounds:
    mov ebx, dword [esp + 0x28]
    mov esi, dword [esp]
    mov eax, ebp
    sub eax, dword [VIEW_LEFT]
    mov eax, dword [eax*4 + VIEW_UPPER_CLIP]
    sub eax, dword [esp + 0x1c]
    cmp eax, ebx
    jle short .copy_lower_clip
    mov ebx, eax
.copy_lower_clip:
    mov eax, ebp
    sub eax, dword [VIEW_LEFT]
    mov eax, dword [eax*4 + VIEW_LOWER_CLIP]
    sub eax, dword [esp + 0x1c]
    cmp esi, eax
    jle short .select_framebuffer
    mov esi, eax
    jmp short .select_framebuffer
.source_column:
    mov edi, eax
    mov ebx, dword [esp + 0x28]
    mov esi, dword [esp]
    test ebx, ebx
    jge short .clip_screen_bottom
    xor ebx, ebx
.clip_screen_bottom:
    cmp esi, 0xc8
    jle short .select_framebuffer
    mov esi, 0xc8
; Use a planar VGA write mask or the linear framebuffer address.
.select_framebuffer:
    cmp byte [DRAW_MODE], 0
    jne short .linear_framebuffer
    mov eax, ebx
    shl eax, 4
    lea eax, [eax + eax*4]
    mov ecx, ebp
    sar ecx, 2
    add eax, ecx
    mov ecx, dword [DISPLAY_BANK]
    shl ecx, 0xe
    add eax, 0xa0000
    add eax, ecx
    mov dword [esp + 4], eax
    mov ecx, ebp
    and ecx, 3
    mov eax, 0x100
    shl eax, cl
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    jmp short .draw_visible_column
.linear_framebuffer:
    mov eax, ebx
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, ebp
    mov edx, dword [FRAMEBUFFER]
    add edx, eax
    mov dword [esp + 4], edx
.draw_visible_column:
    cmp esi, ebx
    jle short .next_column
    mov al, byte [esp + 0x3c]
    and al, 4
    mov ecx, esi
    sub ecx, ebx
    shl ecx, 8
    sub ecx, 0xe8
    test al, al
    jbe short .opaque_column
    mov eax, dword [esp + 0x20]
    mov ebx, dword [esp + 0x18]
    xor edx, edx
    mov esi, edi
    mov edi, dword [esp + 4]
    call DRAW_TRANSLUCENT_SPRITE_COLUMN
    jmp short .next_column
.opaque_column:
    mov eax, dword [esp + 0x20]
    mov ebx, dword [esp + 0x18]
    xor edx, edx
    mov esi, edi
    mov edi, dword [esp + 4]
    call DRAW_SPRITE_COLUMN
.next_column:
    inc ebp
.check_columns:
    cmp ebp, dword [esp + 0x10]
    jl near .draw_column
.done:
    add esp, 0x2c
    jmp near RESTORE_REGISTERS
