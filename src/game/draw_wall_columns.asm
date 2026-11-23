bits 32

; Draw solid textured wall columns, clipped against the current opening.
; Resolve texture wrapping and shade, then batch compatible columns where possible.
draw_wall_columns:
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
    jle near .done
    cmp word [eax + TILE_HEIGHTS], 0
    jle near .done
    mov eax, dword [esp + 0xc]
    shl eax, 2
    mov edx, dword [esp + 4]
    add eax, edx
    cmp dword [eax], 0xc8
    jle short .branch_5c
    mov eax, dword [esp + 8]
    shl eax, 2
    add eax, edx
    cmp dword [eax], 0xc8
    jg near .done
.branch_5c:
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
    jl near .done
.load_tile:
    movsx eax, word [TEXTURE_TILE]
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .tile_ready
    call LOAD_TILE
.tile_ready:
    mov dword [PROFILE_INDEX], 4
    cmp byte [DEBUG_DRAW_MODE], 2
    jne short .clip_left
.debug_wait:
    cmp byte [DEBUG_STEP_KEY], 0
    je short .debug_wait
    xor dh, dh
    mov byte [DEBUG_STEP_KEY], dh
.clip_left:
    cmp dword [esp + 0xc], 0
    jge short .clip_right
    xor ebp, ebp
    mov dword [esp + 0xc], ebp
.clip_right:
    mov eax, dword [esp + 8]
    mov edx, dword [VIEW_WIDTH]
    cmp eax, edx
    jl short .select_mode
    lea eax, [edx - 1]
    mov dword [esp + 8], eax
.select_mode:
    cmp byte [DRAW_MODE], 0
    jne short .linear_mode
    mov esi, 4
    mov dword [esp + 0x8c], esi
    mov dword [esp + 0x74], 0xc
    mov cl, byte [esp + 0xc]
    mov bh, byte [VIEW_LEFT]
    add cl, bh
    and cl, 3
    mov al, 1
    shl al, cl
    mov byte [esp + 0xac], al
    mov byte [esp + 0xa8], al
    mov eax, dword [esp + 8]
    sub eax, dword [esp + 0xc]
    cmp eax, esi
    jge short .branch_13d
    mov al, byte [esp + 8]
    inc al
    mov cl, bh
    add cl, al
    and cl, 3
    mov al, 1
    shl al, cl
    mov byte [esp + 0xa8], al
.branch_13d:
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
    mov dword [esp + 0x74], 3
; Compute texture dimensions and intersect each wall column with clip bounds.
.prepare_columns:
    mov eax, dword [esp + 0xc]
    mov dword [esp + 0x70], eax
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
.branch_1d3:
    mov eax, dword [esp + 0x70]
    mov dword [esp + 0x9c], eax
    mov ecx, dword [esp + 8]
.read_clip_bounds:
    mov eax, dword [esp + 0x9c]
    mov edx, dword [eax*4 + CLIP_UPPER_Y]
    cmp edx, dword [eax*4 + CLIP_LOWER_Y]
    jle short .check_batch
    cmp eax, ecx
    jg short .check_batch
    mov eax, dword [esp + 0x8c]
    add dword [esp + 0x9c], eax
    jmp short .read_clip_bounds
.check_batch:
    mov eax, dword [esp + 8]
    sub eax, dword [esp + 0x74]
    mov ebp, dword [esp + 0x9c]
    cmp eax, ebp
    jl near .check_columns
    xor eax, eax
    mov dword [esp + 0x90], eax
    mov esi, ebp
    mov dword [esp + 0xa4], eax
.branch_236:
    mov eax, esi
    shl eax, 2
    mov ebx, dword [esp + 4]
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov ebx, dword [ebx + eax]
    mov dword [esp + edx + 0x10], ebx
    mov ebp, dword [eax + CLIP_UPPER_Y]
    cmp ebx, ebp
    jge short .branch_25e
    mov dword [esp + edx + 0x10], ebp
.branch_25e:
    mov eax, esi
    shl eax, 2
    mov edx, dword [esp]
    mov ebx, dword [edx + eax]
    dec ebx
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov dword [esp + edx + 0x50], ebx
    mov ecx, dword [eax + CLIP_LOWER_Y]
    cmp ebx, ecx
    jl short .branch_289
    lea eax, [ecx - 1]
    mov dword [esp + edx + 0x50], eax
.branch_289:
    mov ebp, dword [esp + 0xa4]
    shl ebp, 2
    mov eax, dword [esp + ebp + 0x50]
    cmp eax, dword [esp + ebp + 0x10]
    jl short .branch_2b0
    mov eax, esi
    shl eax, 2
    add eax, dword [esp + 0xc0]
    mov ebx, dword [eax]
    cmp ebx, 4
    jg short .prepare_shade
.branch_2b0:
    mov cl, byte [esp + 0xa4]
    mov eax, 1
    shl eax, cl
    add dword [esp + 0x90], eax
    jmp near .branch_3fc
; Clamp distance-based shade and select the palette lookup.
.prepare_shade:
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
    sar eax, cl
    movsx edx, byte [TEXTURE_PALETTE]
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
    mov ebp, dword [esp + 0xa4]
    mov dword [esp + ebp*4 + 0x40], eax
    movsx ecx, word [TEXTURE_V_SHIFT]
    xor ebx, ebx
    mov bl, byte [TEXTURE_V_STEP]
    mov eax, dword [esp + ebp*4 + 0x20]
    imul ebx
    sub ecx, 0x13
    shl eax, cl
    mov dword [esp + ebp*4 + 0x20], eax
    mov eax, esi
    shl eax, 2
    add eax, dword [esp + 0xc4]
    mov edx, dword [eax]
    sar edx, 6
    add edx, dword [TEXTURE_X_PAN]
    cmp dword [esp + 0x88], 0
    jne short .branch_380
    movsx eax, word [TEXTURE_TILE]
    movsx ebx, word [nosplit eax*2 + TILE_WIDTHS]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    jmp short .branch_392
.branch_380:
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    dec eax
    and edx, eax
.branch_392:
    cmp dword [esp + 0x84], 0
    jne short .branch_3b0
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    imul edx, eax
    jmp short .source_ready
.branch_3b0:
    movsx eax, word [TEXTURE_TILE]
    xor ecx, ecx
    mov cl, byte [eax + TILE_SIZE_BITS]
    sar ecx, 4
    shl edx, cl
.source_ready:
    movsx eax, word [TEXTURE_TILE]
    add edx, dword [eax*4 + TILE_CACHE]
    mov ebp, dword [esp + 0xa4]
    mov dword [esp + ebp*4 + 0x30], edx
    mov eax, dword [esp + ebp*4 + 0x10]
    sub eax, dword [VIEW_PITCH]
    lea ebx, [eax + 1]
    mov eax, dword [esp + ebp*4 + 0x20]
    imul ebx
    mov edx, dword [TEXTURE_Z_OFFSET]
    add eax, edx
    mov dword [esp + ebp*4 + 0x60], eax
.branch_3fc:
    add esi, dword [esp + 0x8c]
    mov ebp, dword [esp + 0xa4]
    inc ebp
    mov dword [esp + 0xa4], ebp
    cmp ebp, 4
    jl near .branch_236
    cmp dword [esp + 0x90], 0xf
    je near .prepare_single_column
    mov ebx, 0xc8
    xor ecx, ecx
    mov dword [esp + 0x94], ecx
    mov dword [esp + 0x98], ebx
    xor edx, edx
    mov dword [esp + 0xa4], ecx
.branch_447:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ebp, dword [esp + eax + 0x10]
    cmp ebx, ebp
    jle short .branch_45b
    mov ebx, ebp
.branch_45b:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ecx, dword [esp + eax + 0x10]
    cmp ecx, dword [esp + 0x94]
    jle short .branch_479
    mov dword [esp + 0x94], ecx
.branch_479:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ecx, dword [esp + eax + 0x50]
    cmp ecx, dword [esp + 0x98]
    jge short .branch_497
    mov dword [esp + 0x98], ecx
.branch_497:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    mov ebp, dword [esp + eax + 0x50]
    cmp edx, ebp
    jge short .branch_4ab
    mov edx, ebp
.branch_4ab:
    mov eax, dword [esp + 0xa4]
    inc eax
    mov dword [esp + 0xa4], eax
    cmp eax, 4
    jl short .branch_447
    cmp dword [esp + 0x90], 0
    jg short .draw_batch
    mov eax, dword [esp + 0x94]
    cmp eax, dword [esp + 0x98]
    jl near .branch_5e9
; Draw four compatible wall columns together where their spans allow it.
.draw_batch:
    xor eax, eax
    mov dword [esp + 0xa4], eax
.branch_4e6:
    mov cl, byte [esp + 0xa4]
    mov eax, 1
    shl eax, cl
    test dword [esp + 0x90], eax
    jne near .branch_5cc
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    cmp byte [DRAW_MODE], 0
    jne short .branch_550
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
    jmp short .draw_batch_column
.branch_550:
    mov eax, dword [esp + eax + 0x10]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [esp + 0xa4]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0xa0], edx
.draw_batch_column:
    mov dword [PROFILE_INDEX], 6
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
    call DRAW_WALL_COLUMN
    mov dword [PROFILE_INDEX], 4
.branch_5cc:
    mov esi, dword [esp + 0xa4]
    inc esi
    mov dword [esp + 0xa4], esi
    cmp esi, 4
    jl near .branch_4e6
    jmp near .prepare_single_column
.branch_5e9:
    xor ebp, ebp
    mov dword [esp + 0xa4], ebp
.branch_5f2:
    mov eax, dword [esp + 0xa4]
    shl eax, 2
    cmp byte [DRAW_MODE], 0
    jne short .branch_641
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
    jmp short .branch_66e
.branch_641:
    mov eax, dword [esp + eax + 0x10]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [esp + 0xa4]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0xa0], edx
.branch_66e:
    mov dword [PROFILE_INDEX], 6
    mov ebp, dword [esp + 0xa4]
    mov esi, dword [esp + ebp*4 + 0x30]
    mov edx, dword [esp + ebp*4 + 0x60]
    mov eax, dword [esp + 0x94]
    sub eax, dword [esp + ebp*4 + 0x10]
    shl eax, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    add ecx, eax
    mov ebx, dword [esp + ebp*4 + 0x40]
    mov eax, dword [esp + ebp*4 + 0x20]
    mov edi, dword [esp + 0xa0]
    call DRAW_WALL_COLUMN
    mov dword [esp + ebp*4 + 0x60], eax
    mov ecx, 4
    mov dword [PROFILE_INDEX], ecx
    lea esi, [ebp + 1]
    mov dword [esp + 0xa4], esi
    cmp esi, ecx
    jl near .branch_5f2
    mov eax, dword [esp + 0x98]
    mov ebp, dword [esp + 0x94]
    cmp eax, ebp
    jle near .branch_79e
    lea eax, [ebp + 1]
    cmp byte [DRAW_MODE], 0
    jne short .branch_726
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
.branch_726:
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0xa0], edx
.draw_four_columns:
    mov dword [PROFILE_INDEX], 6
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
    call DRAW_FOUR_WALL_COLUMNS
    mov dword [esp + 0xa0], eax
    mov dword [PROFILE_INDEX], 4
.branch_79e:
    mov eax, dword [esp + 0xa0]
    mov dword [esp + 0x80], eax
    xor eax, eax
    mov dword [esp + 0xa4], eax
.branch_7b5:
    mov edx, dword [esp + 0xa4]
    shl edx, 2
    mov eax, dword [esp + edx + 0x50]
    mov ebx, dword [esp + 0x98]
    cmp eax, ebx
    jle short .branch_81a
    mov dword [PROFILE_INDEX], 6
    mov edi, dword [esp + 0x80]
    add edi, dword [esp + 0xa4]
    mov esi, dword [esp + edx + 0x30]
    mov ebp, dword [esp + edx + 0x60]
    sub eax, ebx
    shl eax, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub eax, 0x100
    add ecx, eax
    mov ebx, dword [esp + edx + 0x40]
    mov eax, dword [esp + edx + 0x20]
    mov edx, ebp
    call DRAW_WALL_COLUMN
    mov dword [PROFILE_INDEX], 4
.branch_81a:
    mov esi, dword [esp + 0xa4]
    inc esi
    mov dword [esp + 0xa4], esi
    cmp esi, 4
    jl short .branch_7b5
; Handle remaining columns, including non-power-of-two texture wrapping.
.prepare_single_column:
    mov eax, dword [esp + 0x8c]
    shl eax, 2
    add dword [esp + 0x9c], eax
    jmp near .check_batch
.branch_844:
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    dec eax
    and edx, eax
.branch_856:
    cmp dword [esp + 0x84], 0
    jne short .branch_874
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    imul edx, eax
    jmp short .branch_888
.branch_874:
    movsx eax, word [TEXTURE_TILE]
    xor ecx, ecx
    mov cl, byte [eax + TILE_SIZE_BITS]
    sar ecx, 4
    shl edx, cl
.branch_888:
    movsx eax, word [TEXTURE_TILE]
    mov eax, dword [eax*4 + TILE_CACHE]
    add eax, edx
    mov dword [esp + 0x7c], eax
    mov ebx, esi
    sub ebx, dword [VIEW_PITCH]
    inc ebx
    mov eax, edi
    imul ebx
    mov edx, dword [TEXTURE_Z_OFFSET]
    add edx, eax
    cmp byte [DRAW_MODE], 0
    jne short .branch_8ef
    mov eax, dword [esp + 0x9c]
    mov ebx, dword [VIEW_LEFT]
    add ebx, eax
    sar ebx, 2
    mov eax, esi
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, ebx
    mov ebx, dword [DISPLAY_BANK]
    shl ebx, 0xe
    add eax, 0xa0000
    add eax, ebx
    mov dword [esp + 0xa0], eax
    jmp short .draw_single_column
.branch_8ef:
    mov eax, esi
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 0x9c]
    add eax, dword [FRAMEBUFFER]
    mov ebx, dword [VIEW_LEFT]
    add ebx, eax
    mov dword [esp + 0xa0], ebx
.draw_single_column:
    mov dword [PROFILE_INDEX], 6
    mov eax, ebp
    sub eax, esi
    shl eax, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    add ecx, eax
    mov eax, edi
    mov ebx, dword [esp + 0x78]
    mov esi, dword [esp + 0x7c]
    mov edi, dword [esp + 0xa0]
    call DRAW_WALL_COLUMN
    mov dword [PROFILE_INDEX], 4
.next_column:
    mov eax, dword [esp + 0x8c]
    add dword [esp + 0x9c], eax
.check_columns:
    mov eax, dword [esp + 0x9c]
    cmp eax, dword [esp + 8]
    jg near .branch_a7d
    shl eax, 2
    mov edx, dword [esp + 0xc0]
    cmp dword [edx + eax], 4
    jle short .next_column
    mov esi, dword [esp + 4]
    mov esi, dword [esi + eax]
    mov ebp, dword [esp]
    mov ebp, dword [eax + ebp]
    dec ebp
    mov edx, dword [eax + CLIP_UPPER_Y]
    cmp esi, edx
    jge short .branch_996
    mov esi, edx
.branch_996:
    mov eax, dword [esp + 0x9c]
    shl eax, 2
    mov ebx, dword [eax + CLIP_LOWER_Y]
    cmp ebp, ebx
    jl short .branch_9ad
    lea ebp, [ebx - 1]
.branch_9ad:
    cmp ebp, esi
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
    mov edx, eax
    mov edi, eax
    xor ecx, ecx
    mov cl, byte [SHADE_SHIFT]
    add ecx, 2
    sar edx, cl
    movsx eax, byte [TEXTURE_PALETTE]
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
    mov dword [esp + 0x78], edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    xor ebx, ebx
    mov bl, byte [TEXTURE_V_STEP]
    mov eax, edi
    imul ebx
    sub ecx, 0x13
    mov edi, eax
    shl edi, cl
    mov eax, dword [esp + 0x9c]
    shl eax, 2
    add eax, dword [esp + 0xc4]
    mov edx, dword [eax]
    sar edx, 6
    add edx, dword [TEXTURE_X_PAN]
    cmp dword [esp + 0x88], 0
    jne near .branch_844
    movsx eax, word [TEXTURE_TILE]
    movsx ebx, word [nosplit eax*2 + TILE_WIDTHS]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    jmp near .branch_856
.branch_a7d:
    cmp byte [DRAW_MODE], 0
    jne short .branch_abd
    mov al, byte [esp + 0xac]
    add al, al
    mov byte [esp + 0xac], al
    cmp al, 0x10
    jne short .branch_aa2
    mov byte [esp + 0xac], 1
.branch_aa2:
    xor eax, eax
    mov al, byte [esp + 0xac]
    cwde 
    shl eax, 8
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    inc dword [esp + 0x70]
.branch_abd:
    cmp dword [esp + 0x8c], 4
    jne short .complete_profile
    mov al, byte [esp + 0xac]
    cmp al, byte [esp + 0xa8]
    jne near .branch_1d3
.complete_profile:
    mov dword [PROFILE_INDEX], 1
.done:
    add esp, 0xb0
    pop ebp
    pop edi
    pop esi
    ret 8
