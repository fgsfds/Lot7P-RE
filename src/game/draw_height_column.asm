bits 32

; Trace a floor column through a 64-by-64 height tile and its color tile.
; Shade and fill vertical pixel runs, then tighten the lower clipping bound.
draw_height_column:
    push esi
    push edi
    push ebp
    sub esp, 0x70
    push eax
    push edx
    mov esi, ebx
    mov dword [esp + 0x6c], ecx
    sar edx, 6
    mov dword [esp], edx
    sar esi, 6
    test edx, edx
    jle near .done
    test esi, esi
    jle near .done
    mov edx, dword [eax*4 + CLIP_UPPER_Y]
    cmp edx, dword [eax*4 + CLIP_LOWER_Y]
    jge near .done
    mov eax, 0x8000000
    mov edx, eax
    sar edx, 0x1f
    mov edi, dword [esp]
    idiv edi
    mov dword [esp], eax
    mov eax, 0x8000000
    mov edx, eax
    sar edx, 0x1f
    idiv esi
    mov esi, eax
    cmp dword [VIEW_WIDTH], 0x140
    je short .range_ready
    mov ebx, dword [VIEW_SCALE]
    mov eax, dword [esp]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov dword [esp], eax
    mov ebx, dword [VIEW_SCALE]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
.range_ready:
    mov eax, dword [esp]
    inc eax
    mov dword [esp], eax
    dec esi
    cmp esi, eax
    jle near .done
    test eax, eax
    jle near .done
    test esi, esi
    jle near .done
    mov eax, dword [esp + 4]
    shl eax, 2
    cmp byte [DRAW_MODE], 0
    jne short .linear_destination
    mov edx, dword [esp + 4]
    add edx, dword [VIEW_LEFT]
    sar edx, 2
    mov eax, dword [eax + CLIP_LOWER_Y]
    dec eax
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, edx
    mov edi, dword [DISPLAY_BANK]
    shl edi, 0xe
    add eax, 0xa0000
    add edi, eax
    mov ecx, dword [esp + 4]
    add ecx, dword [VIEW_LEFT]
    and ecx, 3
    mov eax, 0x100
    shl eax, cl
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    mov dword [esp + 0x5c], 0x50
    jmp short .setup_ray
.linear_destination:
    mov eax, dword [eax + CLIP_LOWER_Y]
    dec eax
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, dword [esp + 4]
    add eax, dword [FRAMEBUFFER]
    mov edi, dword [VIEW_LEFT]
    add edi, eax
    mov dword [esp + 0x5c], 0x140
; Transform the column ray using the view sine/cosine and fixed-point position.
.setup_ray:
    mov ebx, dword [esp]
    sar ebx, 2
    mov ebp, dword [VIEW_WIDTH]
    sar ebp, 1
    mov eax, dword [esp + 4]
    sub eax, ebp
    mov ebp, eax
    mov edx, dword [esp]
    imul edx, eax
    mov eax, dword [VIEW_WIDTH]
    add eax, eax
    mov dword [esp + 0x34], eax
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x34]
    mov edx, dword [VIEW_COSINE]
    imul edx, ebx
    mov dword [esp + 0x2c], edx
    mov edx, dword [VIEW_SINE]
    imul edx, eax
    mov ecx, dword [esp + 0x2c]
    sub ecx, edx
    mov edx, ecx
    sar edx, 0xc
    mov ecx, dword [VIEW_X]
    shl ecx, 6
    mov dword [esp + 0x2c], ecx
    add ecx, edx
    mov dword [esp + 0x40], ecx
    imul eax, dword [VIEW_COSINE]
    imul ebx, dword [VIEW_SINE]
    add eax, ebx
    sar eax, 0xc
    mov edx, dword [VIEW_Y]
    shl edx, 6
    mov dword [esp + 0x30], edx
    lea ecx, [edx + eax]
    mov ebx, esi
    sar ebx, 2
    mov edx, esi
    imul edx, ebp
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x34]
    mov edx, dword [VIEW_COSINE]
    imul edx, ebx
    mov dword [esp + 0x34], edx
    mov edx, dword [VIEW_SINE]
    imul edx, eax
    mov ebp, dword [esp + 0x34]
    sub ebp, edx
    mov edx, ebp
    sar edx, 0xc
    mov ebp, dword [esp + 0x2c]
    add ebp, edx
    mov dword [esp + 0x38], ebp
    imul eax, dword [VIEW_COSINE]
    imul ebx, dword [VIEW_SINE]
    add eax, ebx
    sar eax, 0xc
    mov ebx, dword [esp + 0x30]
    add ebx, eax
    mov dword [esp + 0x3c], ebx
    mov dword [esp + 0x18], edx
    mov dword [esp + 0x1c], eax
    test edx, edx
    jle short .x_direction_nonnegative
    mov word [esp + 0x28], 1
    jmp short .setup_y_direction
.x_direction_nonnegative:
    jge short .x_direction_zero
    mov word [esp + 0x28], 0xffff
    mov eax, edx
    neg eax
    mov dword [esp + 0x18], eax
    jmp short .setup_y_direction
.x_direction_zero:
    xor edx, edx
    mov word [esp + 0x28], dx
.setup_y_direction:
    mov edx, dword [esp + 0x1c]
    test edx, edx
    jle short .y_direction_nonnegative
    mov word [esp + 0x2a], 1
    jmp short .align_x
.y_direction_nonnegative:
    jge short .y_direction_zero
    mov word [esp + 0x2a], 0xffff
    mov ebp, edx
    neg ebp
    mov dword [esp + 0x1c], ebp
    jmp short .align_x
.y_direction_zero:
    xor edx, edx
    mov word [esp + 0x2a], dx
.align_x:
    mov eax, dword [esp + 0x40]
    xor al, al
    and ah, 0xfc
    mov dword [esp + 0x44], eax
    cmp word [esp + 0x28], 1
    jne short .align_y
    add eax, 0x400
    mov dword [esp + 0x44], eax
.align_y:
    mov eax, ecx
    xor al, cl
    and ah, 0xfc
    mov dword [esp + 0x48], eax
    cmp word [esp + 0x2a], 1
    jne short .setup_grid_steps
    lea edx, [eax + 0x400]
    mov dword [esp + 0x48], edx
.setup_grid_steps:
    mov eax, dword [esp + 0x44]
    mov ebx, dword [esp + 0x40]
    sub eax, ebx
    or eax, eax
    jns short .scale_y_step
    neg eax
.scale_y_step:
    mov edx, dword [esp + 0x1c]
    imul edx, eax
    mov eax, dword [esp + 0x48]
    sub eax, ecx
    or eax, eax
    jns short .scale_x_step
    neg eax
.scale_x_step:
    imul eax, dword [esp + 0x18]
    mov ebp, edx
    sub ebp, eax
    sar ebp, 0xa
    mov eax, ebx
    sar eax, 0xa
    and eax, 0x3f
    mov dword [esp + 0x10], eax
    sar ecx, 0xa
    and ecx, 0x3f
    mov dword [esp + 0x14], ecx
    mov eax, esi
    or eax, eax
    jns short .absolute_x_step
    neg eax
.absolute_x_step:
    mov edx, eax
    sar edx, 0x10
    mov eax, dword [VIEW_X]
    shl eax, 6
    mov ebx, dword [esp + 0x38]
    sub ebx, eax
    mov eax, ebx
    or eax, eax
    jns short .compare_x_steps
    neg eax
.compare_x_steps:
    cmp edx, eax
    jge near .setup_y_boundary
    mov eax, dword [VIEW_X]
    shl eax, 6
    mov edx, dword [esp + 0x38]
    sub edx, eax
    mov eax, edx
    or eax, eax
    jns short .scale_x_boundary
    neg eax
.scale_x_boundary:
    mov ebx, eax
    mov eax, esi
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    mov dword [esp + 8], eax
    cmp dword [VIEW_WIDTH], 0x140
    je short .x_boundary_distance
    mov ebx, dword [VIEW_HEIGHT]
    mov eax, edx
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 8], eax
.x_boundary_distance:
    mov eax, dword [VIEW_X]
    shl eax, 6
    mov edx, dword [esp + 0x44]
    sub edx, eax
    mov eax, edx
    or eax, eax
    jns short .scale_x_distance
    neg eax
.scale_x_distance:
    mov ebx, eax
    mov eax, dword [esp + 8]
    mov ecx, 0xa
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x20], eax
.setup_y_boundary:
    mov eax, esi
    or eax, eax
    jns short .absolute_y_step
    neg eax
.absolute_y_step:
    mov edx, eax
    sar edx, 0x10
    mov eax, dword [VIEW_Y]
    shl eax, 6
    mov ebx, dword [esp + 0x3c]
    sub ebx, eax
    mov eax, ebx
    or eax, eax
    jns short .compare_y_steps
    neg eax
.compare_y_steps:
    cmp edx, eax
    jge near .clamp_steps
    mov eax, dword [VIEW_Y]
    shl eax, 6
    mov edx, dword [esp + 0x3c]
    sub edx, eax
    mov eax, edx
    or eax, eax
    jns short .scale_y_boundary
    neg eax
.scale_y_boundary:
    mov ebx, eax
    mov eax, esi
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    mov dword [esp + 0xc], eax
    cmp dword [VIEW_WIDTH], 0x140
    je short .y_boundary_distance
    mov ebx, dword [VIEW_HEIGHT]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0xc], eax
.y_boundary_distance:
    mov eax, dword [VIEW_Y]
    shl eax, 6
    mov edx, dword [esp + 0x48]
    sub edx, eax
    mov eax, edx
    or eax, eax
    jns short .scale_y_distance
    neg eax
.scale_y_distance:
    mov ebx, eax
    mov eax, dword [esp + 0xc]
    mov ecx, 0xa
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x24], eax
; Keep grid traversal increments from dropping below eight fixed-point units.
.clamp_steps:
    cmp dword [esp + 8], 8
    jge short .clamp_y_step
    mov dword [esp + 8], 8
.clamp_y_step:
    cmp dword [esp + 0xc], 8
    jge short .clamp_x_distance
    mov dword [esp + 0xc], 8
.clamp_x_distance:
    cmp dword [esp + 0x20], 8
    jge short .clamp_y_distance
    mov dword [esp + 0x20], 8
.clamp_y_distance:
    cmp dword [esp + 0x24], 8
    jge short .select_shade
    mov dword [esp + 0x24], 8
; Combine floor shade and distance, then clamp to the available palette shades.
.select_shade:
    movsx eax, word [esp + 0x6c]
    shl eax, 5
    movsx edx, byte [eax + SECTOR_FLOOR_SHADE]
    xor ecx, ecx
    mov cl, byte [SHADE_SHIFT]
    add ecx, 2
    mov eax, dword [esp]
    sar eax, cl
    add eax, edx
    mov byte [esp + 0x74], al
    test al, al
    jge short .clamp_shade
    xor bl, bl
    mov byte [esp + 0x74], bl
.clamp_shade:
    movsx ax, byte [esp + 0x74]
    cmp ax, word [SHADE_COUNT]
    jl short .prepare_clip
    mov al, byte [SHADE_COUNT]
    dec al
    mov byte [esp + 0x74], al
.prepare_clip:
    shl esi, 6
    mov dword [esp + 0x58], esi
    cmp dword [VIEW_WIDTH], 0x140
    je short .copy_clip
    mov ebx, dword [VIEW_HEIGHT]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x58], eax
.copy_clip:
    mov eax, dword [esp + 4]
    mov edx, dword [eax*4 + CLIP_UPPER_Y]
    mov esi, dword [VIEW_PITCH]
    sub edx, esi
    mov dword [esp + 0x60], edx
    mov esi, dword [eax*4 + CLIP_LOWER_Y]
    sub esi, dword [VIEW_PITCH]
    mov edx, dword [esp + 0x18]
    mov eax, dword [esp + 0x1c]
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x1c], edx
    neg edx
    mov dword [esp + 0x1c], edx
    movsx eax, word [esp + 0x6c]
    shl eax, 5
    movsx eax, word [eax + SECTOR_FLOOR_TILE]
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .floor_tile_ready
    call LOAD_TILE
; Load the color tile and height tile referenced by the sector.
.floor_tile_ready:
    movsx eax, word [esp + 0x6c]
    shl eax, 5
    movsx eax, word [eax + SECTOR_HEIGHT_TILE]
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .height_tile_ready
    call LOAD_TILE
.height_tile_ready:
    movsx eax, word [esp + 0x6c]
    shl eax, 5
    movsx edx, word [eax + SECTOR_FLOOR_TILE]
    mov edx, dword [edx*4 + TILE_CACHE]
    mov dword [esp + 0x54], edx
    movsx edx, word [eax + SECTOR_HEIGHT_TILE]
    mov edx, dword [edx*4 + TILE_CACHE]
    mov dword [esp + 0x4c], edx
    mov eax, dword [eax + SECTOR_FLOOR_Z]
    mov edx, dword [VIEW_Z]
    sub eax, edx
    mov dword [esp + 0x50], eax
    test ebp, ebp
    setge al
    xor ah, ah
    mov dword [esp + 0x70], eax
    cwde 
    mov eax, dword [esp + eax*4 + 0x20]
    mov dword [esp + 0x68], eax
.trace_height:
    movsx edx, word [esp + 0x70]
    shl edx, 2
    mov eax, dword [esp + edx + 0x20]
    cmp eax, dword [esp + 0x58]
    jge near .update_clip
    mov eax, dword [esp + 0x10]
    mov ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x4c]
    shl eax, 6
    or eax, ebx
    mov al, byte [eax + ecx]
    and eax, 0xff
    mov dword [esp + 0x64], eax
    mov ebx, dword [esp + edx + 0x20]
    shl eax, 8
    mov edx, dword [esp + 0x50]
    sub edx, eax
    mov eax, edx
    mov ecx, 0xf
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    test eax, eax
    jl near .project_height
    cmp eax, esi
    jg short .advance_grid
    mov eax, dword [TILE_PALETTE]
    movsx ebx, byte [esp + 0x74]
    shl ebx, 8
    mov eax, dword [eax*4 + PALETTE_TABLES]
    add eax, ebx
    mov dword [esp + 0x34], eax
    mov eax, dword [esp + 0x10]
    mov ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x54]
    shl eax, 6
    or eax, ebx
    mov al, byte [eax + ecx]
    and eax, 0xff
    add eax, dword [esp + 0x34]
    mov al, byte [eax]
    and eax, 0xff
    cmp edx, dword [esp + 0x60]
    jle near .clip_run
    mov ecx, esi
    sub ecx, edx
    inc ecx
    mov ebx, dword [esp + 0x5c]
.initial_run:
    mov byte [edi], al
    sub edi, ebx
    loop .initial_run
    mov eax, edi
    mov edi, eax
    lea esi, [edx - 1]
.advance_grid:
    movsx edx, word [esp + 0x70]
    mov eax, edx
    movsx ebx, word [nosplit esp + edx*2 + 0x28]
    add ebx, dword [esp + edx*4 + 0x10]
    and ebx, 0x3f
    mov dword [esp + edx*4 + 0x10], ebx
    mov edx, dword [esp + edx*4 + 0x20]
    mov dword [esp + 0x68], edx
    mov edx, dword [esp + eax*4 + 8]
    mov ebx, dword [esp + 0x68]
    add ebx, edx
    mov dword [esp + eax*4 + 0x20], ebx
    add ebp, dword [esp + eax*4 + 0x18]
    test ebp, ebp
    setge al
    xor ah, ah
    mov dword [esp + 0x70], eax
    jmp near .trace_height
.next_grid_crossing:
    movsx edx, word [esp + 0x70]
    mov eax, edx
    movsx ebx, word [nosplit esp + edx*2 + 0x28]
    mov edx, dword [esp + edx*4 + 0x10]
    add edx, ebx
    and edx, 0x3f
    mov dword [esp + eax*4 + 0x10], edx
    mov edx, dword [esp + eax*4 + 0x20]
    mov dword [esp + 0x68], edx
    mov edx, dword [esp + eax*4 + 8]
    mov ebx, dword [esp + 0x68]
    add ebx, edx
    mov dword [esp + eax*4 + 0x20], ebx
    add ebp, dword [esp + eax*4 + 0x18]
    test ebp, ebp
    setge al
    xor ah, ah
    mov dword [esp + 0x70], eax
    cwde 
    mov eax, dword [esp + eax*4 + 0x20]
    cmp eax, dword [esp + 0x58]
    jge near .update_clip
    mov eax, dword [esp + 0x10]
    mov ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x4c]
    shl eax, 6
    or eax, ebx
    mov al, byte [eax + ecx]
    and eax, 0xff
    mov dword [esp + 0x64], eax
; Project the sampled height and fill the newly exposed vertical run.
.project_height:
    mov eax, dword [esp + 0x64]
    shl eax, 8
    mov edx, dword [esp + 0x50]
    sub edx, eax
    mov eax, edx
    mov ebx, dword [esp + 0x68]
    mov ecx, 0xf
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    cmp eax, esi
    jg near .next_grid_crossing
    mov eax, dword [TILE_PALETTE]
    movsx ebx, byte [esp + 0x74]
    shl ebx, 8
    mov eax, dword [eax*4 + PALETTE_TABLES]
    add eax, ebx
    mov dword [esp + 0x34], eax
    mov eax, dword [esp + 0x10]
    mov ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x54]
    shl eax, 6
    or eax, ebx
    mov al, byte [eax + ecx]
    and eax, 0xff
    add eax, dword [esp + 0x34]
    mov al, byte [eax]
    and eax, 0xff
    cmp edx, dword [esp + 0x60]
    jle short .clip_run
    mov ecx, esi
    sub ecx, edx
    inc ecx
    mov ebx, dword [esp + 0x5c]
.fill_run:
    mov byte [edi], al
    sub edi, ebx
    loop .fill_run
    mov eax, edi
    mov edi, eax
    lea esi, [edx - 1]
    jmp near .next_grid_crossing
.clip_run:
    mov ecx, dword [esp + 0x60]
    cmp esi, ecx
    jle short .update_clip
    mov ebp, ecx
    mov ecx, esi
    sub ecx, ebp
    mov ebx, dword [esp + 0x5c]
.fill_clipped_run:
    mov byte [edi], al
    sub edi, ebx
    loop .fill_clipped_run
    mov eax, edi
    mov esi, ebp
    dec esi
; Store the remaining lower clip bound after height-column drawing.
.update_clip:
    add esi, dword [VIEW_PITCH]
    mov eax, dword [esp + 4]
    mov dword [eax*4 + CLIP_LOWER_Y], esi
.done:
    add esp, 0x78
    pop ebp
    pop edi
    pop esi
    ret 
