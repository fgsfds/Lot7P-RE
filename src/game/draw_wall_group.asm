bits 32

; Set up a visible wall group and draw its ceiling and floor surfaces.
draw_wall_group:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x3c
    push eax
    cwde
    mov ax, [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov [esp + 0x24], eax
    cwde
    mov ax, [nosplit eax * 2 + SCAN_SECTOR]
    mov [esp + 0x2c], eax
    cwde
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_CEILING_Z]
    mov [esp + 0x8], edx
    mov edx, [eax + SECTOR_FLOOR_Z]
    mov [esp + 0x10], edx
    mov dl, [eax + SECTOR_CEILING_FLAGS]
    mov [esp + 0x3c], dl
    mov al, [eax + SECTOR_FLOOR_FLAGS]
    mov [esp + 0x30], al
    mov ah, 0xff
    mov [esp + 0x34], ah
    mov [esp + 0x38], ah
.prepare_wall_scan:
    movsx eax, word [esp + 0x24]
    mov dx, [nosplit eax * 2 + SCAN_WALL]
    mov [esp + 0x28], edx
    movsx edx, dx
    shl edx, byte 0x5
    mov dx, [edx + WALL_NEXT_SECTOR]
    mov [esp + 0x20], edx
    movsx edx, word [esp]
    mov ebx, [esp + 0x24]
    cmp bx, [nosplit edx * 2 + GROUP_FIRST_SCAN]
    jnz short .reuse_left_depth
    ; Interpolate the reciprocal of depth across the wall scan.
    mov ebx, eax
    shl ebx, byte 0x2
    mov eax, 0x8000000
    mov edx, eax
    sar edx, byte 0x1f
    mov ecx, [ebx + SCAN_LEFT_DEPTH]
    idiv ecx
    jmp short .calculate_depth_step
.reuse_left_depth:
    mov eax, [esp + 0xc]
.calculate_depth_step:
    mov [esp + 0x14], eax
    movsx ebx, word [esp + 0x24]
    mov eax, 0x8000000
    mov edx, eax
    sar edx, byte 0x1f
    mov esi, [ebx * 4 + SCAN_RIGHT_DEPTH]
    idiv esi
    mov [esp + 0xc], eax
    mov eax, [ebx * 4 + SCAN_RIGHT]
    sub eax, [ebx * 4 + SCAN_LEFT]
    mov edx, [esp + 0xc]
    mov ebp, [esp + 0x14]
    sub edx, ebp
    lea ebx, [eax + 0x1]
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    mov [esp + 0x1c], eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .check_floor_slope
    mov ebx, [HORIZON_SCALE]
    mov eax, ebp
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x14], eax
    mov ebx, [HORIZON_SCALE]
    mov eax, [esp + 0x1c]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x1c], eax
.check_floor_slope:
    mov al, [esp + 0x30]
    and al, 0x2
    test al, al
    jna short .check_portal_height
    mov esi, [esp + 0x14]
    movsx edi, word [esp + 0x24]
    mov edi, [edi * 4 + SCAN_LEFT]
    jmp short .check_slope_column
.project_slope_column:
    movsx ecx, word [esp + 0x2c]
    mov eax, edi
    mov edx, [edi * 4 + COLUMN_DEPTH]
    mov ebx, esi
    call PROJECT_SLOPED_FLOOR_COLUMN
    add esi, [esp + 0x1c]
    inc edi
.check_slope_column:
    movsx eax, word [esp + 0x24]
    cmp edi, [eax * 4 + SCAN_RIGHT]
    jng short .project_slope_column
.check_portal_height:
    movsx eax, word [esp + 0x20]
    cmp eax, -1
    jz short .calculate_texture_columns
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_CEILING_Z]
    cmp edx, [esp + 0x8]
    jg short .calculate_texture_columns
    mov eax, [eax + SECTOR_FLOOR_Z]
    cmp eax, [esp + 0x10]
    jl short .calculate_texture_columns
    movsx eax, word [esp + 0x28]
    shl eax, byte 0x5
    mov al, [eax + WALL_FLAGS]
    and al, 0x20
    test al, al
    jna near .project_ceiling_and_floor
.calculate_texture_columns:
    ; Derive texture columns at alternating screen X coordinates.
    movsx eax, word [esp + 0x28]
    shl eax, byte 0x5
    movzx ebp, byte [eax + WALL_X_REPEAT]
    movsx edi, word [esp + 0x24]
    mov eax, [edi * 4 + SCAN_LEFT_VIEW_DEPTH]
    neg eax
    imul eax, ebp
    mov [esp + 0x4], eax
    mov ebx, [VIEW_WIDTH]
    mov eax, [edi * 4 + SCAN_LEFT_VIEW_X]
    mov ecx, 0x2
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [edi * 4 + SCAN_LEFT_VIEW_DEPTH]
    mov eax, [VIEW_WIDTH]
    sar eax, 1
    mov edx, [edi * 4 + SCAN_LEFT]
    sub edx, eax
    mov eax, edx
    mov ecx, 0x1
    imul ebx
    shrd eax, edx, cl
    sub esi, eax
    imul ebp, esi
    mov eax, [edi * 4 + SCAN_RIGHT_VIEW_DEPTH]
    sub eax, [edi * 4 + SCAN_LEFT_VIEW_DEPTH]
    sar eax, 1
    mov [esp + 0x18], eax
    mov ebx, [VIEW_WIDTH]
    mov eax, [edi * 4 + SCAN_LEFT_VIEW_X]
    sub eax, [edi * 4 + SCAN_RIGHT_VIEW_X]
    mov ecx, 0x3
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov eax, [VIEW_WIDTH]
    sar eax, 1
    mov edx, [edi * 4 + SCAN_LEFT]
    sub edx, eax
    mov eax, edx
    mov ebx, [esp + 0x18]
    mov ecx, 0x1
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov edi, [edi * 4 + SCAN_LEFT]
    jmp short .check_even_column
.calculate_even_column:
    test esi, esi
    jz short .advance_texture_terms
    mov eax, ebp
    mov ebx, esi
    mov ecx, 0x8
    mov edx, eax
    sar edx, byte 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [edi * 4 + WALL_TEXTURE_U], eax
.advance_texture_terms:
    add ebp, [esp + 0x4]
    add esi, [esp + 0x18]
    add edi, 0x2
.check_even_column:
    movsx eax, word [esp + 0x24]
    shl eax, byte 0x2
    mov edx, [eax + SCAN_RIGHT]
    inc edx
    cmp edi, edx
    jng short .calculate_even_column
    mov edi, [eax + SCAN_LEFT]
    inc edi
    jmp short .check_odd_column
.interpolate_odd_column:
    ; Average the neighboring texture columns to fill the gaps.
    mov edx, [edi * 4 + WALL_TEXTURE_U_PREVIOUS]
    add edx, [edi * 4 + WALL_TEXTURE_U_NEXT]
    sar edx, 1
    mov [edi * 4 + WALL_TEXTURE_U], edx
    add edi, 0x2
.check_odd_column:
    movsx eax, word [esp + 0x24]
    shl eax, byte 0x2
    cmp edi, [eax + SCAN_RIGHT]
    jng short .interpolate_odd_column
    mov eax, [eax + SCAN_LEFT]
    shl eax, byte 0x2
    cmp dword [eax + WALL_TEXTURE_U], 0x0
    jnl short .limit_texture_end
    xor esi, esi
    mov [eax + WALL_TEXTURE_U], esi
.limit_texture_end:
    movsx edx, word [esp + 0x28]
    shl edx, byte 0x5
    mov bl, [edx + WALL_X_REPEAT]
    test bl, bl
    jna short .check_horizontal_flip
    movsx eax, word [esp + 0x24]
    mov eax, [eax * 4 + SCAN_RIGHT]
    shl eax, byte 0x2
    mov dl, bl
    and edx, 0xff
    shl edx, byte 0x9
    cmp edx, [eax + WALL_TEXTURE_U]
    jg short .check_horizontal_flip
    dec edx
    mov [eax + WALL_TEXTURE_U], edx
.check_horizontal_flip:
    movsx eax, word [esp + 0x28]
    shl eax, byte 0x5
    mov dl, [eax + WALL_FLAGS]
    and dl, 0x8
    test dl, dl
    jna short .project_ceiling_and_floor
    movzx esi, byte [eax + WALL_X_REPEAT]
    shl esi, byte 0x9
    dec esi
    movsx edi, word [esp + 0x24]
    mov edi, [edi * 4 + SCAN_LEFT]
    movsx eax, word [esp + 0x24]
    jmp short .check_flip_column
.flip_column:
    mov edx, esi
    mov ebx, [edi * 4 + WALL_TEXTURE_U]
    sub edx, ebx
    mov [edi * 4 + WALL_TEXTURE_U], edx
    inc edi
.check_flip_column:
    cmp edi, [eax * 4 + SCAN_RIGHT]
    jng short .flip_column

.project_ceiling_and_floor:
    ; Project the ceiling and floor bounds and populate the column depth buffer.
    mov ebx, [esp + 0x8]
    sub ebx, [VIEW_Z]
    movsx edi, word [esp + 0x24]
    mov eax, SCAN_CEILING_Y
    mov edx, edi
    call PROJECT_WALL_Z
    and [esp + 0x34], al
    mov ebx, [esp + 0x10]
    sub ebx, [VIEW_Z]
    mov eax, SCAN_FLOOR_Y
    mov edx, edi
    call PROJECT_WALL_Z
    and [esp + 0x38], al
    shl edi, byte 0x2
    mov ecx, [edi + SCAN_RIGHT]
    mov ebp, [edi + SCAN_LEFT]
    sub ecx, ebp
    mov eax, ebp
    shl eax, byte 0x2
    add eax, strict dword COLUMN_DEPTH
    mov edx, [esp + 0x14]
    mov esi, [esp + 0x1c]
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .write_last_depth
.write_depth_pair:
    mov [eax], edx
    add edx, esi
    mov [eax + 0x4], edx
    add edx, esi
    add eax, 0x8
    loop .write_depth_pair
    test ebx, 0x1
    jz short .check_pick
.write_last_depth:
    mov [eax], edx
.check_pick:
    ; Resolve the picked surface when the screen point lies in this scan.
    cmp word [PICK_STATE], 0x2
    jnz near .next_wall_scan
    mov eax, [PICK_X]
    cmp eax, [edi + SCAN_LEFT]
    jl near .next_wall_scan
    cmp eax, [edi + SCAN_RIGHT]
    jg near .next_wall_scan
    shl eax, byte 0x2
    mov edx, [PICK_Y]
    cmp edx, [eax + SCAN_CEILING_Y]
    jg short .check_pick_floor
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    mov esi, 0x1
    mov [PICKED_SURFACE], si
    mov [PICK_STATE], si
    jmp near .next_wall_scan
.check_pick_floor:
    cmp edx, [eax + SCAN_FLOOR_Y]
    jl short .check_pick_portal
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    mov word [PICKED_SURFACE], 0x2
    jmp near .finish_pick
.check_pick_portal:
    movsx edx, word [esp + 0x20]
    cmp edx, -1
    jnz short .check_pick_upper_gap
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    xor eax, eax
    mov [PICKED_SURFACE], ax
    jmp near .finish_pick
.check_pick_upper_gap:
    shl edx, byte 0x5
    mov ebx, [edx + SECTOR_CEILING_Z]
    cmp ebx, [esp + 0x8]
    jng short .check_pick_lower_gap
    sub ebx, [VIEW_Z]
    mov eax, [eax + COLUMN_DEPTH]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add eax, [VIEW_HORIZON]
    cmp eax, [PICK_Y]
    jl short .check_pick_lower_gap
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    xor edi, edi
    mov [PICKED_SURFACE], di
    mov word [PICK_STATE], 0x1
.check_pick_lower_gap:
    movsx eax, word [esp + 0x20]
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_FLOOR_Z]
    cmp edx, [esp + 0x10]
    jnl short .check_masked_wall_pick
    mov ebx, edx
    sub ebx, [VIEW_Z]
    mov eax, [PICK_X]
    mov eax, [eax * 4 + COLUMN_DEPTH]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add eax, [VIEW_HORIZON]
    cmp eax, [PICK_Y]
    jg short .check_masked_wall_pick
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    cwde
    shl eax, byte 0x5
    mov dl, [eax + WALL_FLAGS]
    and dl, 0x2
    test dl, dl
    jna short .set_wall_pick
    mov ax, [eax + WALL_NEXT_WALL]
    mov [PICKED_WALL], ax
.set_wall_pick:
    xor esi, esi
    mov [PICKED_SURFACE], si
    jmp short .finish_pick
.check_masked_wall_pick:
    cmp word [PICK_STATE], 0x2
    jnz short .next_wall_scan
    movsx eax, word [esp + 0x28]
    shl eax, byte 0x5
    mov al, [eax + WALL_FLAGS]
    and al, 0x20
    test al, al
    jna short .next_wall_scan
    mov eax, [esp + 0x2c]
    mov [PICKED_SECTOR], ax
    mov eax, [esp + 0x28]
    mov [PICKED_WALL], ax
    mov word [PICKED_SURFACE], 0x4
.finish_pick:
    mov word [PICK_STATE], 0x1
.next_wall_scan:
    movsx eax, word [esp + 0x24]
    mov ax, [nosplit eax * 2 + NEXT_SCAN]
    mov [esp + 0x24], eax
    cwde
    cmp eax, -1
    jnz near .prepare_wall_scan

    ; Draw the ceiling with the flat or parallax path selected by the sector flags.
    mov al, [esp + 0x34]
    and al, 0x3
    cmp al, 0x3
    jz near .check_floor
    mov ch, [esp + 0x3c]
    test ch, 0x3
    jnz short .check_ceiling_sky
    movsx ebx, word [esp + 0x2c]
    movsx eax, word [esp]
    movsx edx, word [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov edx, [edx * 4 + SCAN_RIGHT]
    movsx eax, word [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov eax, [eax * 4 + SCAN_LEFT]
    call DRAW_FLAT_CEILING
    jmp near .check_floor
.check_ceiling_sky:
    mov al, ch
    and al, 0x1
    test al, al
    jna near .check_floor
    mov byte [TEXTURE_V_STEP], 0x8
    xor ah, ah
    mov [TEXTURE_MODE], ah
    movsx eax, word [esp + 0x2c]
    shl eax, byte 0x5
    mov ax, [eax + SECTOR_CEILING_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_ceiling_texture_settings
    xor eax, eax
    mov [TEXTURE_TILE], ax
.load_ceiling_texture_settings:
    movsx eax, word [esp + 0x2c]
    shl eax, byte 0x5
    mov dl, [eax + SECTOR_CEILING_PALETTE]
    mov [TEXTURE_PALETTE], dl
    xor edx, edx
    mov dl, [eax + SECTOR_CEILING_SHADE]
    mov [TEXTURE_SHADE], edx
    mov al, [eax + SECTOR_CEILING_X_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_X_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .calculate_ceiling_texture_shift
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.calculate_ceiling_texture_shift:
    movsx eax, word [TEXTURE_TILE]
    xor edx, edx
    mov dl, [eax + TILE_SIZE_BITS]
    sar edx, byte 0x4
    mov [TEXTURE_V_SHIFT], dx
    movsx eax, word [nosplit eax * 2 + TILE_HEIGHTS]
    movsx ecx, dx
    mov edx, 0x1
    shl edx, cl
    cmp edx, eax
    jz short .calculate_ceiling_texture_origin
    inc word [TEXTURE_V_SHIFT]
.calculate_ceiling_texture_origin:
    mov eax, 0x20
    mov cx, [TEXTURE_V_SHIFT]
    sub eax, ecx
    mov [TEXTURE_V_SHIFT], ax
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax * 2 + TILE_HEIGHTS]
    sar eax, 1
    mov edx, [SKY_Y_OFFSET]
    add edx, eax
    movsx ecx, word [TEXTURE_V_SHIFT]
    shl edx, cl
    mov eax, [TEXTURE_X_PAN]
    shl eax, byte 0x18
    add edx, eax
    mov [SKY_TEXTURE_ORIGIN], edx
    mov edi, -1
    movsx eax, word [esp]
    mov ax, [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov [esp + 0x24], eax
.ceiling_sky_scan:
    movsx edx, word [esp + 0x24]
    mov ax, [nosplit edx * 2 + SCAN_WALL]
    mov [esp + 0x28], eax
    cwde
    shl eax, byte 0x5
    mov bx, [eax + WALL_NEXT_SECTOR]
    mov [esp + 0x20], ebx
    movsx ebx, bx
    cmp ebx, -1
    jz short .begin_ceiling_sky_span
    shl ebx, byte 0x5
    test byte [ebx + SECTOR_CEILING_FLAGS], 0x1
    jz short .begin_ceiling_sky_span
    mov al, [eax + WALL_FLAGS]
    and al, 0x20
    test al, al
    jna near .flush_ceiling_sky_span
.begin_ceiling_sky_span:
    cmp edi, -1
    jnz short .check_ceiling_sky_projection
    movsx edi, word [esp + 0x24]
    mov edi, [edi * 4 + SCAN_LEFT]
.check_ceiling_sky_projection:
    mov al, [SKY_PROJECTION]
    cmp al, 0x1
    jc short .ceiling_sky_linear
    jna near .ceiling_sky_angle_table
    cmp al, 0x2
    jz near .ceiling_sky_sine
    jmp near .next_ceiling_sky_scan
.ceiling_sky_linear:
    test al, al
    jnz near .next_ceiling_sky_scan
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    jmp near .check_ceiling_linear_column
.ceiling_linear_column:
    mov eax, esi
    cmp dword [VIEW_WIDTH], 0x140
    jz short .store_ceiling_linear_column
    mov ebx, [SKY_ANGLE_SCALE]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.store_ceiling_linear_column:
    mov edx, [esi * 4 + CLIP_UPPER_Y]
    mov [esi * 4 + SKY_COLUMN_STEP], edx
    mov edx, [esi * 4 + SCAN_CEILING_Y]
    mov [esi * 4 + SKY_COLUMN_U], edx
    mov edx, [HORIZON_SCALE]
    mov [esi * 4 + SKY_BOTTOM_Y], edx
    mov edx, [VIEW_WIDTH]
    sar edx, 1
    sub eax, edx
    shl eax, byte 0x9
    mov edx, eax
    sar edx, byte 0x1f
    idiv dword [VIEW_WIDTH]
    movsx edx, word [VIEW_ANGLE]
    add eax, edx
    sar eax, 1
    and eax, strict dword 0x3ff
    shl eax, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], eax
    inc esi
.check_ceiling_linear_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng near .ceiling_linear_column
    jmp near .next_ceiling_sky_scan
.ceiling_sky_angle_table:
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    movsx edx, word [VIEW_ANGLE]
    jmp short .check_ceiling_angle_column
.ceiling_angle_column:
    mov eax, [esi * 4 + CLIP_UPPER_Y]
    mov [esi * 4 + SKY_COLUMN_STEP], eax
    mov eax, [esi * 4 + SCAN_CEILING_Y]
    mov [esi * 4 + SKY_COLUMN_U], eax
    mov eax, [HORIZON_SCALE]
    mov [esi * 4 + SKY_BOTTOM_Y], eax
    movsx eax, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    add eax, edx
    sar eax, 1
    and eax, strict dword 0x3ff
    shl eax, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], eax
    inc esi
.check_ceiling_angle_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng short .ceiling_angle_column
    jmp near .next_ceiling_sky_scan
.ceiling_sky_sine:
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    jmp near .check_ceiling_sine_column
.ceiling_sine_column:
    mov ebp, esi
    shl ebp, byte 0x2
    mov eax, [ebp + CLIP_UPPER_Y]
    mov [ebp + SKY_COLUMN_STEP], eax
    mov eax, [ebp + SCAN_CEILING_Y]
    mov [ebp + SKY_COLUMN_U], eax
    movsx ebx, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    add ebx, 0xa00
    and ebx, 0x7ff
    add ebx, ebx
    movsx ebx, word [ebx + SINE_TABLE]
    mov eax, 0x4000
    mov ecx, 0x10
    mov edx, eax
    sar edx, byte 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [ebp + SKY_BOTTOM_Y], eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .store_ceiling_sine_column
    mov ebx, [HORIZON_SCALE]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov [ebp + SKY_BOTTOM_Y], eax
.store_ceiling_sine_column:
    movsx edx, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    movsx eax, word [VIEW_ANGLE]
    add edx, eax
    sar edx, 1
    and edx, 0x3ff
    shl edx, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], edx
    inc esi
.check_ceiling_sine_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng near .ceiling_sine_column
    jmp short .next_ceiling_sky_scan
.flush_ceiling_sky_span:
    test edi, edi
    jl short .next_ceiling_sky_scan
    push dword SKY_TOP_Y
    push dword SKY_BOTTOM_Y
    mov edx, [edx * 4 + SCAN_LEFT]
    dec edx
    mov eax, edi
    mov ebx, SKY_COLUMN_STEP
    mov ecx, SKY_COLUMN_U
    call DRAW_TEXTURED_COLUMNS
    mov edi, -1
.next_ceiling_sky_scan:
    movsx eax, word [esp + 0x24]
    mov ax, [nosplit eax * 2 + NEXT_SCAN]
    mov [esp + 0x24], eax
    cwde
    cmp eax, -1
    jnz near .ceiling_sky_scan
    test edi, edi
    jl short .check_floor
    push dword SKY_TOP_Y
    push dword SKY_BOTTOM_Y
    movsx eax, word [esp + 0x8]
    movsx eax, word [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov edx, [eax * 4 + SCAN_RIGHT]
    mov eax, edi
    mov ebx, SKY_COLUMN_STEP
    mov ecx, SKY_COLUMN_U
    call DRAW_TEXTURED_COLUMNS

.check_floor:
    ; Handle the same two rendering paths for the floor.
    mov al, [esp + 0x38]
    and al, 0xc
    cmp al, 0xc
    jz near .return
    mov ch, [esp + 0x30]
    test ch, 0x3
    jnz short .check_floor_sky
    movsx ebx, word [esp + 0x2c]
    movsx eax, word [esp]
    movsx edx, word [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov edx, [edx * 4 + SCAN_RIGHT]
    movsx eax, word [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov eax, [eax * 4 + SCAN_LEFT]
    call DRAW_FLAT_FLOOR
    jmp near .return
.check_floor_sky:
    mov al, ch
    and al, 0x1
    test al, al
    jna near .return
    mov byte [TEXTURE_V_STEP], 0x8
    xor ah, ah
    mov [TEXTURE_MODE], ah
    movsx eax, word [esp + 0x2c]
    shl eax, byte 0x5
    mov ax, [eax + SECTOR_FLOOR_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_floor_texture_settings
    xor esi, esi
    mov [TEXTURE_TILE], si
.load_floor_texture_settings:
    movsx eax, word [esp + 0x2c]
    shl eax, byte 0x5
    mov dl, [eax + SECTOR_FLOOR_PALETTE]
    mov [TEXTURE_PALETTE], dl
    xor edx, edx
    mov dl, [eax + SECTOR_FLOOR_SHADE]
    mov [TEXTURE_SHADE], edx
    mov al, [eax + SECTOR_FLOOR_X_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_X_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .calculate_floor_texture_shift
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.calculate_floor_texture_shift:
    movsx eax, word [TEXTURE_TILE]
    xor edx, edx
    mov dl, [eax + TILE_SIZE_BITS]
    sar edx, byte 0x4
    mov [TEXTURE_V_SHIFT], dx
    movsx eax, word [nosplit eax * 2 + TILE_HEIGHTS]
    movsx ecx, dx
    mov edx, 0x1
    shl edx, cl
    cmp edx, eax
    jz short .calculate_floor_texture_origin
    inc word [TEXTURE_V_SHIFT]
.calculate_floor_texture_origin:
    mov eax, 0x20
    mov dx, [TEXTURE_V_SHIFT]
    sub eax, edx
    mov [TEXTURE_V_SHIFT], ax
    movsx eax, word [TEXTURE_TILE]
    movsx eax, word [nosplit eax * 2 + TILE_HEIGHTS]
    sar eax, 1
    add eax, [SKY_Y_OFFSET]
    movsx ecx, word [TEXTURE_V_SHIFT]
    shl eax, cl
    mov edx, [TEXTURE_X_PAN]
    shl edx, byte 0x18
    add eax, edx
    mov [SKY_TEXTURE_ORIGIN], eax
    mov edi, -1
    movsx eax, word [esp]
    mov ax, [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov [esp + 0x24], eax
.floor_sky_scan:
    movsx ebx, word [esp + 0x24]
    mov ax, [nosplit ebx * 2 + SCAN_WALL]
    mov [esp + 0x28], eax
    cwde
    shl eax, byte 0x5
    mov dx, [eax + WALL_NEXT_SECTOR]
    mov [esp + 0x20], edx
    movsx edx, dx
    cmp edx, -1
    jz short .begin_floor_sky_span
    shl edx, byte 0x5
    test byte [edx + SECTOR_FLOOR_FLAGS], 0x1
    jz short .begin_floor_sky_span
    mov al, [eax + WALL_FLAGS]
    and al, 0x20
    test al, al
    jna near .flush_floor_sky_span
.begin_floor_sky_span:
    cmp edi, -1
    jnz short .check_floor_sky_projection
    movsx edi, word [esp + 0x24]
    mov edi, [edi * 4 + SCAN_LEFT]
.check_floor_sky_projection:
    mov al, [SKY_PROJECTION]
    cmp al, 0x1
    jc short .floor_sky_linear
    jna near .floor_sky_angle_table
    cmp al, 0x2
    jz near .floor_sky_sine
    jmp near .next_floor_sky_scan
.floor_sky_linear:
    test al, al
    jnz near .next_floor_sky_scan
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    jmp near .check_floor_linear_column
.floor_linear_column:
    mov eax, esi
    cmp dword [VIEW_WIDTH], 0x140
    jz short .store_floor_linear_column
    mov ebx, [SKY_ANGLE_SCALE]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.store_floor_linear_column:
    mov edx, [esi * 4 + SCAN_FLOOR_Y]
    mov [esi * 4 + SKY_COLUMN_STEP], edx
    mov edx, [esi * 4 + CLIP_LOWER_Y]
    mov [esi * 4 + SKY_COLUMN_U], edx
    mov edx, [HORIZON_SCALE]
    mov [esi * 4 + SKY_BOTTOM_Y], edx
    mov edx, [VIEW_WIDTH]
    sar edx, 1
    sub eax, edx
    shl eax, byte 0x9
    mov edx, eax
    sar edx, byte 0x1f
    idiv dword [VIEW_WIDTH]
    movsx edx, word [VIEW_ANGLE]
    add eax, edx
    sar eax, 1
    and eax, strict dword 0x3ff
    shl eax, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], eax
    inc esi
.check_floor_linear_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng near .floor_linear_column
    jmp near .next_floor_sky_scan
.floor_sky_angle_table:
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    jmp short .check_floor_angle_column
.floor_angle_column:
    mov eax, [esi * 4 + SCAN_FLOOR_Y]
    mov [esi * 4 + SKY_COLUMN_STEP], eax
    mov eax, [esi * 4 + CLIP_LOWER_Y]
    mov [esi * 4 + SKY_COLUMN_U], eax
    mov eax, [HORIZON_SCALE]
    mov [esi * 4 + SKY_BOTTOM_Y], eax
    movsx edx, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    movsx eax, word [VIEW_ANGLE]
    add eax, edx
    sar eax, 1
    and eax, strict dword 0x3ff
    shl eax, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], eax
    inc esi
.check_floor_angle_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng short .floor_angle_column
    jmp near .next_floor_sky_scan
.floor_sky_sine:
    movsx esi, word [esp + 0x24]
    mov esi, [esi * 4 + SCAN_LEFT]
    jmp near .check_floor_sine_column
.floor_sine_column:
    mov ebp, esi
    shl ebp, byte 0x2
    mov eax, [ebp + SCAN_FLOOR_Y]
    mov [ebp + SKY_COLUMN_STEP], eax
    mov eax, [ebp + CLIP_LOWER_Y]
    mov [ebp + SKY_COLUMN_U], eax
    movsx eax, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx ebx, word [nosplit eax * 2 + SINE_TABLE]
    mov eax, 0x4000
    mov ecx, 0x10
    mov edx, eax
    sar edx, byte 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [ebp + SKY_BOTTOM_Y], eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .store_floor_sine_column
    mov ebx, [HORIZON_SCALE]
    mov eax, [ebp + SKY_BOTTOM_Y]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov [ebp + SKY_BOTTOM_Y], eax
.store_floor_sine_column:
    movsx eax, word [nosplit esi * 2 + SKY_ANGLE_TABLE]
    movsx edx, word [VIEW_ANGLE]
    add edx, eax
    sar edx, 1
    and edx, 0x3ff
    shl edx, byte 0x6
    mov [esi * 4 + SKY_TOP_Y], edx
    inc esi
.check_floor_sine_column:
    movsx eax, word [esp + 0x24]
    cmp esi, [eax * 4 + SCAN_RIGHT]
    jng near .floor_sine_column
    jmp short .next_floor_sky_scan
.flush_floor_sky_span:
    test edi, edi
    jl short .next_floor_sky_scan
    push dword SKY_TOP_Y
    push dword SKY_BOTTOM_Y
    mov edx, [ebx * 4 + SCAN_LEFT]
    dec edx
    mov eax, edi
    mov ebx, SKY_COLUMN_STEP
    mov ecx, SKY_COLUMN_U
    call DRAW_TEXTURED_COLUMNS
    mov edi, -1
.next_floor_sky_scan:
    movsx eax, word [esp + 0x24]
    mov ax, [nosplit eax * 2 + NEXT_SCAN]
    mov [esp + 0x24], eax
    cwde
    cmp eax, -1
    jnz near .floor_sky_scan
    test edi, edi
    jl short .return
    push dword SKY_TOP_Y
    push dword SKY_BOTTOM_Y
    movsx eax, word [esp + 0x8]
    movsx eax, word [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov edx, [eax * 4 + SCAN_RIGHT]
    mov eax, edi
    mov ebx, SKY_COLUMN_STEP
    mov ecx, SKY_COLUMN_U
    call DRAW_TEXTURED_COLUMNS
.return:
    add esp, 0x40
    jmp near DRAW_GROUP_RETURN
