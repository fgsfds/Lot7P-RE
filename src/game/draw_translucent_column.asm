bits 32

; Clip and shade one translucent wall column, falling back to masked drawing when disabled.
draw_translucent_column:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov esi, eax
    test eax, eax
    jl near SHARED_RETURN
    cmp eax, dword [VIEW_WIDTH]
    jge near SHARED_RETURN
    shl eax, 2
    cmp dword [eax + COLUMN_DEPTH], 4
    jle near SHARED_RETURN
    mov dx, word [eax + SCAN_CEILING_Y]
    mov dword [esp + 0x10], edx
    mov dx, word [eax + SCAN_FLOOR_Y]
    dec edx
    mov dword [esp + 0xc], edx
    movsx edx, word [esp + 0x10]
    cmp edx, dword [eax + CLIP_UPPER_Y]
    jge short .clip_bottom
    mov ax, word [eax + CLIP_UPPER_Y]
    mov dword [esp + 0x10], eax
.clip_bottom:
    mov eax, esi
    shl eax, 2
    movsx edx, word [esp + 0xc]
    cmp edx, dword [eax + CLIP_LOWER_Y]
    jl short .reject_empty
    mov ax, word [eax + CLIP_LOWER_Y]
    dec eax
    mov dword [esp + 0xc], eax
.reject_empty:
    mov eax, dword [esp + 0xc]
    cmp ax, word [esp + 0x10]
    jl near SHARED_RETURN
    mov ebx, dword [esi*4 + COLUMN_DEPTH]
    mov eax, 0x10000
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    mov ebx, eax
    xor ecx, ecx
    mov cl, byte [SHADE_SHIFT]
    add ecx, 2
    sar edx, cl
    movsx eax, byte [TEXTURE_PALETTE]
    add edx, eax
    test dx, dx
    jge short .clamp_shade
    xor edx, edx
.clamp_shade:
    mov cx, word [SHADE_COUNT]
    cmp dx, cx
    jl short .palette_ready
    mov edx, ecx
    dec edx
.palette_ready:
    mov eax, dword [TEXTURE_Y_PAN]
    movsx edx, dx
    shl edx, 8
    mov eax, dword [eax*4 + PALETTE_TABLES]
    add eax, edx
    mov dword [esp + 4], eax
    xor eax, eax
    mov al, byte [TEXTURE_V_STEP]
    imul ebx, eax
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0x13
    shl ebx, cl
    movsx eax, word [esp + 0x10]
    sub eax, dword [VIEW_PITCH]
    inc eax
    imul eax, ebx
    mov ebp, dword [TEXTURE_Z_OFFSET]
    add ebp, eax
    mov edx, dword [esi*4 + TEXTURE_COLUMN]
    sar edx, 6
    add edx, dword [TEXTURE_X_PAN]
    movsx ecx, word [TEXTURE_TILE]
    movsx eax, word [nosplit ecx*2 + TILE_WIDTHS]
    mov dword [esp], eax
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp]
    movsx edi, word [nosplit ecx*2 + TILE_HEIGHTS]
    imul edx, edi
    cmp dword [ecx*4 + TILE_CACHE], -1
    jne short .tile_ready
    mov eax, ecx
    call LOAD_TILE
.tile_ready:
    movsx eax, word [TEXTURE_TILE]
    mov eax, dword [eax*4 + TILE_CACHE]
    add eax, edx
    mov dword [esp + 8], eax
    cmp byte [DRAW_MODE], 0
    jne short .linear_destination
    add esi, dword [VIEW_LEFT]
    sar esi, 2
    movsx eax, word [esp + 0x10]
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, esi
    mov edi, dword [DISPLAY_BANK]
    shl edi, 0xe
    add eax, 0xa0000
    jmp short .select_translucency
.linear_destination:
    movsx eax, word [esp + 0x10]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, esi
    add eax, dword [FRAMEBUFFER]
    mov edi, dword [VIEW_LEFT]
.select_translucency:
    add edi, eax
    cmp byte [TRANSLUCENCY_ENABLED], 0
    jne short .translucent_draw
    movsx edx, word [esp + 0xc]
    movsx eax, word [esp + 0x10]
    sub edx, eax
    shl edx, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    add ecx, edx
    mov eax, ebx
    mov ebx, dword [esp + 4]
    mov edx, ebp
    mov esi, dword [esp + 8]
    call DRAW_MASKED_COLUMN
    jmp near SHARED_RETURN
.translucent_draw:
    movsx eax, word [esp + 0xc]
    movsx edx, word [esp + 0x10]
    sub eax, edx
    shl eax, 8
    movsx ecx, word [TEXTURE_V_SHIFT]
    add ecx, eax
    mov eax, ebx
    mov ebx, dword [esp + 4]
    mov edx, ebp
    mov esi, dword [esp + 8]
    call DRAW_TRANSLUCENT_TEXTURE_COLUMN
    jmp near SHARED_RETURN
