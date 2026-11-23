bits 32

; Project a camera-facing world sprite and clip it against sectors and saved walls.
; Select palette/shade, handle flips and translucency, and mark visible sprites.
draw_world_sprite:
    push esi
    push edi
    push ebp
    sub esp, 0x60
    push eax
    push edx
    push ebx
    push ecx
    movsx eax, bx
    test byte [eax*4 + TILE_ANIMATION], 0xc0
    je short .tile_ready
    call TILE_ANIMATION_OFFSET
    add dword [esp + 4], eax
.tile_ready:
    movsx eax, word [esp + 4]
    add eax, eax
    cmp word [eax + TILE_WIDTHS], 0
    jle near .done
    cmp word [eax + TILE_HEIGHTS], 0
    jle near .done
    mov esi, dword [esp]
    test si, si
    jl near .done
    cmp dword [esp + 8], 0x400
    jle near .done
    movsx edx, si
    mov eax, edx
    shl eax, 2
    add eax, edx
    movsx edx, word [eax*8 + SPRITE_SECTOR]
    mov dword [esp + 0x34], edx
    mov al, byte [eax*8 + SPRITE_FLAGS]
    mov byte [esp + 0x6c], al
    and al, 2
    test al, al
    jbe short .translucency_ready
    cmp byte [TRANSLUCENCY_ENABLED], 0
    jne short .translucency_ready
    and byte [esp + 0x6c], 0xfd
.translucency_ready:
    mov eax, 0x20000
    mov ebx, dword [esp + 8]
    mov ecx, 0x12
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edx, eax
    mov edi, eax
    cmp dword [VIEW_WIDTH], 0x140
    je short .scale_ready
    mov ebx, dword [VIEW_SCALE]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
; Scale sprite repeat dimensions and apply animation offsets and flip flags.
.scale_ready:
    movsx eax, word [esp + 4]
    mov dword [esp + 0x24], eax
    mov ebp, eax
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    mov dword [esp + 0x14], eax
    movsx eax, word [nosplit ebp*2 + TILE_HEIGHTS]
    mov dword [esp + 0x44], eax
    movsx eax, word [esp]
    mov esi, eax
    shl esi, 2
    add esi, eax
    shl esi, 3
    xor ebx, ebx
    mov bl, byte [esi + SPRITE_X_REPEAT]
    imul ebx, dword [esp + 0x14]
    mov eax, edi
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x28], eax
    mov dword [esp + 0x10], eax
    xor eax, eax
    mov al, byte [esi + SPRITE_Y_REPEAT]
    movsx ebx, word [nosplit ebp*2 + TILE_HEIGHTS]
    imul ebx, eax
    mov eax, edi
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov dword [esp + 0x38], eax
    movsx eax, word [nosplit ebp*2 + TILE_WIDTHS]
    sar eax, 0xb
    mov ebp, dword [esp + 0x28]
    cmp eax, ebp
    jge near .done
    sar edx, 1
    cmp edx, dword [esp + 0x44]
    jle near .done
    sar ebp, 1
    mov eax, dword [esp + 0x24]
    shl eax, 2
    test byte [esp + 0x6c], 4
    jne short .horizontal_flip
    mov eax, dword [eax + TILE_ANIMATION]
    sar eax, 8
    and eax, 0xff
    movsx ebx, al
    xor eax, eax
    mov al, byte [esi + SPRITE_X_REPEAT]
    imul ebx, eax
    mov eax, edi
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add ebp, eax
    jmp short .horizontal_bounds
.horizontal_flip:
    mov eax, dword [eax + TILE_ANIMATION]
    sar eax, 8
    and eax, 0xff
    cbw 
    cwde 
    xor ebx, ebx
    mov bl, byte [esi + SPRITE_X_REPEAT]
    imul ebx, eax
    mov eax, edi
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    sub ebp, eax
.horizontal_bounds:
    mov eax, dword [esp + 0xc]
    sub eax, ebp
    mov ebp, eax
    movsx edx, word [esp]
    mov esi, edx
    shl esi, 2
    add esi, edx
    shl esi, 3
    xor edx, edx
    mov dl, byte [esi + SPRITE_Y_REPEAT]
    imul edx, dword [esp + 0x44]
    add edx, edx
    mov eax, dword [esi + SPRITE_Z]
    sub eax, dword [VIEW_Z]
    sub eax, edx
    mov dword [esp + 0x48], eax
    mov eax, dword [VIEW_PITCH]
    shl eax, 8
    mov dword [esp + 0x1c], eax
    mov eax, edi
    mov ebx, dword [esp + 0x48]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov edx, dword [esp + 0x1c]
    add edx, eax
    mov dword [esp + 0x48], edx
    movsx eax, word [esp + 4]
    mov eax, dword [eax*4 + TILE_ANIMATION]
    sar eax, 0x10
    and eax, 0xff
    movsx ebx, al
    xor eax, eax
    mov al, byte [esi + SPRITE_Y_REPEAT]
    imul ebx, eax
    mov eax, edi
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edx, dword [esp + 0x38]
    sar edx, 1
    add eax, edx
    mov esi, dword [esp + 0x48]
    sub esi, eax
    mov dword [esp + 0x48], esi
    mov eax, dword [esp + 0x10]
    add eax, ebp
    mov dword [esp + 0x2c], eax
    mov edx, dword [esp + 0x38]
    lea eax, [esi + edx]
    mov dword [esp + 0x30], eax
    cmp esi, eax
    jge near .done
    mov eax, ebp
    sar eax, 8
    inc eax
    mov dword [esp + 0x5c], eax
    test eax, eax
    jge short .vertical_bounds
    xor esi, esi
    mov dword [esp + 0x5c], esi
.vertical_bounds:
    mov eax, dword [esp + 0x2c]
    sar eax, 8
    mov dword [esp + 0x64], eax
    mov edx, dword [VIEW_WIDTH]
    cmp eax, edx
    jl short .select_shade
    lea eax, [edx - 1]
    mov dword [esp + 0x64], eax
; Combine sector shade with distance and select the palette lookup.
.select_shade:
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 2
    add eax, edx
    movsx ebx, byte [eax*8 + SPRITE_PALETTE]
    xor ecx, ecx
    mov cl, byte [SPRITE_PALETTE_OVERRIDE]
    add ecx, 4
    mov edx, dword [esp + 8]
    sar edx, cl
    add edx, ebx
    add edx, 6
    movsx eax, word [eax*8 + SPRITE_SECTOR]
    shl eax, 5
    mov bl, byte [eax + SECTOR_WALL_START]
    and bl, 1
    test bl, bl
    jbe short .floor_shade
    movsx ax, byte [eax + SECTOR_CEILING_SHADE]
    jmp short .combine_shade
.floor_shade:
    movsx ax, byte [eax + SECTOR_FLOOR_SHADE]
.combine_shade:
    add edx, eax
    test dx, dx
    jge short .clamp_shade
    xor edx, edx
.clamp_shade:
    mov ax, word [SHADE_COUNT]
    cmp dx, ax
    jl short .palette_ready
    mov edx, eax
    dec edx
.palette_ready:
    xor eax, eax
    mov al, byte [esp + 0x80]
    movsx edx, dx
    shl edx, 8
    mov eax, dword [eax*4 + PALETTE_TABLES]
    add eax, edx
    mov dword [esp + 0x4c], eax
    movsx eax, word [esp + 4]
    cmp dword [eax*4 + TILE_CACHE], -1
    jne short .cache_ready
    call LOAD_TILE
.cache_ready:
    movsx eax, word [esp + 4]
    mov eax, dword [eax*4 + TILE_CACHE]
    mov dword [esp + 0x3c], eax
    mov eax, dword [esp + 0x44]
    shl eax, 0x10
    mov ebx, dword [esp + 0x38]
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov dword [esp + 0x54], eax
    mov esi, dword [esp + 0x34]
    shl esi, 5
    test byte [esi + SECTOR_WALL_START], 1
    jne short .ceiling_clipped
    mov ebx, dword [esi + SECTOR_CEILING_Z]
    sub ebx, dword [VIEW_Z]
    mov eax, edi
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add eax, dword [VIEW_PITCH]
    lea esi, [eax - 1]
    jmp short .clip_floor
.ceiling_clipped:
    xor esi, esi
.clip_floor:
    mov ebx, dword [esp + 0x34]
    shl ebx, 5
    mov ebx, dword [ebx + SECTOR_FLOOR_Z]
    sub ebx, dword [VIEW_Z]
    mov eax, edi
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add eax, dword [VIEW_PITCH]
    lea edi, [eax + 1]
    mov eax, dword [esp + 0x48]
    sar eax, 8
    cmp eax, esi
    jle short .clip_left
    mov esi, eax
.clip_left:
    mov eax, dword [esp + 0x30]
    sar eax, 8
    cmp eax, edi
    jge short .prepare_horizontal_step
    mov edi, eax
.prepare_horizontal_step:
    mov eax, dword [esp + 0x5c]
    shl eax, 8
    mov dword [esp + 0x20], eax
    test byte [esp + 0x6c], 4
    jne short .vertical_flip
    mov eax, dword [esp + 0x14]
    mov ebx, dword [esp + 0x10]
    mov ecx, 0x14
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov ebx, eax
    mov dword [esp + 0x40], eax
    mov eax, dword [esp + 0x20]
    sub eax, ebp
    jmp short .horizontal_step
.vertical_flip:
    mov eax, dword [esp + 0x14]
    mov ebx, dword [esp + 0x10]
    mov ecx, 0x14
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov dword [esp + 0x40], eax
    mov ecx, eax
    neg ecx
    mov dword [esp + 0x40], ecx
    mov eax, dword [esp + 0x20]
    sub eax, dword [esp + 0x2c]
    mov ebx, ecx
.horizontal_step:
    mov ecx, 8
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x58], eax
    xor dl, dl
    mov byte [esp + 0x68], dl
    mov ebp, dword [esp + 0x5c]
    jmp short .check_view_columns
.copy_upper_clip:
    mov eax, ebp
    shl eax, 2
    mov edx, dword [eax + VIEW_UPPER_CLIP]
    mov dword [eax + SCAN_CEILING_Y], edx
    cmp esi, edx
    jle short .copy_lower_clip
    mov dword [eax + SCAN_CEILING_Y], esi
.copy_lower_clip:
    mov eax, ebp
    shl eax, 2
    mov edx, dword [eax + VIEW_LOWER_CLIP]
    mov dword [eax + SCAN_FLOOR_Y], edx
    cmp edi, edx
    jge short .next_view_column
    mov dword [eax + SCAN_FLOOR_Y], edi
.next_view_column:
    inc ebp
.check_view_columns:
    cmp ebp, dword [esp + 0x64]
    jle short .copy_upper_clip
    xor esi, esi
    jmp near .check_saved_clips
; Clip against saved walls that lie in front of the sprite.
.saved_clip:
    mov ax, word [nosplit esi*2 + SAVED_CLIP_SCANS]
    and ah, 0x3f
    movsx edi, ax
    mov eax, edi
    shl eax, 2
    mov ebp, dword [eax + SCAN_LEFT_X]
    mov ecx, dword [eax + SCAN_RIGHT_X]
    cmp ebp, dword [esp + 0x64]
    jg near .next_saved_clip
    cmp ecx, dword [esp + 0x5c]
    jl near .next_saved_clip
    mov edx, dword [eax + SCAN_LEFT_DEPTH]
    shl edx, 8
    mov ebx, dword [esp + 8]
    cmp edx, ebx
    jl short .wall_order
    mov eax, dword [eax + SCAN_RIGHT_DEPTH]
    shl eax, 8
    cmp eax, ebx
    jge near .next_saved_clip
.wall_order:
    movsx edx, word [nosplit edi*2 + SCAN_WALL]
    movsx eax, word [esp]
    call SPRITE_WALL_FRONT
    test eax, eax
    je short .intersect_left
    mov eax, edi
    shl eax, 2
    mov edx, dword [eax + SCAN_LEFT_DEPTH]
    shl edx, 8
    mov ebx, dword [esp + 8]
    cmp edx, ebx
    jge near .next_saved_clip
    mov eax, dword [eax + SCAN_RIGHT_DEPTH]
    shl eax, 8
    cmp eax, ebx
    jge near .next_saved_clip
.intersect_left:
    mov ebx, dword [esp + 0x5c]
    cmp ebp, ebx
    jge short .intersect_right
    mov ebp, ebx
.intersect_right:
    mov eax, dword [esp + 0x64]
    cmp ecx, eax
    jle short .clip_kind
    mov ecx, eax
.clip_kind:
    lea ebx, [esi + esi]
    movsx eax, word [ebx + SAVED_CLIP_SCANS]
    and eax, 0xc000
    cmp eax, 0x4000
    jb short .check_clip_kind
    shl edi, 2
    cmp eax, 0x4000
    jbe short .upper_clip
    cmp eax, 0x8000
    je short .lower_clip
    jmp near .next_saved_clip
.check_clip_kind:
    test eax, eax
    jne near .next_saved_clip
    jmp short .check_closed_columns
.close_columns:
    xor edx, edx
    mov dword [ebp*4 + SCAN_FLOOR_Y], edx
    inc ebp
.check_closed_columns:
    cmp ebp, ecx
    jle short .close_columns
    jmp near .next_saved_clip
.upper_clip:
    movsx ebx, word [ebx + SAVED_CLIP_OFFSET]
    sub ebx, dword [edi + SCAN_LEFT_X]
    jmp short .check_upper
.apply_upper_clip:
    xor edx, edx
    mov dl, byte [ebx + ebp + SAVED_CLIP_BYTES]
    mov eax, ebp
    shl eax, 2
    cmp edx, dword [eax + SCAN_CEILING_Y]
    jle short .next_upper
    mov dword [eax + SCAN_CEILING_Y], edx
.next_upper:
    inc ebp
.check_upper:
    cmp ebp, ecx
    jle short .apply_upper_clip
    jmp short .next_saved_clip
.lower_clip:
    movsx ebx, word [ebx + SAVED_CLIP_OFFSET]
    sub ebx, dword [edi + SCAN_LEFT_X]
    jmp short .check_lower
.apply_lower_clip:
    lea edx, [ebx + ebp]
    mov dl, byte [edx + SAVED_CLIP_BYTES]
    and edx, 0xff
    mov eax, ebp
    shl eax, 2
    cmp edx, dword [eax + SCAN_FLOOR_Y]
    jge short .next_lower
    mov dword [eax + SCAN_FLOOR_Y], edx
.next_lower:
    inc ebp
.check_lower:
    cmp ebp, ecx
    jle short .apply_lower_clip
.next_saved_clip:
    inc esi
.check_saved_clips:
    movsx eax, word [SAVED_CLIP_COUNT]
    cmp esi, eax
    jl near .saved_clip
    cmp word [PICK_ACTIVE], 1
    jl short .draw_columns
    mov eax, dword [PICK_X]
    cmp eax, dword [esp + 0x5c]
    jl short .draw_columns
    cmp eax, dword [esp + 0x64]
    jg short .draw_columns
    shl eax, 2
    mov edx, dword [PICK_Y]
    cmp edx, dword [eax + SCAN_CEILING_Y]
    jl short .draw_columns
    cmp edx, dword [eax + SCAN_FLOOR_Y]
    jge short .draw_columns
    mov eax, dword [esp + 0x34]
    mov word [PICK_SECTOR], ax
    mov eax, dword [esp]
    mov word [PICK_SPRITE], ax
    mov word [PICK_TYPE], 3
    mov word [PICK_ACTIVE], 1
; Set up a framebuffer column and select opaque or translucent drawing.
.draw_columns:
    mov ebp, dword [esp + 0x5c]
    jmp near .check_columns
.draw_column:
    mov esi, dword [ebp*4 + SCAN_CEILING_Y]
    mov eax, dword [ebp*4 + SCAN_FLOOR_Y]
    dec eax
    mov dword [esp + 0x18], eax
    cmp esi, eax
    jge near .next_column
    mov byte [esp + 0x68], 1
    mov eax, dword [esp + 0x58]
    sar eax, 0xc
    imul eax, dword [esp + 0x44]
    mov edx, dword [esp + 0x3c]
    add edx, eax
    mov dword [esp + 0x50], edx
    mov eax, esi
    shl eax, 8
    add eax, 0x100
    sub eax, dword [esp + 0x48]
    mov ebx, dword [esp + 0x54]
    mov ecx, 8
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
    cmp byte [DRAW_MODE], 0
    jne short .linear_destination
    mov edx, dword [VIEW_LEFT]
    add edx, ebp
    sar edx, 2
    mov eax, esi
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, edx
    mov edx, dword [DISPLAY_BANK]
    shl edx, 0xe
    add eax, 0xa0000
    add eax, edx
    mov dword [esp + 0x60], eax
    mov ecx, dword [VIEW_LEFT]
    add ecx, ebp
    and ecx, 3
    mov eax, 0x100
    shl eax, cl
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    mov eax, dword [VIEW_LEFT]
    add eax, ebp
    and eax, 3
    shl eax, 8
    add eax, 4
    mov edx, 0x3ce
    out dx, ax
    jmp short .destination_ready
.linear_destination:
    mov eax, esi
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, ebp
    add eax, dword [FRAMEBUFFER]
    mov edx, dword [VIEW_LEFT]
    add edx, eax
    mov dword [esp + 0x60], edx
.destination_ready:
    mov eax, dword [esp + 0x18]
    sub eax, esi
    shl eax, 8
    lea ecx, [eax + 0x18]
    test byte [esp + 0x6c], 2
    jne short .translucent_column
    mov eax, dword [esp + 0x54]
    mov ebx, dword [esp + 0x4c]
    mov edx, edi
    mov esi, dword [esp + 0x50]
    mov edi, dword [esp + 0x60]
    call DRAW_SPRITE_COLUMN
    jmp short .next_column
.translucent_column:
    mov eax, dword [esp + 0x54]
    mov ebx, dword [esp + 0x4c]
    mov edx, edi
    mov esi, dword [esp + 0x50]
    mov edi, dword [esp + 0x60]
    call DRAW_TRANSLUCENT_SPRITE_COLUMN
.next_column:
    mov eax, dword [esp + 0x40]
    add dword [esp + 0x58], eax
    inc ebp
.check_columns:
    cmp ebp, dword [esp + 0x64]
    jle near .draw_column
    mov dh, byte [MARK_SPRITES]
    cmp dh, 1
    jne short .done
    cmp dh, byte [esp + 0x68]
    jne short .done
    movsx eax, word [esp]
    sar eax, 3
    mov cl, byte [esp]
    and cl, 7
    mov dl, dh
    shl dl, cl
    or byte [eax + SPRITE_VISIBILITY], dl
.done:
    add esp, 0x70
    jmp near RESTORE_REGISTERS
