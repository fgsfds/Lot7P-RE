bits 32

; Draw solid and portal wall surfaces and update clipping.
draw_portal_walls:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    movsx esi, ax
    mov si, [nosplit esi * 2 + GROUP_FIRST_SCAN]
    movsx eax, si
    mov ax, [nosplit eax * 2 + SCAN_SECTOR]
    mov [esp + 0x4], eax
    cwde
    shl eax, byte 0x5
    mov dl, [eax + SECTOR_CEILING_FLAGS]
    mov [esp + 0xc], dl
    mov al, [eax + SECTOR_FLOOR_FLAGS]
    mov [esp + 0x10], al
.draw_scan:
    movsx eax, si
    mov ax, [nosplit eax * 2 + SCAN_WALL]
    mov [esp + 0x8], eax
    cwde
    shl eax, byte 0x5
    mov dx, [eax + WALL_NEXT_SECTOR]
    mov [esp], edx
    movsx edx, dx
    cmp edx, -1
    jnz near .check_masked_portal
    ; A wall without an adjoining sector draws across the full opening.
    mov dl, [eax + WALL_Y_REPEAT]
    mov [TEXTURE_V_STEP], dl
    mov dl, [eax + WALL_FLAGS]
    mov [TEXTURE_MODE], dl
    mov ax, [eax + WALL_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_solid_wall_panning
    xor eax, eax
    mov [TEXTURE_TILE], ax
.load_solid_wall_panning:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    xor edx, edx
    mov dl, [eax + WALL_X_PAN]
    mov [TEXTURE_X_PAN], edx
    mov al, [eax + WALL_Y_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_Y_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_solid_wall_palette
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_solid_wall_palette:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov al, [eax + WALL_PALETTE]
    mov [TEXTURE_PALETTE], al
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
    jz short .calculate_solid_wall_shift
    inc word [TEXTURE_V_SHIFT]
.calculate_solid_wall_shift:
    mov eax, 0x20
    mov cx, [TEXTURE_V_SHIFT]
    sub eax, ecx
    mov [TEXTURE_V_SHIFT], ax
    test byte [TEXTURE_MODE], 0x4
    jnz short .anchor_solid_wall_floor
    movsx edx, word [esp + 0x4]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    sub eax, [edx + SECTOR_CEILING_Z]
    xor edx, edx
    mov dl, [TEXTURE_V_STEP]
    jmp short .draw_solid_wall
.anchor_solid_wall_floor:
    movsx edx, word [esp + 0x4]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ebp, [edx + SECTOR_FLOOR_Z]
    mov edx, eax
    sub edx, ebp
    xor eax, eax
    mov al, [TEXTURE_V_STEP]
.draw_solid_wall:
    imul eax, edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0xb
    shl eax, cl
    mov [SKY_TEXTURE_ORIGIN], eax
    mov eax, [TEXTURE_Y_PAN]
    shl eax, byte 0x18
    add [SKY_TEXTURE_ORIGIN], eax
    push dword WALL_TEXTURE_U
    push dword COLUMN_DEPTH
    movsx edi, si
    mov edx, [edi * 4 + SCAN_RIGHT]
    mov eax, [edi * 4 + SCAN_LEFT]
    mov ebx, SCAN_CEILING_Y
    mov ecx, SCAN_FLOOR_Y
    call DRAW_TEXTURED_COLUMNS
    mov eax, [edi * 4 + SCAN_LEFT]
    mov edi, 0xc8
    jmp short .check_solid_wall_column
.close_solid_wall_column:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    cmp ebx, [edx + CLIP_LOWER_Y]
    jg short .next_solid_wall_column
    mov [edx + CLIP_UPPER_Y], edi
    xor ebp, ebp
    mov [edx + CLIP_LOWER_Y], ebp
    dec word [OPEN_COLUMNS]
.next_solid_wall_column:
    inc eax
.check_solid_wall_column:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .close_solid_wall_column
    jmp near .record_occluding_scan

.check_masked_portal:
    ; Queue masked portals for the later masked-wall pass.
    mov al, [eax + WALL_FLAGS]
    and al, 0x10
    test al, al
    jna short .check_parallax_ceilings
    mov dx, [MASKED_SCAN_COUNT]
    movsx eax, dx
    mov [nosplit eax * 2 + MASKED_SCANS], si
    inc edx
    mov [MASKED_SCAN_COUNT], dx
.check_parallax_ceilings:
    test byte [esp + 0xc], 0x1
    jz short .check_upper_portal
    movsx eax, word [esp]
    shl eax, byte 0x5
    test byte [eax + SECTOR_CEILING_FLAGS], 0x1
    jnz near .check_parallax_floors

.check_upper_portal:
    ; Update the upper clip bounds and draw the upper wall when needed.
    movsx eax, word [esp]
    shl eax, byte 0x5
    movsx ebx, word [esp + 0x4]
    shl ebx, byte 0x5
    mov edx, [eax + SECTOR_CEILING_Z]
    cmp edx, [ebx + SECTOR_CEILING_Z]
    jg near .set_up_upper_wall
    movsx eax, si
    mov eax, [eax * 4 + SCAN_LEFT]
    jmp short .check_current_ceiling_column
.clip_to_current_ceiling:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    mov ecx, [edx + CLIP_LOWER_Y]
    cmp ebx, ecx
    jg short .next_current_ceiling_column
    mov ebx, [edx + SCAN_CEILING_Y]
    cmp ebx, [edx + CLIP_UPPER_Y]
    jng short .next_current_ceiling_column
    mov [edx + CLIP_UPPER_Y], ebx
    cmp ebx, ecx
    jng short .next_current_ceiling_column
    dec word [OPEN_COLUMNS]
.next_current_ceiling_column:
    inc eax
.check_current_ceiling_column:
    movsx edx, si
    shl edx, byte 0x2
    mov ebp, [edx + SCAN_RIGHT]
    cmp eax, ebp
    jng short .clip_to_current_ceiling
    movsx ebx, word [esp]
    shl ebx, byte 0x5
    movsx eax, word [esp + 0x4]
    shl eax, byte 0x5
    mov ebx, [ebx + SECTOR_CEILING_Z]
    cmp ebx, [eax + SECTOR_CEILING_Z]
    jnl near .check_parallax_floors
    movsx eax, word [SAVED_CLIP_COUNT]
    add eax, ebp
    mov ebp, [edx + SCAN_LEFT]
    sub eax, ebp
    inc eax
    cmp eax, strict dword 0x5000
    jnl near .check_parallax_floors
    movsx eax, word [OCCLUSION_COUNT]
    mov bx, [SAVED_CLIP_COUNT]
    mov [nosplit eax * 2 + SAVED_CLIP_OFFSETS], bx
    mov ecx, esi
    add ch, 0x40
    mov bx, [OCCLUSION_COUNT]
    movsx eax, bx
    mov [nosplit eax * 2 + OCCLUSION_SCANS], cx
    mov eax, ebp
    inc ebx
    mov [OCCLUSION_COUNT], bx
    jmp short .check_portal_ceiling_clip
.save_portal_ceiling_clip:
    mov di, [SAVED_CLIP_COUNT]
    movsx edx, di
    mov bl, [eax * 4 + CLIP_UPPER_Y]
    mov [edx + SAVED_CLIP_COLUMNS], bl
    inc edi
    mov [SAVED_CLIP_COUNT], di
    inc eax
.check_portal_ceiling_clip:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .save_portal_ceiling_clip
    jmp near .check_parallax_floors
.set_up_upper_wall:
    mov edx, [ebx + SECTOR_FLOOR_Z]
    mov edi, [eax + SECTOR_CEILING_Z]
    cmp edx, edi
    jnl short .use_neighbor_ceiling
    mov ebx, edx
    jmp short .project_upper_wall_bound
.use_neighbor_ceiling:
    mov ebx, edi
.project_upper_wall_bound:
    sub ebx, [VIEW_Z]
    movsx edx, si
    mov eax, PORTAL_UPPER_Y
    call PROJECT_WALL_Z
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov dl, [eax + WALL_Y_REPEAT]
    mov [TEXTURE_V_STEP], dl
    mov dl, [eax + WALL_FLAGS]
    mov [TEXTURE_MODE], dl
    mov ax, [eax + WALL_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_upper_wall_panning
    xor edx, edx
    mov [TEXTURE_TILE], dx
.load_upper_wall_panning:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    xor edx, edx
    mov dl, [eax + WALL_X_PAN]
    mov [TEXTURE_X_PAN], edx
    mov al, [eax + WALL_Y_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_Y_PAN], eax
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
    jz short .calculate_upper_wall_shift
    inc word [TEXTURE_V_SHIFT]
.calculate_upper_wall_shift:
    mov eax, 0x20
    mov cx, [TEXTURE_V_SHIFT]
    sub eax, ecx
    mov [TEXTURE_V_SHIFT], ax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_upper_wall_palette
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_upper_wall_palette:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov al, [eax + WALL_PALETTE]
    mov [TEXTURE_PALETTE], al
    test byte [TEXTURE_MODE], 0x4
    jnz short .anchor_upper_wall_at_ceiling
    movsx edx, word [esp]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ecx, [edx + SECTOR_CEILING_Z]
    mov edx, eax
    sub edx, ecx
    jmp short .draw_upper_wall
.anchor_upper_wall_at_ceiling:
    movsx edx, word [esp + 0x4]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ebx, [edx + SECTOR_CEILING_Z]
    mov edx, eax
    sub edx, ebx
.draw_upper_wall:
    xor eax, eax
    mov al, [TEXTURE_V_STEP]
    imul eax, edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0xb
    shl eax, cl
    mov [SKY_TEXTURE_ORIGIN], eax
    mov eax, [TEXTURE_Y_PAN]
    shl eax, byte 0x18
    add [SKY_TEXTURE_ORIGIN], eax
    push dword WALL_TEXTURE_U
    push dword COLUMN_DEPTH
    movsx edi, si
    mov edx, [edi * 4 + SCAN_RIGHT]
    mov eax, [edi * 4 + SCAN_LEFT]
    mov ebx, SCAN_CEILING_Y
    mov ecx, PORTAL_UPPER_Y
    call DRAW_TEXTURED_COLUMNS
    mov eax, [edi * 4 + SCAN_LEFT]
    jmp short .check_upper_wall_column
.clip_to_upper_wall:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    mov edi, [edx + CLIP_LOWER_Y]
    cmp ebx, edi
    jg short .next_upper_wall_column
    mov ebx, [edx + PORTAL_UPPER_Y]
    cmp ebx, [edx + CLIP_UPPER_Y]
    jng short .next_upper_wall_column
    mov [edx + CLIP_UPPER_Y], ebx
    cmp ebx, edi
    jng short .next_upper_wall_column
    dec word [OPEN_COLUMNS]
.next_upper_wall_column:
    inc eax
.check_upper_wall_column:
    movsx edx, si
    shl edx, byte 0x2
    mov edi, [edx + SCAN_RIGHT]
    cmp eax, edi
    jng short .clip_to_upper_wall
    movsx eax, word [esp]
    shl eax, byte 0x5
    mov ebx, [VIEW_Z]
    cmp ebx, [eax + SECTOR_CEILING_Z]
    jnl near .check_parallax_floors
    movsx eax, word [SAVED_CLIP_COUNT]
    add eax, edi
    sub eax, [edx + SCAN_LEFT]
    inc eax
    cmp eax, strict dword 0x5000
    jnl short .check_parallax_floors
    movsx eax, word [OCCLUSION_COUNT]
    mov bx, [SAVED_CLIP_COUNT]
    mov [nosplit eax * 2 + SAVED_CLIP_OFFSETS], bx
    mov ecx, esi
    add ch, 0x40
    mov bx, [OCCLUSION_COUNT]
    movsx eax, bx
    mov [nosplit eax * 2 + OCCLUSION_SCANS], cx
    mov eax, [edx + SCAN_LEFT]
    inc ebx
    mov [OCCLUSION_COUNT], bx
    jmp short .check_saved_upper_wall_clip
.save_upper_wall_clip:
    mov di, [SAVED_CLIP_COUNT]
    movsx ebx, di
    mov dl, [eax * 4 + CLIP_UPPER_Y]
    mov [ebx + SAVED_CLIP_COLUMNS], dl
    inc edi
    mov [SAVED_CLIP_COUNT], di
    inc eax
.check_saved_upper_wall_clip:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .save_upper_wall_clip
.check_parallax_floors:
    test byte [esp + 0x10], 0x1
    jz short .check_lower_portal
    movsx eax, word [esp]
    shl eax, byte 0x5
    test byte [eax + SECTOR_FLOOR_FLAGS], 0x1
    jnz near .check_one_sided_portal

.check_lower_portal:
    ; Update the lower clip bounds and draw the lower wall when needed.
    movsx eax, word [esp]
    shl eax, byte 0x5
    movsx ebx, word [esp + 0x4]
    shl ebx, byte 0x5
    mov edx, [eax + SECTOR_FLOOR_Z]
    cmp edx, [ebx + SECTOR_FLOOR_Z]
    jl near .set_up_lower_wall
    movsx eax, si
    mov eax, [eax * 4 + SCAN_LEFT]
    jmp short .check_current_floor_column
.clip_to_current_floor:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    mov ecx, [edx + CLIP_LOWER_Y]
    cmp ebx, ecx
    jg short .next_current_floor_column
    mov ebx, [edx + SCAN_FLOOR_Y]
    cmp ebx, ecx
    jnl short .next_current_floor_column
    mov [edx + CLIP_LOWER_Y], ebx
    mov ebx, [edx + CLIP_UPPER_Y]
    cmp ebx, [edx + CLIP_LOWER_Y]
    jng short .next_current_floor_column
    dec word [OPEN_COLUMNS]
.next_current_floor_column:
    inc eax
.check_current_floor_column:
    movsx edx, si
    shl edx, byte 0x2
    mov ecx, [edx + SCAN_RIGHT]
    cmp eax, ecx
    jng short .clip_to_current_floor
    movsx ebx, word [esp]
    shl ebx, byte 0x5
    movsx eax, word [esp + 0x4]
    shl eax, byte 0x5
    mov ebx, [ebx + SECTOR_FLOOR_Z]
    cmp ebx, [eax + SECTOR_FLOOR_Z]
    jng near .check_one_sided_portal
    movsx eax, word [SAVED_CLIP_COUNT]
    add eax, ecx
    sub eax, [edx + SCAN_LEFT]
    inc eax
    cmp eax, strict dword 0x5000
    jnl near .check_one_sided_portal
    movsx eax, word [OCCLUSION_COUNT]
    mov bx, [SAVED_CLIP_COUNT]
    mov [nosplit eax * 2 + SAVED_CLIP_OFFSETS], bx
    mov ecx, esi
    sub ch, 0x80
    mov bx, [OCCLUSION_COUNT]
    movsx eax, bx
    mov [nosplit eax * 2 + OCCLUSION_SCANS], cx
    mov eax, [edx + SCAN_LEFT]
    inc ebx
    mov [OCCLUSION_COUNT], bx
    jmp short .check_portal_floor_clip
.save_portal_floor_clip:
    mov di, [SAVED_CLIP_COUNT]
    movsx edx, di
    mov bl, [eax * 4 + CLIP_LOWER_Y]
    mov [edx + SAVED_CLIP_COLUMNS], bl
    inc edi
    mov [SAVED_CLIP_COUNT], di
    inc eax
.check_portal_floor_clip:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .save_portal_floor_clip
    jmp near .check_one_sided_portal
.set_up_lower_wall:
    mov edx, [ebx + SECTOR_CEILING_Z]
    mov edi, [eax + SECTOR_FLOOR_Z]
    cmp edx, edi
    jng short .use_neighbor_floor
    mov ebx, edx
    jmp short .project_lower_wall_bound
.use_neighbor_floor:
    mov ebx, edi
.project_lower_wall_bound:
    sub ebx, [VIEW_Z]
    movsx edx, si
    mov eax, PORTAL_LOWER_Y
    call PROJECT_WALL_Z
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov dl, [eax + WALL_FLAGS]
    and dl, 0x2
    test dl, dl
    jna near .use_current_wall_texture
    mov ax, [eax + WALL_NEXT_WALL]
    mov [esp + 0x8], eax
    cwde
    shl eax, byte 0x5
    mov dl, [eax + WALL_Y_REPEAT]
    mov [TEXTURE_V_STEP], dl
    mov dl, [eax + WALL_FLAGS]
    mov [TEXTURE_MODE], dl
    mov ax, [eax + WALL_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_neighbor_wall_panning
    xor edi, edi
    mov [TEXTURE_TILE], di
.load_neighbor_wall_panning:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    xor edx, edx
    mov dl, [eax + WALL_X_PAN]
    mov [TEXTURE_X_PAN], edx
    mov al, [eax + WALL_Y_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_Y_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_neighbor_wall_palette
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_neighbor_wall_palette:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov al, [eax + WALL_PALETTE]
    mov [TEXTURE_PALETTE], al
    movsx eax, si
    mov ax, [nosplit eax * 2 + SCAN_WALL]
    mov [esp + 0x8], eax
    jmp near .load_lower_wall_tile_size
.use_current_wall_texture:
    mov dl, [eax + WALL_Y_REPEAT]
    mov [TEXTURE_V_STEP], dl
    mov dl, [eax + WALL_FLAGS]
    mov [TEXTURE_MODE], dl
    mov ax, [eax + WALL_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_lower_wall_panning
    xor ebx, ebx
    mov [TEXTURE_TILE], bx
.load_lower_wall_panning:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    xor edx, edx
    mov dl, [eax + WALL_X_PAN]
    mov [TEXTURE_X_PAN], edx
    mov al, [eax + WALL_Y_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_Y_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_lower_wall_palette
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_lower_wall_palette:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov al, [eax + WALL_PALETTE]
    mov [TEXTURE_PALETTE], al
.load_lower_wall_tile_size:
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
    jz short .calculate_lower_wall_shift
    inc word [TEXTURE_V_SHIFT]
.calculate_lower_wall_shift:
    mov eax, 0x20
    mov cx, [TEXTURE_V_SHIFT]
    sub eax, ecx
    mov [TEXTURE_V_SHIFT], ax
    test byte [TEXTURE_MODE], 0x4
    jnz short .anchor_lower_wall_at_floor
    movsx edx, word [esp]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ecx, [edx + SECTOR_FLOOR_Z]
    mov edx, eax
    sub edx, ecx
    jmp short .draw_lower_wall
.anchor_lower_wall_at_floor:
    movsx edx, word [esp + 0x4]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ebx, [edx + SECTOR_CEILING_Z]
    mov edx, eax
    sub edx, ebx
.draw_lower_wall:
    xor eax, eax
    mov al, [TEXTURE_V_STEP]
    imul eax, edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0xb
    shl eax, cl
    mov [SKY_TEXTURE_ORIGIN], eax
    mov eax, [TEXTURE_Y_PAN]
    shl eax, byte 0x18
    add [SKY_TEXTURE_ORIGIN], eax
    push dword WALL_TEXTURE_U
    push dword COLUMN_DEPTH
    movsx edi, si
    mov edx, [edi * 4 + SCAN_RIGHT]
    mov eax, [edi * 4 + SCAN_LEFT]
    mov ebx, PORTAL_LOWER_Y
    mov ecx, SCAN_FLOOR_Y
    call DRAW_TEXTURED_COLUMNS
    mov eax, [edi * 4 + SCAN_LEFT]
    jmp short .check_lower_wall_column
.clip_to_lower_wall:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    mov ecx, [edx + CLIP_LOWER_Y]
    cmp ebx, ecx
    jg short .next_lower_wall_column
    mov ebx, [edx + PORTAL_LOWER_Y]
    cmp ebx, ecx
    jnl short .next_lower_wall_column
    mov [edx + CLIP_LOWER_Y], ebx
    mov ebx, [edx + CLIP_UPPER_Y]
    cmp ebx, [edx + CLIP_LOWER_Y]
    jng short .next_lower_wall_column
    dec word [OPEN_COLUMNS]
.next_lower_wall_column:
    inc eax
.check_lower_wall_column:
    movsx edx, si
    shl edx, byte 0x2
    mov ebp, [edx + SCAN_RIGHT]
    cmp eax, ebp
    jng short .clip_to_lower_wall
    movsx eax, word [esp]
    shl eax, byte 0x5
    mov ebx, [VIEW_Z]
    cmp ebx, [eax + SECTOR_FLOOR_Z]
    jng near .check_one_sided_portal
    movsx eax, word [SAVED_CLIP_COUNT]
    add eax, ebp
    mov ebp, [edx + SCAN_LEFT]
    sub eax, ebp
    inc eax
    cmp eax, strict dword 0x5000
    jnl short .check_one_sided_portal
    movsx eax, word [OCCLUSION_COUNT]
    mov bx, [SAVED_CLIP_COUNT]
    mov [nosplit eax * 2 + SAVED_CLIP_OFFSETS], bx
    mov ecx, esi
    sub ch, 0x80
    mov bx, [OCCLUSION_COUNT]
    movsx eax, bx
    mov [nosplit eax * 2 + OCCLUSION_SCANS], cx
    mov eax, ebp
    inc ebx
    mov [OCCLUSION_COUNT], bx
    jmp short .check_saved_lower_wall_clip
.save_lower_wall_clip:
    mov di, [SAVED_CLIP_COUNT]
    movsx edx, di
    mov bl, [eax * 4 + CLIP_LOWER_Y]
    mov [edx + SAVED_CLIP_COLUMNS], bl
    inc edi
    mov [SAVED_CLIP_COUNT], di
    inc eax
.check_saved_lower_wall_clip:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .save_lower_wall_clip

.check_one_sided_portal:
    ; A one-way wall draws its overlay and closes the opening.
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov dl, [eax + WALL_FLAGS]
    and dl, 0x20
    test dl, dl
    jna near .check_neighbor_visibility
    mov dl, [eax + WALL_Y_REPEAT]
    mov [TEXTURE_V_STEP], dl
    mov dl, [eax + WALL_FLAGS]
    mov [TEXTURE_MODE], dl
    mov ax, [eax + WALL_OVERLAY_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .load_overlay_wall_panning
    xor ebx, ebx
    mov [TEXTURE_TILE], bx
.load_overlay_wall_panning:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    xor edx, edx
    mov dl, [eax + WALL_X_PAN]
    mov [TEXTURE_X_PAN], edx
    mov al, [eax + WALL_Y_PAN]
    and eax, strict dword 0xff
    mov [TEXTURE_Y_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_overlay_wall_palette
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_overlay_wall_palette:
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    mov al, [eax + WALL_PALETTE]
    mov [TEXTURE_PALETTE], al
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
    jz short .calculate_overlay_wall_shift
    inc word [TEXTURE_V_SHIFT]
.calculate_overlay_wall_shift:
    mov eax, 0x20
    mov dx, [TEXTURE_V_SHIFT]
    sub eax, edx
    mov [TEXTURE_V_SHIFT], ax
    test byte [TEXTURE_MODE], 0x4
    jnz short .anchor_overlay_wall_at_floor
    movsx edx, word [esp]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov edi, [edx + SECTOR_CEILING_Z]
    mov edx, eax
    sub edx, edi
    jmp short .draw_overlay_wall
.anchor_overlay_wall_at_floor:
    movsx edx, word [esp + 0x4]
    shl edx, byte 0x5
    mov eax, [VIEW_Z]
    mov ecx, [edx + SECTOR_CEILING_Z]
    mov edx, eax
    sub edx, ecx
.draw_overlay_wall:
    xor eax, eax
    mov al, [TEXTURE_V_STEP]
    imul eax, edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0xb
    shl eax, cl
    mov [SKY_TEXTURE_ORIGIN], eax
    mov eax, [TEXTURE_Y_PAN]
    shl eax, byte 0x18
    add [SKY_TEXTURE_ORIGIN], eax
    push dword WALL_TEXTURE_U
    push dword COLUMN_DEPTH
    movsx edi, si
    mov edx, [edi * 4 + SCAN_RIGHT]
    mov eax, [edi * 4 + SCAN_LEFT]
    mov ebx, SCAN_CEILING_Y
    mov ecx, SCAN_FLOOR_Y
    call DRAW_TEXTURED_COLUMNS
    mov eax, [edi * 4 + SCAN_LEFT]
    mov edi, 0xc8
    jmp short .check_overlay_wall_column
.close_overlay_wall_column:
    mov edx, eax
    shl edx, byte 0x2
    mov ebx, [edx + CLIP_UPPER_Y]
    cmp ebx, [edx + CLIP_LOWER_Y]
    jg short .next_overlay_wall_column
    mov [edx + CLIP_UPPER_Y], edi
    xor ebp, ebp
    mov [edx + CLIP_LOWER_Y], ebp
    dec word [OPEN_COLUMNS]
.next_overlay_wall_column:
    inc eax
.check_overlay_wall_column:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .close_overlay_wall_column
.record_occluding_scan:
    mov dx, [OCCLUSION_COUNT]
    movsx eax, dx
    mov [nosplit eax * 2 + OCCLUSION_SCANS], si
    inc edx
    mov [OCCLUSION_COUNT], dx

.check_neighbor_visibility:
    ; Scan an unvisited neighbor only if a column is still open.
    cmp word [OPEN_COLUMNS], 0x0
    jl near .return
    movsx eax, word [esp]
    cmp byte [eax + VISITED_SECTORS], 0x0
    jnz short .next_scan
    cmp eax, -1
    jz short .next_scan
    movsx eax, word [esp + 0x8]
    shl eax, byte 0x5
    test byte [eax + WALL_FLAGS], 0x20
    jnz short .next_scan
    movsx eax, si
    mov eax, [eax * 4 + SCAN_LEFT]
    jmp short .check_portal_column
.check_open_portal_column:
    mov ebx, [eax * 4 + CLIP_UPPER_Y]
    cmp ebx, [eax * 4 + CLIP_LOWER_Y]
    jnl short .next_portal_column
    movsx eax, word [esp]
    call SCAN_VISIBLE_SECTORS
    jmp short .next_scan
.next_portal_column:
    inc eax
.check_portal_column:
    movsx edx, si
    cmp eax, [edx * 4 + SCAN_RIGHT]
    jng short .check_open_portal_column
.next_scan:
    movsx esi, si
    mov si, [nosplit esi * 2 + NEXT_SCAN]
    movsx eax, si
    cmp eax, -1
    jnz near .draw_scan
.return:
    add esp, 0x14
    jmp near DRAW_GROUP_RETURN
