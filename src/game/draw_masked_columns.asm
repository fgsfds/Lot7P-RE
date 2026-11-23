bits 32

; Draw masked wall columns while preserving pixels with palette index 255.
; Intersect clip bounds and batch compatible columns using the shared drawers.
draw_masked_columns:
    push esi
    push edi
    push ebp
    sub esp, 0xa0
    push eax
    push edx
    push ebx
    push ecx
    movsx eax, word [TEXTURE_TILE]
    add eax, eax
    cmp word [eax + TILE_WIDTHS], 0
    jle short SHARED_RETURN
    cmp word [eax + TILE_HEIGHTS], 0
    jle short SHARED_RETURN
    mov eax, dword [esp + 0xc]
    shl eax, 2
    mov edx, dword [esp + 4]
    add eax, edx
    cmp dword [eax], 0xc8
    jle short .branch_50
    mov eax, dword [esp + 8]
    shl eax, 2
    add eax, edx
    cmp dword [eax], 0xc8
    jg short SHARED_RETURN
.branch_50:
    mov eax, dword [esp + 0xc]
    shl eax, 2
    mov edi, dword [esp]
    add eax, edi
    cmp dword [eax], 0
    jge short .load_tile
    mov eax, dword [esp + 8]
    shl eax, 2
    add eax, edi
    cmp dword [eax], 0
    jl short SHARED_RETURN
.load_tile:
    movsx eax, word [TEXTURE_TILE]
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .clip_left
    call LOAD_TILE
.clip_left:
    cmp dword [esp + 0xc], 0
    jge short .clip_right
    xor edi, edi
    mov dword [esp + 0xc], edi
.clip_right:
    mov eax, dword [esp + 8]
    mov ebp, dword [VIEW_WIDTH]
    cmp eax, ebp
    jl short .select_mode
    lea eax, [ebp - 1]
    mov dword [esp + 8], eax
.select_mode:
    cmp byte [DRAW_MODE], 0
    jne short .linear_mode
    mov ebx, 4
    mov dword [esp + 0x8c], ebx
    mov dword [esp + 0x78], 0xc
    mov cl, byte [esp + 0xc]
    mov dl, byte [VIEW_LEFT]
    add cl, dl
    and cl, 3
    mov al, 1
    shl al, cl
    mov byte [esp + 0xac], al
    mov byte [esp + 0xa8], al
    mov eax, dword [esp + 8]
    sub eax, dword [esp + 0xc]
    cmp eax, ebx
    jge short .branch_107
    mov cl, byte [esp + 8]
    inc cl
    add cl, dl
    and cl, 3
    mov al, 1
    shl al, cl
    mov byte [esp + 0xa8], al
.branch_107:
    xor eax, eax
    mov al, byte [esp + 0xac]
    cwde 
    shl eax, 8
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    jmp short .prepare_columns
.linear_mode:
    mov dword [esp + 0x8c], 1
    mov dword [esp + 0x78], 3
; Resolve texture dimensions and intersect the wall opening with per-column clips.
.prepare_columns:
    mov eax, dword [esp + 0xc]
    mov dword [esp + 0x74], eax
    movsx eax, word [TEXTURE_TILE]
    mov cl, byte [eax + TILE_SIZE_BITS]
    and cl, 0xf
    mov edx, 1
    shl edx, cl
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    cmp edx, eax
    sete al
    and eax, 0xff
    mov dword [esp + 0x88], eax
    movsx eax, word [TEXTURE_TILE]
    xor ecx, ecx
    mov cl, byte [eax + TILE_SIZE_BITS]
    sar ecx, 4
    mov edx, 1
    shl edx, cl
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    cmp edx, eax
    sete al
    and eax, 0xff
    mov dword [esp + 0x84], eax
.branch_19d:
    mov eax, dword [esp + 0x74]
    mov dword [esp + 0x9c], eax
    mov ebp, dword [esp + 8]
.read_clip_bounds:
    mov eax, dword [esp + 0x9c]
    mov edx, dword [eax*4 + CLIP_UPPER_Y]
    cmp edx, dword [eax*4 + CLIP_LOWER_Y]
    jle short .check_batch
    cmp eax, ebp
    jg short .check_batch
    mov eax, dword [esp + 0x8c]
    add dword [esp + 0x9c], eax
    jmp short .read_clip_bounds
.check_batch:
    mov eax, dword [esp + 8]
    sub eax, dword [esp + 0x78]
    mov ecx, dword [esp + 0x9c]
    cmp eax, ecx
    jl near .check_columns
    xor esi, esi
    mov dword [esp + 0x90], esi
    mov esi, ecx
    xor edi, edi
    mov dword [esp + 0xa4], edi
.branch_202:
    mov eax, esi
    shl eax, 2
    mov ebx, dword [esp + 4]
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov ebx, dword [ebx + eax]
    mov dword [esp + edx + 0x10], ebx
    mov edi, dword [eax + CLIP_UPPER_Y]
    cmp ebx, edi
    jge short .branch_22a
    mov dword [esp + edx + 0x10], edi
.branch_22a:
    mov eax, esi
    shl eax, 2
    mov edx, dword [esp]
    mov ebx, dword [edx + eax]
    dec ebx
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov dword [esp + edx + 0x50], ebx
    mov ebp, dword [eax + CLIP_LOWER_Y]
    cmp ebx, ebp
    jl short .branch_255
    lea eax, [ebp - 1]
    mov dword [esp + edx + 0x50], eax
.branch_255:
    mov ebp, dword [esp + 0xa4]
    shl ebp, 2
    mov eax, dword [esp + ebp + 0x50]
    cmp eax, dword [esp + ebp + 0x10]
    jl short .branch_27c
    mov eax, esi
    shl eax, 2
    add eax, dword [esp + 0xc0]
    mov ecx, dword [eax]
    cmp ecx, 4
    jg short .prepare_shade
.branch_27c:
    mov cl, byte [esp + 0xa4]
    mov eax, 1
    shl eax, cl
    add dword [esp + 0x90], eax
    jmp near .branch_3c9
; Compute and clamp distance-based shade for the texture palette.
.prepare_shade:
    mov ebx, ecx
    mov eax, 0x10000
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov dword [esp + ebp + 0x20], eax
    xor ecx, ecx
    mov cl, byte [SHADE_SHIFT]
    add ecx, 2
    mov edx, eax
    sar edx, cl
    movsx eax, byte [TEXTURE_PALETTE]
    add eax, edx
    test eax, eax
    jge short .clamp_shade
    xor eax, eax
.clamp_shade:
    movsx edx, word [SHADE_COUNT]
    cmp eax, edx
    jl short .palette_ready
    lea eax, [edx - 1]
.palette_ready:
    mov edx, dword [TEXTURE_Y_PAN]
    shl eax, 8
    add eax, dword [edx*4 + PALETTE_TABLES]
    mov edx, dword [esp + 0xa4]
    mov dword [esp + edx*4 + 0x40], eax
    xor eax, eax
    mov al, byte [TEXTURE_V_STEP]
    imul eax, dword [esp + edx*4 + 0x20]
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0x13
    shl eax, cl
    mov dword [esp + edx*4 + 0x20], eax
    mov eax, esi
    shl eax, 2
    add eax, dword [esp + 0xc4]
    mov edx, dword [eax]
    sar edx, 6
    add edx, dword [TEXTURE_X_PAN]
    cmp dword [esp + 0x88], 0
    jne short .branch_34e
    movsx eax, word [TEXTURE_TILE]
    movsx ebx, word [nosplit eax*2 + TILE_WIDTHS]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    jmp short .branch_360
.branch_34e:
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    dec eax
    and edx, eax
.branch_360:
    cmp dword [esp + 0x84], 0
    jne short .branch_37e
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    imul edx, eax
    jmp short .source_ready
.branch_37e:
    movsx eax, word [TEXTURE_TILE]
    xor ecx, ecx
    mov cl, byte [eax + TILE_SIZE_BITS]
    sar ecx, 4
    shl edx, cl
.source_ready:
    movsx eax, word [TEXTURE_TILE]
    mov eax, dword [eax*4 + TILE_CACHE]
    add eax, edx
    mov edx, dword [esp + 0xa4]
    mov dword [esp + edx*4 + 0x30], eax
    mov eax, dword [esp + edx*4 + 0x10]
    sub eax, dword [VIEW_PITCH]
    inc eax
    imul eax, dword [esp + edx*4 + 0x20]
    mov ecx, dword [TEXTURE_Z_OFFSET]
    add eax, ecx
    mov dword [esp + edx*4 + 0x60], eax
.branch_3c9:
    add esi, dword [esp + 0x8c]
    mov edx, dword [esp + 0xa4]
    inc edx
    mov dword [esp + 0xa4], edx
    cmp edx, 4
    jl near .branch_202
    cmp dword [esp + 0x90], 0xf
    je near .prepare_single_column
    mov edx, 0xc8
    xor esi, esi
    mov dword [esp + 0x94], esi
    mov dword [esp + 0x98], edx
    xor ebx, ebx
    mov dword [esp + 0xa4], esi
.branch_414:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ecx, dword [esp + eax + 0x10]
    cmp edx, ecx
    jle short .branch_428
    mov edx, ecx
.branch_428:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ecx, dword [esp + eax + 0x10]
    cmp ecx, dword [esp + 0x94]
    jle short .branch_446
    mov dword [esp + 0x94], ecx
.branch_446:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ecx, dword [esp + eax + 0x50]
    cmp ecx, dword [esp + 0x98]
    jge short .branch_464
    mov dword [esp + 0x98], ecx
.branch_464:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ebp, dword [esp + eax + 0x50]
    cmp ebx, ebp
    jge short .branch_478
    mov ebx, ebp
.branch_478:
    mov eax, dword [esp + 0xa4]
    inc eax
    mov dword [esp + 0xa4], eax
    cmp eax, 4
    jl short .branch_414
    cmp dword [esp + 0x90], 0
    jg short .draw_batch
    mov eax, dword [esp + 0x94]
    cmp eax, dword [esp + 0x98]
    jl near .branch_599
; Draw compatible columns in groups of four, preserving transparent texels.
.draw_batch:
    xor eax, eax
    mov dword [esp + 0xa4], eax
.branch_4b3:
    mov cl, byte [esp + 0xa4]
    mov eax, 1
    shl eax, cl
    test dword [esp + 0x90], eax
    jne near .branch_57c
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    cmp byte [DRAW_MODE], 0
    jne short .branch_514
    mov edx, dword [esp + 0x9c]
    add edx, dword [VIEW_LEFT]
    sar edx, 2
    mov eax, dword [esp + eax + 0x10]
    shl eax, 4
    lea eax, [eax + eax*4]
    add edx, eax
    add edx, dword [esp + 0xa4]
    mov eax, dword [DISPLAY_BANK]
    shl eax, 0xe
    add edx, 0xa0000
    jmp short .branch_538
.branch_514:
    mov eax, dword [esp + eax + 0x10]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [esp + 0xa4]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
.branch_538:
    add edx, eax
    mov dword [esp + 0xa0], edx
    mov edx, dword [esp + 0xa4]
    mov edi, dword [esp + edx*4 + 0x30]
    mov esi, dword [esp + edx*4 + 0x60]
    mov ecx, dword [esp + edx*4 + 0x50]
    sub ecx, dword [esp + edx*4 + 0x10]
    shl ecx, 8
    movsx eax, word [TEXTURE_V_SHIFT]
    add ecx, eax
    mov ebx, dword [esp + edx*4 + 0x40]
    mov eax, dword [esp + edx*4 + 0x20]
    mov edx, esi
    mov esi, edi
    mov edi, dword [esp + 0xa0]
    call DRAW_SPRITE_COLUMN
.branch_57c:
    mov eax, dword [esp + 0xa4]
    inc eax
    mov dword [esp + 0xa4], eax
    cmp eax, 4
    jl near .branch_4b3
    jmp near .prepare_single_column
.branch_599:
    xor ebp, ebp
    mov dword [esp + 0xa4], ebp
.branch_5a2:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    cmp byte [DRAW_MODE], 0
    jne short .branch_5f1
    mov edx, dword [esp + 0x9c]
    add edx, dword [VIEW_LEFT]
    sar edx, 2
    mov eax, dword [esp + eax + 0x10]
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, edx
    add eax, dword [esp + 0xa4]
    mov edx, dword [DISPLAY_BANK]
    shl edx, 0xe
    add eax, 0xa0000
    add eax, edx
    mov dword [esp + 0xa0], eax
    jmp short .branch_61e
.branch_5f1:
    mov eax, dword [esp + eax + 0x10]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [esp + 0xa4]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0xa0], edx
.branch_61e:
    mov ebp, dword [esp + 0xa4]
    mov esi, dword [esp + ebp*4 + 0x30]
    mov edx, dword [esp + ebp*4 + 0x60]
    mov ecx, dword [esp + 0x94]
    sub ecx, dword [esp + ebp*4 + 0x10]
    shl ecx, 8
    movsx eax, word [TEXTURE_V_SHIFT]
    add ecx, eax
    mov ebx, dword [esp + ebp*4 + 0x40]
    mov eax, dword [esp + ebp*4 + 0x20]
    mov edi, dword [esp + 0xa0]
    call DRAW_SPRITE_COLUMN
    mov dword [esp + ebp*4 + 0x60], eax
    lea edx, [ebp + 1]
    mov dword [esp + 0xa4], edx
    cmp edx, 4
    jl near .branch_5a2
    mov eax, dword [esp + 0x98]
    mov ecx, dword [esp + 0x94]
    cmp eax, ecx
    jle near .branch_726
    lea eax, [ecx + 1]
    cmp byte [DRAW_MODE], 0
    jne short .branch_6c2
    mov edx, dword [esp + 0x9c]
    add edx, dword [VIEW_LEFT]
    sar edx, 2
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, edx
    mov edx, dword [DISPLAY_BANK]
    shl edx, 0xe
    add eax, 0xa0000
    add eax, edx
    mov dword [esp + 0xa0], eax
    jmp short .draw_four_columns
.branch_6c2:
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0xa0], edx
.draw_four_columns:
    mov eax, dword [esp + 0x98]
    sub eax, dword [esp + 0x94]
    shl eax, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub eax, 0x100
    add ecx, eax
    lea eax, [esp + 0x60]
    lea ebx, [esp + 0x20]
    lea edx, [esp + 0x30]
    lea esi, [esp + 0x40]
    mov edi, dword [esp + 0xa0]
    call DRAW_FOUR_COLUMNS
    mov dword [esp + 0xa0], eax
.branch_726:
    mov eax, dword [esp + 0xa0]
    mov dword [esp + 0x80], eax
    xor ebx, ebx
    mov dword [esp + 0xa4], ebx
.branch_73d:
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov eax, dword [esp + edx + 0x50]
    cmp eax, dword [esp + 0x98]
    jle short .branch_794
    mov edi, dword [esp + 0x80]
    add edi, dword [esp + 0xa4]
    mov esi, dword [esp + edx + 0x30]
    mov ebp, dword [esp + edx + 0x60]
    mov ecx, eax
    sub ecx, dword [esp + 0x98]
    shl ecx, 8
    movsx eax, word [TEXTURE_V_SHIFT]
    sub ecx, 0x100
    add ecx, eax
    mov ebx, dword [esp + edx + 0x40]
    mov eax, dword [esp + edx + 0x20]
    mov edx, ebp
    call DRAW_SPRITE_COLUMN
.branch_794:
    mov ecx, dword [esp + 0xa4]
    inc ecx
    mov dword [esp + 0xa4], ecx
    cmp ecx, 4
    jl short .branch_73d
; Finish remaining columns and handle non-power-of-two texture wrapping.
.prepare_single_column:
    mov eax, dword [esp + 0x8c]
    shl eax, 2
    add dword [esp + 0x9c], eax
    jmp near .check_batch
.branch_7be:
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    dec eax
    and edx, eax
.branch_7d0:
    cmp dword [esp + 0x84], 0
    jne short .branch_7ee
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    imul edx, eax
    jmp short .branch_802
.branch_7ee:
    movsx eax, word [TEXTURE_TILE]
    xor ecx, ecx
    mov cl, byte [eax + TILE_SIZE_BITS]
    sar ecx, 4
    shl edx, cl
.branch_802:
    movsx eax, word [TEXTURE_TILE]
    mov ebp, dword [eax*4 + TILE_CACHE]
    add ebp, edx
    mov eax, esi
    sub eax, dword [VIEW_PITCH]
    inc eax
    mov edx, ebx
    imul edx, eax
    add edx, dword [TEXTURE_Z_OFFSET]
    cmp byte [DRAW_MODE], 0
    jne short .branch_85f
    mov eax, dword [esp + 0x9c]
    add eax, dword [VIEW_LEFT]
    sar eax, 2
    mov dword [esp + 0x70], eax
    mov eax, esi
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x70]
    mov ecx, dword [DISPLAY_BANK]
    shl ecx, 0xe
    add eax, 0xa0000
    jmp short .draw_single_column
.branch_85f:
    mov eax, esi
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [FRAMEBUFFER]
    mov ecx, dword [VIEW_LEFT]
.draw_single_column:
    add ecx, eax
    mov dword [esp + 0xa0], ecx
    sub edi, esi
    shl edi, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    add ecx, edi
    mov eax, ebx
    mov ebx, dword [esp + 0x7c]
    mov esi, ebp
    mov edi, dword [esp + 0xa0]
    call DRAW_SPRITE_COLUMN
.next_column:
    mov eax, dword [esp + 0x8c]
    add dword [esp + 0x9c], eax
.check_columns:
    mov eax, dword [esp + 0x9c]
    cmp eax, dword [esp + 8]
    jg near .branch_9cf
    shl eax, 2
    mov edx, dword [esp + 0xc0]
    cmp dword [edx + eax], 4
    jle short .next_column
    mov esi, dword [esp + 4]
    mov esi, dword [esi + eax]
    mov edi, dword [esp]
    mov edi, dword [edi + eax]
    dec edi
    mov ecx, dword [eax + CLIP_UPPER_Y]
    cmp esi, ecx
    jge short .branch_8ee
    mov esi, ecx
.branch_8ee:
    mov eax, dword [esp + 0x9c]
    shl eax, 2
    mov ebp, dword [eax + CLIP_LOWER_Y]
    cmp edi, ebp
    jl short .branch_905
    lea edi, [ebp - 1]
.branch_905:
    cmp edi, esi
    jl short .next_column
    mov eax, dword [esp + 0x9c]
    shl eax, 2
    add eax, dword [esp + 0xc0]
    mov ebx, dword [eax]
    mov eax, 0x10000
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov ebx, eax
    xor ecx, ecx
    mov cl, byte [SHADE_SHIFT]
    add ecx, 2
    sar eax, cl
    movsx edx, byte [TEXTURE_PALETTE]
    add eax, edx
    test eax, eax
    jge short .clamp_tail_shade
    xor eax, eax
.clamp_tail_shade:
    movsx edx, word [SHADE_COUNT]
    cmp eax, edx
    jl short .tail_palette_ready
    lea eax, [edx - 1]
.tail_palette_ready:
    mov edx, dword [TEXTURE_Y_PAN]
    shl eax, 8
    mov edx, dword [edx*4 + PALETTE_TABLES]
    add edx, eax
    mov dword [esp + 0x7c], edx
    xor eax, eax
    mov al, byte [TEXTURE_V_STEP]
    imul ebx, eax
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0x13
    shl ebx, cl
    mov eax, dword [esp + 0x9c]
    shl eax, 2
    add eax, dword [esp + 0xc4]
    mov edx, dword [eax]
    sar edx, 6
    add edx, dword [TEXTURE_X_PAN]
    cmp dword [esp + 0x88], 0
    jne near .branch_7be
    movsx eax, word [TEXTURE_TILE]
    movsx ecx, word [nosplit eax*2 + TILE_WIDTHS]
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    jmp near .branch_7d0
.branch_9cf:
    cmp byte [DRAW_MODE], 0
    jne short .finish_plane
    mov bh, byte [esp + 0xac]
    add bh, bh
    mov byte [esp + 0xac], bh
    cmp bh, 0x10
    jne short .branch_9f5
    mov byte [esp + 0xac], 1
.branch_9f5:
    xor eax, eax
    mov al, byte [esp + 0xac]
    cwde 
    shl eax, 8
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    inc dword [esp + 0x74]
; Planar mode advances to the next plane; all paths share the solid-wall epilogue.
.finish_plane:
    cmp dword [esp + 0x8c], 4
    jne near SHARED_RETURN
    mov al, byte [esp + 0xac]
    cmp al, byte [esp + 0xa8]
    jne near .branch_19d
    jmp near SHARED_RETURN
