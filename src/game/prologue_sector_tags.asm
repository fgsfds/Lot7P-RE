bits 32

; Prologue player-sector triggers at the start of the sector update.
prologue_sector_tags:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x20
    mov ax, [FIRST_PLAYER]
.next_player:
    mov [esp + 0x14], eax
    movsx eax, word [esp + 0x14]
    cmp eax, -1
    jz near .after_player_tags
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 77
    jnz short .check_train_stop
    mov eax, [TRAIN_START_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x0
    mov word [TRAIN_ACTIVE], 0x1
    mov word [TRAIN_SOUND_SWITCH], 0x1
    jmp short .check_once_trigger
.check_train_stop:
    cmp eax, 78
    jnz short .check_tag_81
    mov eax, [TRAIN_STOP_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x11
    mov word [TRAIN_ACTIVE], 0x0
    mov word [TRAIN_SOUND_SWITCH], 0x0
    mov dword [TRAIN_STATE], 0x0
    mov word [TAG_81_COUNT], 0x0
    mov word [TAG_82_COUNT], 0x0
    jmp short .check_once_trigger
.check_tag_81:
    cmp eax, 81
    jnz short .check_tag_82
    inc word [TAG_81_COUNT]
    jmp short .check_once_trigger
.check_tag_82:
    cmp eax, 82
    jnz short .check_once_trigger
    inc word [TAG_82_COUNT]
; Tag 1 operates sectors and status-list sprites with the same high tag, then clears the trigger's tags.
.check_once_trigger:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jnz near .check_entry_trigger
    xor edi, edi
    jmp short .check_once_sector
.once_sector:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_TAGS]
    or dx, -1
    mov eax, edi
    shl eax, byte 0x5
    mov ebx, [eax + SECTOR_TAGS]
    or bx, -1
    cmp ebx, edx
    jnz short .next_once_sector
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jz short .next_once_sector
    movsx eax, di
    call OPERATE_SECTOR
.next_once_sector:
    inc edi
.check_once_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edi, eax
    jl short .once_sector
    movsx edi, word [TRIGGER_SPRITE_HEAD]
.once_sprite:
    cmp edi, -1
    jz short .clear_once_tag
    movsx edx, word [nosplit edi * 2 + NEXT_STATUS_SPRITE]
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ecx, [eax + SECTOR_TAGS]
    or cx, -1
    mov eax, edi
    shl eax, byte 0x2
    add eax, edi
    mov eax, [eax * 8 + SPRITE_TAGS]
    or ax, strict word 0xffff
    cmp eax, ecx
    jnz short .next_once_sprite
    movsx eax, di
    call OPERATE_SPRITE
.next_once_sprite:
    mov edi, edx
    jmp short .once_sprite
.clear_once_tag:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov dword [eax + SECTOR_TAGS], 0x0
; Tag 2 operates the matching targets on sector entry and preserves the tags.
.check_entry_trigger:
    movsx eax, word [esp + 0x14]
    add eax, eax
    movsx edx, word [eax + PLAYER_SECTOR]
    shl edx, byte 0x5
    mov edx, [edx + SECTOR_TAGS]
    and edx, 0xffff
    cmp edx, 0x2
    jnz near .save_player_sector
    mov dx, [eax + PLAYER_SECTOR]
    cmp dx, [eax + PREVIOUS_SECTOR]
    jz near .save_player_sector
    xor edi, edi
    jmp short .check_entry_sector
.entry_sector:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ebx, [eax + SECTOR_TAGS]
    or bx, -1
    mov eax, edi
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_TAGS]
    or dx, -1
    cmp edx, ebx
    jnz short .next_entry_sector
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jz short .next_entry_sector
    movsx eax, di
    call OPERATE_SECTOR
.next_entry_sector:
    inc edi
.check_entry_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edi, eax
    jl short .entry_sector
    movsx edi, word [TRIGGER_SPRITE_HEAD]
.entry_sprite:
    cmp edi, -1
    jz short .save_player_sector
    movsx edx, word [nosplit edi * 2 + NEXT_STATUS_SPRITE]
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ecx, [eax + SECTOR_TAGS]
    or cx, -1
    mov eax, edi
    shl eax, byte 0x2
    add eax, edi
    mov eax, [eax * 8 + SPRITE_TAGS]
    or ax, strict word 0xffff
    cmp eax, ecx
    jnz short .next_entry_sprite
    movsx eax, di
    call OPERATE_SPRITE
.next_entry_sprite:
    mov edi, edx
    jmp short .entry_sprite
.save_player_sector:
    movsx eax, word [esp + 0x14]
    mov dx, [nosplit eax * 2 + PLAYER_SECTOR]
    mov [nosplit eax * 2 + PREVIOUS_SECTOR], dx
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_player
; Apply the triangular shade cycle to the tagged sectors and their walls.
.after_player_tags:
    xor edi, edi
    jmp near .check_shade_sector
.shade_sector:
    mov ax, [nosplit edi * 2 + SHADE_SECTORS]
    mov [esp + 0x10], eax
    mov eax, [SHADE_CLOCK]
    and eax, 0x7f
    sar eax, byte 0x2
    mov [esp + 0xc], eax
    cmp eax, 0x10
    jl short .apply_shade
    mov eax, 0x1f
    sub eax, [esp + 0xc]
    mov [esp + 0xc], eax
.apply_shade:
    movsx eax, word [esp + 0x10]
    shl eax, byte 0x5
    mov dl, [esp + 0xc]
    mov [eax + CEILING_SHADE], dl
    mov [eax + FLOOR_SHADE], dl
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    movsx edx, dx
    mov bl, [esp + 0xc]
    jmp short .check_shade_wall
.shade_wall:
    mov eax, edx
    shl eax, byte 0x5
    mov [eax + WALL_SHADE], bl
    inc edx
.check_shade_wall:
    movsx eax, cx
    cmp edx, eax
    jng short .shade_wall
    inc edi
.check_shade_sector:
    movsx eax, word [SHADE_SECTOR_COUNT]
    cmp edi, eax
    jl near .shade_sector

; Move a player entering tag 10 to the next sector in the list.
    mov ax, [FIRST_PLAYER]
.next_warp_player:
    mov [esp + 0x14], eax
    movsx edi, word [esp + 0x14]
    cmp edi, -1
    jz near .after_warp_players
    lea eax, [edi + edi]
    movsx edx, word [eax + PLAYER_SECTOR]
    shl edx, byte 0x5
    cmp dword [edx + SECTOR_TAGS], 10
    jnz near .reset_warp_latch
    cmp word [eax + WARP_LATCH], 0x0
    jnz near .advance_warp_player
    mov edx, [edi * 4 + PLAYER_Y]
    mov eax, [edi * 4 + PLAYER_X]
    call WARP_SOURCE_EFFECT
    mov edx, eax
    mov eax, WARP_MESSAGE
    call WARP_MESSAGE_EFFECT
    xor edi, edi
    movsx ebx, word [SHADE_SECTOR_COUNT]
    jmp short .check_warp_sector
.find_warp_sector:
    movsx eax, word [esp + 0x14]
    add eax, eax
    lea edx, [edi + edi]
    mov cx, [edx + SHADE_SECTORS]
    cmp cx, [eax + PLAYER_SECTOR]
    jnz short .next_warp_sector
    dec ebx
    cmp edi, ebx
    jnz short .following_warp_sector
    mov dx, [SHADE_SECTORS]
.assign_warp_sector:
    mov [eax + PLAYER_SECTOR], dx
    jmp short .measure_destination
.following_warp_sector:
    mov dx, [edx + SHADE_SECTORS + 2]
    jmp short .assign_warp_sector
.next_warp_sector:
    inc edi
.check_warp_sector:
    cmp edi, ebx
    jl short .find_warp_sector
.measure_destination:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    mov dword [esp + 0x4], 0x0
    mov dword [esp], 0x0
    movsx edx, dx
    jmp short .check_destination_wall
.sum_destination_wall:
    mov ebx, edx
    shl ebx, byte 0x5
    mov eax, [ebx + WALLS]
    add [esp + 0x4], eax
    mov eax, [ebx + WALLS + 4]
    add [esp], eax
    cmp word [ebx + WALLS + 20], 0x0
    jl short .next_destination_wall
    mov edi, edx
.next_destination_wall:
    inc edx
.check_destination_wall:
    movsx eax, cx
    cmp edx, eax
    jng short .sum_destination_wall
    movsx edx, word [esp + 0x18]
    sub eax, edx
    lea ebx, [eax + 0x1]
    mov eax, [esp + 0x4]
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    movsx esi, word [esp + 0x14]
    mov ecx, esi
    mov [esi * 4 + PLAYER_X], eax
    mov eax, [esp]
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    mov [esi * 4 + PLAYER_Y], eax
    add esi, esi
    movsx eax, word [esi + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov eax, [eax + SECTORS + 20]
    sub eax, 0x2000
    mov [ecx * 4 + PLAYER_Z], eax
    mov ebx, PLAYER_SECTOR
    add ebx, esi
    mov edx, [ecx * 4 + PLAYER_Y]
    mov eax, [ecx * 4 + PLAYER_X]
    call UPDATE_SECTOR
    shl edi, byte 0x5
    movsx eax, word [edi + WALLS + 8]
    shl eax, byte 0x5
    mov edx, [edi + WALLS]
    add edx, [eax + WALLS]
    sar edx, 1
    mov [esp + 0x4], edx
    mov edx, [edi + WALLS + 4]
    add edx, [eax + WALLS + 4]
    sar edx, 1
    mov [esp], edx
    sub edx, [ecx * 4 + PLAYER_Y]
    mov eax, [esp + 0x4]
    sub eax, [ecx * 4 + PLAYER_X]
    call VECTOR_ANGLE
    mov [esi + PLAYER_ANGLE], ax
    mov edi, [ecx * 4 + PLAYER_Z]
    add edi, 0x2000
    mov ebx, [ecx * 4 + PLAYER_Y]
    mov edx, [ecx * 4 + PLAYER_X]
    movsx eax, word [esi + PLAYER_SPRITE]
    mov ecx, edi
    call POSITION_SPRITE
    movsx edx, word [esi + PLAYER_SPRITE]
    mov eax, edx
    shl eax, byte 0x2
    add eax, edx
    mov dx, [esi + PLAYER_ANGLE]
    mov [eax * 8 + SPRITE_ANGLE], dx
    mov word [esi + WARP_LATCH], 0x1
    jmp short .advance_warp_player
.reset_warp_latch:
    mov word [eax + WARP_LATCH], 0x0
.advance_warp_player:
    movsx eax, word [esp + 0x14]
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_warp_player
.after_warp_players:
    xor edi, edi
    jmp short .check_wall_pan_sector

; Pan every wall in the listed sectors.
.pan_wall_sector:
    mov ax, [nosplit edi * 2 + WALL_PAN_SECTORS]
    mov [esp + 0x10], eax
    cwde
    shl eax, byte 0x5
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    movsx edx, dx
    jmp short .check_pan_sector_wall
.pan_sector_wall:
    mov eax, [SHADE_CLOCK]
    sar eax, byte 0x2
    and eax, strict dword 0xff
    mov bl, al
    mov eax, edx
    shl eax, byte 0x5
    mov [eax + WALL_X_PANNING], bl
    inc edx
.check_pan_sector_wall:
    movsx eax, cx
    cmp edx, eax
    jng short .pan_sector_wall
    inc edi
.check_wall_pan_sector:
    movsx eax, word [WALL_PAN_SECTOR_COUNT]
    cmp edi, eax
    jl short .pan_wall_sector

; Pan individual walls vertically and floors along both axes.
    xor edi, edi
    jmp short .check_wall_y_pan
.pan_wall_y:
    mov dl, [SHADE_CLOCK]
    not dl
    movsx eax, word [nosplit edi * 2 + WALL_Y_PAN_LIST]
    shl eax, byte 0x5
    mov [eax + WALL_Y_PANNING], dl
    inc edi
.check_wall_y_pan:
    movsx eax, word [WALL_Y_PAN_COUNT]
    cmp edi, eax
    jl short .pan_wall_y
    xor edi, edi
    jmp short .check_floor_pan
.pan_floor:
    mov eax, [SHADE_CLOCK]
    sar eax, byte 0x2
    and eax, strict dword 0xff
    mov dl, al
    movsx eax, word [nosplit edi * 2 + FLOOR_PAN_SECTORS]
    shl eax, byte 0x5
    mov [eax + FLOOR_X_PANNING], dl
    mov [eax + FLOOR_Y_PANNING], dl
    inc edi
.check_floor_pan:
    movsx eax, word [FLOOR_PAN_COUNT]
    cmp edi, eax
    jl short .pan_floor

; Move bounded sectors and bob their floors using the sine table.
    xor edi, edi
    jmp near .check_moving_sector
.move_sector:
    lea eax, [edi + edi]
    mov dx, [eax + MOVING_SECTORS]
    mov [esp + 0x10], edx
    movsx edx, dx
    shl edx, byte 0x5
    mov bx, [edx + SECTORS]
    mov [esp + 0x18], ebx
    mov ecx, ebx
    add cx, [edx + SECTORS + 2]
    dec ecx
    movsx edx, bx
    shl edx, byte 0x5
    movsx ebx, word [eax + SECTOR_X_STEP]
    add ebx, [edx + WALLS]
    cmp ebx, [edi * 4 + SECTOR_MIN_X]
    jnl short .check_y_min
    mov word [eax + SECTOR_X_STEP], 0x10
.check_y_min:
    movsx edx, word [esp + 0x18]
    shl edx, byte 0x5
    lea eax, [edi + edi]
    movsx ebx, word [eax + SECTOR_Y_STEP]
    add ebx, [edx + WALLS + 4]
    cmp ebx, [edi * 4 + SECTOR_MIN_Y]
    jnl short .check_x_max
    mov word [eax + SECTOR_Y_STEP], 0x10
.check_x_max:
    movsx edx, word [esp + 0x18]
    shl edx, byte 0x5
    lea eax, [edi + edi]
    movsx ebx, word [eax + SECTOR_X_STEP]
    add ebx, [edx + WALLS]
    cmp ebx, [edi * 4 + SECTOR_MAX_X]
    jng short .check_y_max
    mov word [eax + SECTOR_X_STEP], 0xfff0
.check_y_max:
    movsx edx, word [esp + 0x18]
    shl edx, byte 0x5
    lea eax, [edi + edi]
    movsx ebx, word [eax + SECTOR_Y_STEP]
    add ebx, [edx + WALLS + 4]
    cmp ebx, [edi * 4 + SECTOR_MAX_Y]
    jng short .prepare_wall_motion
    mov word [eax + SECTOR_Y_STEP], 0xfff0
.prepare_wall_motion:
    movsx eax, word [esp + 0x18]
    mov [esp + 0xc], eax
    jmp short .check_moving_wall
.move_wall:
    mov edx, [esp + 0xc]
    shl edx, byte 0x5
    movsx ebx, word [eax + SECTOR_Y_STEP]
    add ebx, [edx + WALLS + 4]
    movsx eax, word [eax + SECTOR_X_STEP]
    mov edx, [edx + WALLS]
    add edx, eax
    mov eax, [esp + 0xc]
    call DRAG_POINT
    inc dword [esp + 0xc]
.check_moving_wall:
    movsx edx, cx
    lea eax, [edi + edi]
    cmp edx, [esp + 0xc]
    jnl short .move_wall
    movsx edx, word [esp + 0x10]
    shl edx, byte 0x5
    movsx ecx, word [eax + SECTOR_X_STEP]
    sar ecx, byte 0x2
    movzx ebx, byte [edx + FLOOR_X_PANNING]
    sub ebx, ecx
    mov [edx + FLOOR_X_PANNING], bl
    movsx ebx, word [eax + SECTOR_Y_STEP]
    sar ebx, byte 0x2
    movzx eax, byte [edx + FLOOR_Y_PANNING]
    sub eax, ebx
    mov [edx + FLOOR_Y_PANNING], al
    mov eax, [edx + SECTORS + 20]
    mov [esp + 0xc], eax
    mov ebx, [SHADE_CLOCK]
    shl ebx, byte 0x4
    and ebx, 0x7ff
    movsx ebx, word [nosplit ebx * 2 + SINE_TABLE]
    sar ebx, byte 0x3
    add ebx, [edi * 4 + SECTOR_BASE_Z]
    mov [edx + SECTORS + 20], ebx

; Carry players and their sprites with the sector.
    mov ax, [FIRST_PLAYER]
.next_riding_player:
    mov [esp + 0x14], eax
    movsx eax, word [esp + 0x14]
    cmp eax, -1
    jz near .next_moving_sector
    lea esi, [eax + eax]
    mov dx, [esi + PLAYER_SECTOR]
    cmp dx, [esp + 0x10]
    jnz short .advance_riding_player
    movsx ebx, word [nosplit edi * 2 + SECTOR_X_STEP]
    add [eax * 4 + PLAYER_X], ebx
    movsx edx, word [nosplit edi * 2 + SECTOR_Y_STEP]
    add [eax * 4 + PLAYER_Y], edx
    movsx edx, word [esp + 0x10]
    shl edx, byte 0x5
    mov edx, [edx + SECTORS + 20]
    sub edx, [esp + 0xc]
    add [eax * 4 + PLAYER_Z], edx
    mov ecx, [eax * 4 + PLAYER_Z]
    add ecx, 0x2000
    mov ebx, [eax * 4 + PLAYER_Y]
    mov edx, [eax * 4 + PLAYER_X]
    movsx eax, word [esi + PLAYER_SPRITE]
    call POSITION_SPRITE
    movsx edx, word [esi + PLAYER_SPRITE]
    mov eax, edx
    shl eax, byte 0x2
    add eax, edx
    mov dx, [esi + PLAYER_ANGLE]
    mov [eax * 8 + SPRITE_ANGLE], dx
.advance_riding_player:
    movsx eax, word [esp + 0x14]
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_riding_player
.next_moving_sector:
    inc edi
.check_moving_sector:
    movsx eax, word [MOVING_SECTOR_COUNT]
    cmp edi, eax
    jl near .move_sector

; Swing the door about its hinge. Restore the previous angle and reverse
; direction if a moving edge intersects a player.
.after_moving_sectors:
    xor edi, edi
    jmp near .check_swing_door
.swing_door:
    lea eax, [edi + edi]
    cmp word [eax + DOOR_ANGLE_STEP], 0x0
    jz near .next_swing_door
    mov ax, [eax + DOOR_ANGLE]
    mov [esp + 0x1c], eax
    mov dword [esp + 0xc], 0x0
    jmp short .check_door_step
.step_door_angle:
    lea ecx, [edi + edi]
    mov ax, [ecx + DOOR_ANGLE]
    add ah, 0x8
    add ax, [ecx + DOOR_ANGLE_STEP]
    and ah, 0x7
    mov [ecx + DOOR_ANGLE], ax
    cmp ax, [ecx + DOOR_SOUND_STOP_ANGLE]
    jnz short .check_door_other_limit
    mov eax, 0x15
    xor edx, edx
    mov ebx, 0xa
    call PLAY_DOOR_SOUND
    mov word [ecx + DOOR_ANGLE_STEP], 0x0
.check_door_other_limit:
    lea eax, [edi + edi]
    mov dx, [eax + DOOR_ANGLE]
    cmp dx, [eax + DOOR_OTHER_STOP_ANGLE]
    jnz short .next_door_step
    mov word [eax + DOOR_ANGLE_STEP], 0x0
.next_door_step:
    inc dword [esp + 0xc]
.check_door_step:
    movzx eax, byte [DOOR_TICK_STEP]
    shl eax, byte 0x2
    cmp eax, [esp + 0xc]
    jg short .step_door_angle
    mov esi, 0x1
.rotate_door_vertex:
    mov edx, edi
    shl edx, byte 0x4
    mov eax, esi
    movsx eax, word [edx + eax * 2 + DOOR_WALLS]
    shl eax, byte 0x5
    add eax, WALLS
    lea edx, [eax + 0x4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + DOOR_ANGLE]
    push eax
    mov eax, edi
    shl eax, byte 0x5
    mov edx, esi
    mov ecx, [eax + edx * 4 + DOOR_VERTEX_Y]
    mov ebx, [eax + edx * 4 + DOOR_VERTEX_X]
    mov edx, [eax + DOOR_VERTEX_Y]
    mov eax, [eax + DOOR_VERTEX_X]
    call ROTATE_POINT
    inc esi
    cmp esi, 0x3
    jng short .rotate_door_vertex
    cmp word [ebp + DOOR_ANGLE_STEP], 0x0
    jz near .next_swing_door
    mov ax, [FIRST_PLAYER]
.next_door_player:
    mov [esp + 0x14], eax
    movsx edx, word [esp + 0x14]
    cmp edx, -1
    jz near .next_swing_door
    mov dx, [nosplit edx * 2 + PLAYER_SECTOR]
    cmp dx, [nosplit edi * 2 + DOOR_SECTORS]
    jnz near .advance_door_player
    mov dword [esp + 0x8], 0x1
    mov esi, 0x1
.test_door_edge:
    mov eax, edi
    shl eax, byte 0x4
    mov edx, esi
    movsx edx, word [eax + edx * 2 + DOOR_WALLS]
    shl edx, byte 0x5
    movsx eax, word [esp + 0x14]
    mov ebx, [edx + WALLS]
    sub ebx, [eax * 4 + PLAYER_X]
    add ebx, 0x40
    mov [esp + 0x4], ebx
    mov ebx, [edx + WALLS + 4]
    sub ebx, [eax * 4 + PLAYER_Y]
    add ebx, 0x40
    mov [esp], ebx
    movsx edx, word [edx + WALLS + 8]
    shl edx, byte 0x5
    mov ebx, [edx + WALLS]
    sub ebx, [eax * 4 + PLAYER_X]
    add ebx, 0x40
    mov edx, [edx + WALLS + 4]
    sub edx, [eax * 4 + PLAYER_Y]
    lea ecx, [edx + 0x40]
    push dword 0x80
    mov eax, [esp + 0x8]
    mov edx, [esp + 0x4]
    call SEGMENT_BOX_TEST
    cmp eax, 0x1
    jz short .restore_door_angle
    inc esi
    cmp esi, 0x3
    jng near .test_door_edge
    cmp dword [esp + 0x8], 0x0
    jnz short .advance_door_player
.restore_door_angle:
    mov edx, [esp + 0x1c]
    mov [nosplit edi * 2 + DOOR_ANGLE], dx
    mov esi, 0x1
.restore_door_vertex:
    mov edx, edi
    shl edx, byte 0x4
    mov eax, esi
    movsx eax, word [edx + eax * 2 + DOOR_WALLS]
    shl eax, byte 0x5
    add eax, WALLS
    lea edx, [eax + 0x4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + DOOR_ANGLE]
    push eax
    mov eax, edi
    shl eax, byte 0x5
    mov edx, esi
    mov ecx, [eax + edx * 4 + DOOR_VERTEX_Y]
    mov ebx, [eax + edx * 4 + DOOR_VERTEX_X]
    mov edx, [eax + DOOR_VERTEX_Y]
    mov eax, [eax + DOOR_VERTEX_X]
    call ROTATE_POINT
    inc esi
    cmp esi, 0x3
    jng short .restore_door_vertex
    mov ax, [ebp + DOOR_ANGLE_STEP]
    neg eax
    mov [ebp + DOOR_ANGLE_STEP], ax
    jmp short .next_swing_door
.advance_door_player:
    movsx eax, word [esp + 0x14]
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_door_player
.next_swing_door:
    inc edi
.check_swing_door:
    movsx eax, word [SWING_DOOR_COUNT]
    cmp edi, eax
    jl near .swing_door

; Rotate twelve vertices around the sector pivot. Back off the angle
; when a wall intersects a player in the sector or its neighbor.
.after_swing_doors:
    xor edi, edi
    jmp near .check_rotating_sector
.rotate_sector:
    movsx edx, word [nosplit edi * 2 + ROTATING_SECTORS]
    shl edx, byte 0x5
    mov dx, [edx + SECTORS]
    mov [esp + 0x18], edx
    mov bx, [nosplit edi * 2 + SECTOR_ROTATION_ANGLE]
    add bh, 0x8
    movzx dx, byte [DOOR_TICK_STEP]
    shl edx, byte 0x2
    sub ebx, edx
    mov edx, ebx
    and dh, 0x7
    mov [nosplit edi * 2 + SECTOR_ROTATION_ANGLE], dx
    xor esi, esi
.rotate_sector_vertex:
    mov eax, esp
    push eax
    lea eax, [esp + 0x8]
    push eax
    movsx eax, word [nosplit edi * 2 + SECTOR_ROTATION_ANGLE]
    push eax
    mov edx, edi
    shl edx, byte 0x2
    sub edx, edi
    shl edx, byte 0x4
    mov eax, esi
    mov ecx, [edx + eax * 4 + ROTATING_VERTEX_Y]
    mov ebx, [edx + eax * 4 + ROTATING_VERTEX_X]
    mov edx, [edi * 4 + ROTATING_PIVOT_Y]
    mov eax, [edi * 4 + ROTATING_PIVOT_X]
    call ROTATE_POINT
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, [esp + 0x4]
    mov ebx, [esp]
    call DRAG_POINT
    inc esi
    cmp esi, 0xc
    jl short .rotate_sector_vertex
    mov ax, [FIRST_PLAYER]
.next_rotating_sector_player:
    mov [esp + 0x14], eax
    movsx eax, word [esp + 0x14]
    cmp eax, -1
    jz near .next_rotating_sector
    add eax, eax
    mov bx, [eax + PLAYER_SECTOR]
    cmp bx, [nosplit edi * 2 + ROTATING_SECTORS]
    jz short .begin_rotation_collision
    movsx edx, word [esp + 0x18]
    shl edx, byte 0x5
    cmp bx, [edx + WALLS + 20]
    jnz near .advance_rotating_sector_player
.begin_rotation_collision:
    mov ebp, 0x100
.retry_rotation_collision:
    mov dword [esp + 0x8], 0x1
    xor esi, esi
.test_rotating_edge:
    movsx edx, word [esp + 0x18]
    add edx, esi
    shl edx, byte 0x5
    movsx eax, word [esp + 0x14]
    mov ebx, [edx + WALLS]
    sub ebx, [eax * 4 + PLAYER_X]
    add ebx, 0x40
    mov [esp + 0x4], ebx
    mov ebx, [edx + WALLS + 4]
    sub ebx, [eax * 4 + PLAYER_Y]
    add ebx, 0x40
    mov [esp], ebx
    movsx edx, word [edx + WALLS + 8]
    shl edx, byte 0x5
    mov ebx, [edx + WALLS]
    sub ebx, [eax * 4 + PLAYER_X]
    add ebx, 0x40
    mov edx, [edx + WALLS + 4]
    sub edx, [eax * 4 + PLAYER_Y]
    lea ecx, [edx + 0x40]
    push dword 0x80
    mov eax, [esp + 0x8]
    mov edx, [esp + 0x4]
    call SEGMENT_BOX_TEST
    cmp eax, 0x1
    jnz short .next_rotating_edge
    mov dx, [nosplit edi * 2 + SECTOR_ROTATION_ANGLE]
    inc edx
    and dh, 0x7
    mov [nosplit edi * 2 + SECTOR_ROTATION_ANGLE], dx
    xor esi, esi
.back_off_sector_vertex:
    mov eax, esp
    push eax
    lea eax, [esp + 0x8]
    push eax
    movsx eax, word [nosplit edi * 2 + SECTOR_ROTATION_ANGLE]
    push eax
    mov eax, edi
    shl eax, byte 0x2
    sub eax, edi
    shl eax, byte 0x4
    mov edx, esi
    mov ecx, [eax + edx * 4 + ROTATING_VERTEX_Y]
    mov ebx, [eax + edx * 4 + ROTATING_VERTEX_X]
    mov edx, [edi * 4 + ROTATING_PIVOT_Y]
    mov eax, [edi * 4 + ROTATING_PIVOT_X]
    call ROTATE_POINT
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, [esp + 0x4]
    mov ebx, [esp]
    call DRAG_POINT
    inc esi
    cmp esi, 0xc
    jl short .back_off_sector_vertex
    dec ebp
    jmp short .check_rotation_retries
.next_rotating_edge:
    inc esi
    cmp esi, 0xc
    jl near .test_rotating_edge
    cmp dword [esp + 0x8], 0x0
    jnz short .advance_rotating_sector_player
.check_rotation_retries:
    test ebp, ebp
    jg near .retry_rotation_collision
.advance_rotating_sector_player:
    movsx eax, word [esp + 0x14]
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_rotating_sector_player
.next_rotating_sector:
    inc edi
.check_rotating_sector:
    movsx eax, word [ROTATING_SECTOR_COUNT]
    cmp edi, eax
    jl near .rotate_sector

; Move the train geometry, riders and sprites, then update its stops.
.after_rotating_sectors:
    cmp word [TRAIN_ACTIVE], 0x0
    jz near .finish_update
    xor edi, edi
    jmp near .check_train

; Translate track vertices inside the bounds and all attached sectors.
.update_train:
    mov eax, edi
    shl eax, byte 0x8
    mov ax, [eax + TRAIN_SECTORS]
    mov [esp + 0x10], eax
    cwde
    shl eax, byte 0x5
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    movsx esi, dx
    jmp short .check_track_vertex
.test_track_vertex:
    mov eax, esi
    shl eax, byte 0x5
    mov edx, edi
    shl edx, byte 0x2
    mov ebx, [eax + WALLS]
    cmp ebx, [edx + TRACK_MIN_X]
    jng short .next_track_vertex
    mov ebx, [eax + WALLS + 4]
    cmp ebx, [edx + TRACK_MIN_Y]
    jng short .next_track_vertex
    mov ebx, [eax + WALLS]
    cmp ebx, [edx + TRACK_MAX_X]
    jnl short .next_track_vertex
    mov ebx, [eax + WALLS + 4]
    cmp ebx, [edx + TRACK_MAX_Y]
    jnl short .next_track_vertex
    mov edx, [edx + TRAIN_SPEED]
    and dl, 0xfc
    add [eax + WALLS], edx
.next_track_vertex:
    inc esi
.check_track_vertex:
    movsx eax, cx
    cmp esi, eax
    jng short .test_track_vertex
    mov dword [esp + 0xc], 0x1
    jmp near .check_train_sector
.move_train_sector:
    mov eax, edi
    shl eax, byte 0x8
    mov edx, [esp + 0xc]
    mov ax, [eax + edx * 2 + TRAIN_SECTORS]
    mov [esp + 0x10], eax
    cwde
    shl eax, byte 0x5
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    movsx esi, dx
    jmp short .check_train_wall
.move_train_wall:
    mov eax, esi
    shl eax, byte 0x5
    mov edx, [edi * 4 + TRAIN_SPEED]
    and dl, 0xfc
    add [eax + WALLS], edx
    inc esi
.check_train_wall:
    movsx eax, cx
    cmp esi, eax
    jng short .move_train_wall
    movsx edx, word [esp + 0x10]
    movsx edx, word [nosplit edx * 2 + SECTOR_SPRITE_HEAD]
.move_train_sprite:
    cmp edx, -1
    jz short .next_train_sector
    movsx esi, word [nosplit edx * 2 + NEXT_SECTOR_SPRITE]
    mov eax, edx
    shl eax, byte 0x2
    add eax, edx
    mov edx, [edi * 4 + TRAIN_SPEED]
    and dl, 0xfc
    add [eax * 8 + SPRITES], edx
    mov edx, esi
    jmp short .move_train_sprite
.next_train_sector:
    inc dword [esp + 0xc]
.check_train_sector:
    movsx eax, word [nosplit edi * 2 + TRAIN_SECTOR_COUNTS]
    cmp eax, [esp + 0xc]
    jg near .move_train_sector

; Carry players within track bounds when their floor differs from the track floor.
    mov ax, [FIRST_PLAYER]
.next_train_player:
    mov [esp + 0x14], eax
    movsx ebx, word [esp + 0x14]
    mov esi, edi
    shl esi, byte 0x2
    cmp ebx, -1
    jz near .update_train_position
    lea edx, [ebx + ebx]
    mov eax, edi
    shl eax, byte 0x8
    mov cx, [edx + PLAYER_SECTOR]
    cmp cx, [eax + TRAIN_SECTORS]
    jz near .advance_train_player
    movsx edx, cx
    shl edx, byte 0x5
    movsx eax, word [eax + TRAIN_SECTORS]
    shl eax, byte 0x5
    mov edx, [edx + SECTORS + 20]
    cmp edx, [eax + SECTORS + 20]
    jz near .advance_train_player
    mov eax, ebx
    shl eax, byte 0x2
    mov edx, [eax + PLAYER_X]
    cmp edx, [esi + TRACK_MIN_X]
    jng near .advance_train_player
    mov edx, [eax + PLAYER_Y]
    cmp edx, [esi + TRACK_MIN_Y]
    jng near .advance_train_player
    mov edx, [eax + PLAYER_X]
    cmp edx, [esi + TRACK_MAX_X]
    jnl near .advance_train_player
    mov edx, [eax + PLAYER_Y]
    cmp edx, [esi + TRACK_MAX_Y]
    jnl near .clear_rider_flag
    mov edx, [esi + TRAIN_SPEED]
    and dl, 0xfc
    add [eax + PLAYER_X], edx
    mov word [TRAIN_HAS_RIDER], 0x1
    cmp word [TRAIN_MOVEMENT_SOUND], 0x0
    jz short .position_train_player_sprite
    mov eax, [TRAIN_CLOCK]
    sub eax, [LAST_TRAIN_SOUND]
    cmp eax, strict dword 0xc8
    jng short .position_train_player_sprite
    mov eax, 0x61
    xor edx, edx
    mov ebx, 0xa
    call PLAY_DOOR_SOUND
    mov eax, [TRAIN_CLOCK]
    mov [LAST_TRAIN_SOUND], eax
.position_train_player_sprite:
    movsx esi, word [esp + 0x14]
    mov ecx, [esi * 4 + PLAYER_Z]
    add ecx, 0x2000
    mov ebx, [esi * 4 + PLAYER_Y]
    mov edx, [esi * 4 + PLAYER_X]
    movsx eax, word [nosplit esi * 2 + PLAYER_SPRITE]
    call POSITION_SPRITE
    movsx edx, word [nosplit esi * 2 + PLAYER_SPRITE]
    mov eax, edx
    shl eax, byte 0x2
    add eax, edx
    mov dx, [nosplit esi * 2 + PLAYER_ANGLE]
    mov [eax * 8 + SPRITE_ANGLE], dx
    jmp short .advance_train_player
.clear_rider_flag:
    mov word [TRAIN_HAS_RIDER], 0x0
.advance_train_player:
    movsx eax, word [esp + 0x14]
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_train_player

; Update distance-based sound and adjust speed toward the selected stop.
.update_train_position:
    mov eax, [esi + TRAIN_SPEED]
    and al, 0xfc
    add [esi + TRAIN_X], eax
    mov edx, [PLAYER_X]
    sub edx, [esi + TRAIN_X]
    mov eax, edx
    call ABS_COORD_DELTA
    mov ebx, eax
    mov eax, edx
    call ABS_COORD_DELTA
    mov ecx, ebx
    imul ecx, eax
    mov edx, [PLAYER_Y]
    sub edx, [esi + TRACK_MIN_Y]
    mov eax, edx
    call ABS_COORD_DELTA
    mov ebx, eax
    mov eax, edx
    call ABS_COORD_DELTA
    imul eax, ebx
    add eax, ecx
    call TABLE_SQRT
    mov edx, eax
    mov ebp, eax
    mov eax, [esi + TRAIN_STOP_INDEX]
    mov ebx, edi
    shl ebx, byte 0x5
    mov eax, [ebx + eax * 4 + TRAIN_STOPS_X]
    sub eax, [esi + TRAIN_X]
    mov esi, eax
    cmp word [TRAIN_MOVEMENT_SOUND], 0x0
    jz short .update_train_speed
    cmp word [TRAIN_SOUND_SWITCH], 0x0
    jz short .update_train_speed
    mov eax, [TRAIN_CLOCK]
    sub eax, [LAST_TRAIN_SOUND]
    cmp eax, strict dword 0xc8
    jng short .update_train_speed
    cmp word [TRAIN_HAS_RIDER], 0x0
    jnz short .save_sound_time
    mov ebx, edx
    sar ebx, byte 0x6
    mov eax, 0x61
    xor edx, edx
    call PLAY_DOOR_SOUND
.save_sound_time:
    mov eax, [TRAIN_CLOCK]
    mov [LAST_TRAIN_SOUND], eax
.update_train_speed:
    mov edx, esi
    sar edx, byte 0x4
    mov eax, edi
    shl eax, byte 0x2
    test esi, esi
    jng short .check_negative_speed
    cmp esi, strict dword 0x800
    jng short .increase_speed_near_stop
    cmp dword [eax + TRAIN_SPEED], 0x80
    jnl short .check_braking_sound
    inc dword [eax + TRAIN_SPEED]
    jmp short .check_braking_sound
.increase_speed_near_stop:
    inc edx
    jmp short .store_train_speed
.check_negative_speed:
    jnl short .check_braking_sound
    cmp esi, strict dword 0xfffff800
    jnl short .decrease_speed_near_stop
    cmp dword [eax + TRAIN_SPEED], -128
    jng short .check_braking_sound
    dec dword [eax + TRAIN_SPEED]
    jmp short .check_braking_sound
.decrease_speed_near_stop:
    dec edx
.store_train_speed:
    mov [eax + TRAIN_SPEED], edx
.check_braking_sound:
    cmp word [TRAIN_SOUND_SWITCH], 0x0
    jz near .check_start_sound
    cmp esi, strict dword 0x140
    jg short .check_negative_braking_range
    cmp esi, strict dword 0x118
    jnl short .check_braking_sound_direction
.check_negative_braking_range:
    cmp esi, strict dword 0xfffffec0
    jl short .check_start_sound
    cmp esi, strict dword 0xfffffee8
    jg short .check_start_sound
.check_braking_sound_direction:
    cmp dword [PLAYER_X], 0x0
    jnl short .check_braking_other_direction
    cmp dword [edi * 4 + TRAIN_STOP_INDEX], 0x0
    jz short .play_braking_sound
.check_braking_other_direction:
    cmp dword [PLAYER_X], 0x0
    jng short .set_braking_flags
    cmp dword [edi * 4 + TRAIN_STOP_INDEX], 0x1
    jnz short .set_braking_flags
.play_braking_sound:
    mov ebx, ebp
    sar ebx, byte 0x6
    mov eax, 0x60
    xor edx, edx
    call PLAY_DOOR_SOUND
.set_braking_flags:
    mov word [TRAIN_MOVEMENT_SOUND], 0x0
    mov word [TRAIN_BRAKING], 0x1
    mov word [TRAIN_SOUND_SWITCH], 0x0
    jmp short .check_start_range
.check_start_sound:
    cmp word [TRAIN_BRAKING], 0x0
    jz near .check_station_doors
    cmp word [TRAIN_SOUND_SWITCH], 0x0
    jnz near .check_station_doors
.check_start_range:
    cmp esi, 0x2c
    jg near .check_station_doors
    cmp esi, -44
    jl short .check_station_doors
    mov eax, edi
    shl eax, byte 0x2
    cmp dword [eax + TRAIN_STOP_TIMER], 0x1ea
    jnl short .check_station_doors
    cmp dword [PLAYER_X], 0x0
    jnl short .check_start_other_direction
    cmp dword [eax + TRAIN_STOP_INDEX], 0x0
    jz short .play_start_sound
.check_start_other_direction:
    cmp dword [PLAYER_X], 0x0
    jng short .set_start_flags
    cmp dword [edi * 4 + TRAIN_STOP_INDEX], 0x1
    jnz short .set_start_flags
.play_start_sound:
    mov ebx, ebp
    sar ebx, byte 0x6
    mov eax, 0x5f
    xor edx, edx
    call PLAY_DOOR_SOUND
.set_start_flags:
    mov word [TRAIN_BRAKING], 0x0
    mov word [TRAIN_MOVEMENT_SOUND], 0x1
    mov word [TRAIN_SOUND_SWITCH], 0x1

; At a stop, toggle the train doors and advance the dwell timer.
.check_station_doors:
    mov edx, edi
    shl edx, byte 0x2
    mov eax, [edx + TRAIN_SPEED]
    sar eax, byte 0x2
    test eax, eax
    jnz near .next_train
    mov eax, esi
    call ABS_STOP_DELTA
    cmp eax, strict dword 0x800
    jnl near .next_train
    cmp dword [edx + TRAIN_STOP_TIMER], 0x960
    jnz near .check_door_close_time
    cmp dword [edx + TRAIN_STOP_INDEX], 0x0
    jnz short .use_stop_wall
    mov eax, [TRAIN_START_WALL]
    jmp short .open_station_wall
.use_stop_wall:
    mov eax, [TRAIN_STOP_WALL]
.open_station_wall:
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x0
    mov eax, [TRAIN_CLOCK]
    add eax, strict dword 0xc8
    mov [LAST_TRAIN_SOUND], eax
    mov dword [esp + 0xc], 0x1
    jmp short .check_open_door
.open_train_door:
    mov eax, edi
    shl eax, byte 0x8
    mov edx, [esp + 0xc]
    mov ax, [eax + edx * 2 + TRAIN_SECTORS]
    mov [esp + 0x10], eax
    movsx esi, ax
    mov ecx, esi
    shl ecx, byte 0x5
    cmp dword [ecx + SECTOR_TAGS], 0x11
    jnz short .next_open_door
    mov dword [ecx + SECTOR_TAGS], 0x10
    mov ebx, ebp
    sar ebx, byte 0x6
    mov eax, 0x62
    xor edx, edx
    call PLAY_DOOR_SOUND
    mov eax, esi
    call OPERATE_SECTOR
    mov dword [ecx + SECTOR_TAGS], 0x11
.next_open_door:
    inc dword [esp + 0xc]
.check_open_door:
    movsx eax, word [nosplit edi * 2 + TRAIN_SECTOR_COUNTS]
    cmp eax, [esp + 0xc]
    jg short .open_train_door
.check_door_close_time:
    mov eax, edi
    shl eax, byte 0x2
    cmp dword [eax + TRAIN_STOP_TIMER], 0x1e0
    jl near .advance_stop_timer
    movzx edx, byte [DOOR_TICK_STEP]
    mov eax, [eax + TRAIN_STOP_TIMER]
    sub eax, edx
    cmp eax, strict dword 0x1e0
    jnl near .advance_stop_timer
    mov dword [esp + 0xc], 0x1
    jmp short .check_close_door
.close_train_door:
    mov edx, edi
    shl edx, byte 0x8
    mov eax, [esp + 0xc]
    mov ax, [edx + eax * 2 + TRAIN_SECTORS]
    mov [esp + 0x10], eax
    movsx esi, ax
    mov ecx, esi
    shl ecx, byte 0x5
    cmp dword [ecx + SECTOR_TAGS], 0x11
    jnz short .next_close_door
    mov dword [ecx + SECTOR_TAGS], 0x10
    mov ebx, ebp
    sar ebx, byte 0x6
    mov eax, 0x63
    xor edx, edx
    call PLAY_DOOR_SOUND
    mov eax, esi
    call OPERATE_SECTOR
    mov dword [ecx + SECTOR_TAGS], 0x11
.next_close_door:
    inc dword [esp + 0xc]
.check_close_door:
    movsx eax, word [nosplit edi * 2 + TRAIN_SECTOR_COUNTS]
    cmp eax, [esp + 0xc]
    jg short .close_train_door
    mov eax, [TRAIN_START_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x1
    mov eax, [TRAIN_STOP_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x1
.advance_stop_timer:
    mov eax, edi
    shl eax, byte 0x2
    movzx edx, byte [DOOR_TICK_STEP]
    sub [eax + TRAIN_STOP_TIMER], edx
    cmp dword [eax + TRAIN_STOP_TIMER], 0x0
    jnl short .next_train
    mov dword [eax + TRAIN_STOP_TIMER], 0x960
    cmp dword [eax + TRAIN_SPEED], 0x0
    jnl short .check_forward_train
    dec dword [eax + TRAIN_STOP_INDEX]
    cmp dword [eax + TRAIN_STOP_INDEX], 0x0
    jnl short .check_forward_train
    mov dword [eax + TRAIN_STOP_INDEX], 0x1
.check_forward_train:
    mov eax, edi
    shl eax, byte 0x2
    cmp dword [eax + TRAIN_SPEED], 0x0
    jng short .next_train
    inc dword [eax + TRAIN_STOP_INDEX]
    mov edx, [eax + TRAIN_STOP_INDEX]
    cmp edx, [eax + TRAIN_STOP_COUNT]
    jl short .next_train
    mov edx, [eax + TRAIN_STOP_COUNT]
    sub edx, 0x2
    mov [eax + TRAIN_STOP_INDEX], edx
.next_train:
    inc edi
.check_train:
    movsx eax, word [TRAIN_COUNT]
    cmp edi, eax
    jl near .update_train
.finish_update:
    add esp, 0x20
    jmp near SECTOR_UPDATE_EPILOGUE

%if PATCHED
    db 0x8b, 0xc0  ; mov eax, eax
%endif

; Indirect branch targets for the player update.
player_update_jump_table:
%assign case_offset 0
%rep 8
    dd FIRST_PLAYER_CASE + case_offset
%assign case_offset case_offset + 12
%endrep
%assign case_offset 0x16f
%rep 8
    dd FIRST_PLAYER_CASE + case_offset
%assign case_offset case_offset + 75
%endrep
    dd FIRST_PLAYER_CASE + 0x3c4, FIRST_PLAYER_CASE + 0x414
    dd FIRST_PLAYER_CASE + 0x44f, FIRST_PLAYER_CASE + 0x459
%assign case_offset 0x49b
%rep 8
    dd FIRST_PLAYER_CASE + case_offset
%assign case_offset case_offset + 47
%endrep
    dd FIRST_PLAYER_CASE + 0x650, FIRST_PLAYER_CASE + 0x692
    dd FIRST_PLAYER_CASE + 0x6be, FIRST_PLAYER_CASE + 0x6ea
%assign case_offset 0x719
%rep 6
    dd FIRST_PLAYER_CASE + case_offset
%assign case_offset case_offset + 47
%endrep
    dd FIRST_PLAYER_CASE + 0x834
%assign case_offset 0x842
%rep 9
    dd FIRST_PLAYER_CASE + case_offset
%assign case_offset case_offset + 42
%endrep
