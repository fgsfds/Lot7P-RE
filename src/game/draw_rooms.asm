bits 32

; Initialize and draw the visible room geometry.
draw_rooms:
    push esi
    push edi
    mov esi, [esp + 0xc]
    mov dword [PROFILE_INDEX], 0x1
    mov [VIEW_X], eax
    mov [VIEW_Y], edx
    mov [VIEW_Z], ebx
    mov [VIEW_HORIZON], esi
    and ch, 0x7
    mov [VIEW_ANGLE], cx
    mov eax, [esp + 0x10]
    mov [VIEW_SECTOR_PTR], eax
    mov eax, [TICK_COUNT]
    mov [ANIMATION_TICK], eax
    ; Read the sine and cosine for the 11-bit viewing angle.
    movsx eax, cx
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax * 2 + SINE_TABLE]
    mov [VIEW_COS], eax
    mov eax, ecx
    and ah, 0x7
    cwde
    movsx eax, word [nosplit eax * 2 + SINE_TABLE]
    mov [VIEW_SIN], eax
    mov [UNSCALED_HORIZON], esi
    cmp dword [VIEW_WIDTH], 0x140
    jz short .check_video_gate
    mov ebx, [HORIZON_SCALE]
    lea eax, [esi - 0x64]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    add eax, 0x64
    mov [VIEW_HORIZON], eax
.check_video_gate:
    cmp dword [VIDEO_GATE], 0x0
    jz near .initialize_visibility
    xor edx, edx
    mov dl, [LEFT_SHIFT_KEY]
    xor eax, eax
    mov al, [RIGHT_SHIFT_KEY]
    or eax, edx
    test eax, eax
    jng short .adjust_pan_distance
    cmp byte [LEFT_BRACKET_KEY], 0x0
    jna short .check_pan_step_increase
    dec dword [PAN_STEP]
.check_pan_step_increase:
    cmp byte [RIGHT_BRACKET_KEY], 0x0
    jna short .apply_pan
    inc dword [PAN_STEP]
    jmp short .apply_pan
.adjust_pan_distance:
    cmp byte [LEFT_BRACKET_KEY], 0x0
    jna short .check_pan_distance_increase
    sub dword [PAN_DISTANCE], 0x200
.check_pan_distance_increase:
    cmp byte [RIGHT_BRACKET_KEY], 0x0
    jna short .apply_pan
    add dword [PAN_DISTANCE], 0x200
.apply_pan:
    cmp dword [PAN_REVERSED], 0x0
    jnz short .pan_backward
    mov ebx, [PAN_DISTANCE]
    mov eax, [VIEW_SIN]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add [VIEW_X], eax
    mov ebx, [PAN_DISTANCE]
    mov eax, [VIEW_COS]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    sub [VIEW_Y], eax
    cmp dword [VIDEO_MODE], 0x6
    jnz short .initialize_visibility
    mov dword [BASE_SHADE], 0xe
    mov eax, [FORWARD_DRAW_TABLE]
    jmp short .patch_draw_table
.pan_backward:
    mov ebx, [PAN_DISTANCE]
    mov eax, [VIEW_SIN]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    sub [VIEW_X], eax
    mov ebx, [PAN_DISTANCE]
    mov eax, [VIEW_COS]
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    add [VIEW_Y], eax
    cmp dword [VIDEO_MODE], 0x6
    jnz short .initialize_visibility
    mov dword [BASE_SHADE], 0xf
    mov eax, [BACKWARD_DRAW_TABLE]
.patch_draw_table:
    call PATCH_DRAW_TABLE
.initialize_visibility:
    ; Reset per-frame visibility and clipping state.
    movsx ecx, word [SECTOR_COUNT]
    add ecx, 0x3
    sar ecx, byte 0x2
    mov edi, VISITED_SECTORS
    xor eax, eax
    rep stosd
    mov ecx, [VIEW_WIDTH]
    mov esi, INITIAL_RIGHT_EDGE
    mov edi, CLIP_RIGHT_EDGE
    rep movsd
    mov ecx, [VIEW_WIDTH]
    mov esi, INITIAL_LEFT_EDGE
    mov edi, CLIP_LEFT_EDGE
    rep movsd
    mov ecx, [VIEW_WIDTH]
    mov edi, COLUMN_DEPTH
    mov eax, 0x7fffffff
    rep stosd
    mov ebx, [VIEW_SECTOR_PTR]
    mov edx, [VIEW_Y]
    mov eax, [VIEW_X]
    call UPDATE_SECTOR
    mov ax, [VIEW_WIDTH]
    mov [OPEN_COLUMNS], ax
    xor edx, edx
    mov [SCAN_COUNT], dx
    mov [WALL_GROUP_COUNT], dx
    mov [RENDER_COUNT_A], dx
    mov [RENDER_COUNT_B], dx
    mov [RENDER_COUNT_C], dx
    xor edx, edx
    mov [VISIBLE_SPRITE_COUNT], edx
    ; Collect wall groups starting at the resolved view sector.
    mov eax, [VIEW_SECTOR_PTR]
    movsx eax, word [eax]
    call SCAN_VISIBLE_SECTORS
.check_walls_to_draw:
    mov ax, [WALL_GROUP_COUNT]
    test ax, ax
    jng near .done
    cmp word [OPEN_COLUMNS], 0x0
    jng near .done
    mov dword [PROFILE_INDEX], 0x2
    movsx ecx, ax
    add ecx, 0x3
    sar ecx, byte 0x2
    mov edi, GROUP_COMPARED
    xor eax, eax
    rep stosd
    mov byte [GROUP_COMPARED], 0x1
    xor esi, esi
    mov ebx, 0x1
    mov ch, 0x1
    mov cl, 0x1
    jmp short .check_next_group
.compare_group:
    ; Compare visible wall groups to choose the front group.
    movsx edx, si
    movsx eax, bx
    call COMPARE_WALL_GROUPS
    test eax, eax
    jl short .test_front_group
    mov [ebx + GROUP_COMPARED], cl
.test_front_group:
    cmp eax, ebx
    jnz short .next_group
    mov [esi + GROUP_COMPARED], ch
    mov esi, ebx
.next_group:
    inc ebx
.check_next_group:
    movsx eax, word [WALL_GROUP_COUNT]
    cmp ebx, eax
    jl short .compare_group
    xor ebx, ebx
    jmp short .check_uncompared_group
.compare_uncompared_group:
    ; Check groups that were skipped before the front group changed.
    cmp byte [ebx + GROUP_COMPARED], 0x0
    jnz short .next_uncompared_group
    movsx edx, si
    movsx eax, bx
    call COMPARE_WALL_GROUPS
    test eax, eax
    jl short .test_new_front_group
    mov byte [ebx + GROUP_COMPARED], 0x1
.test_new_front_group:
    cmp eax, ebx
    jnz short .next_uncompared_group
    mov byte [esi + GROUP_COMPARED], 0x1
    mov esi, ebx
    xor ebx, ebx
.next_uncompared_group:
    inc ebx
.check_uncompared_group:
    movsx eax, word [WALL_GROUP_COUNT]
    cmp ebx, eax
    jl short .compare_uncompared_group
    mov dword [PROFILE_INDEX], 0x1
    movsx edx, si
    mov eax, edx
    call DRAW_WALL_GROUP
    mov eax, edx
    call DRAW_GROUP_PLANES
    cmp byte [RECORD_VISIBLE_WALLS], 0x1
    jnz short .remove_group
    movsx eax, word [nosplit esi * 2 + GROUP_FIRST_SCAN]
.mark_visible_wall:
    movsx ebx, word [nosplit eax * 2 + SCAN_WALL]
    mov edx, ebx
    sar edx, byte 0x3
    mov cl, bl
    and cl, 0x7
    mov bl, 0x1
    shl bl, cl
    or [edx + VISIBLE_WALLS], bl
    movsx eax, word [nosplit eax * 2 + NEXT_SCAN]
    cmp eax, -1
    jnz short .mark_visible_wall
.remove_group:
    ; Fill the removed slot with the last group.
    mov bx, [WALL_GROUP_COUNT]
    dec ebx
    mov [WALL_GROUP_COUNT], bx
    movsx eax, bx
    mov dx, [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov [nosplit esi * 2 + GROUP_FIRST_SCAN], dx
    mov ax, [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov [nosplit esi * 2 + GROUP_LAST_SCAN], ax
    jmp near .check_walls_to_draw
.done:
    xor esi, esi
    mov [PROFILE_INDEX], esi
    pop edi
    pop esi
    ret 0x8
