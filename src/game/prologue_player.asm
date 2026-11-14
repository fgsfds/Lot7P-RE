bits 32

; Apply horizontal input, collision, turning and view pitch.
update_prologue_player:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x24
    mov esi, eax
    mov dword [esp + 0x20], 0x0
    cwde
    lea ecx, [eax + eax]
    cmp byte [eax + FORCED_FORWARD], 0x0
    jz short .check_input
    movzx edx, byte [TICK_STEP]
    lea ebx, [edx + edx]
    add edx, ebx
    movsx ebp, word [ecx + PLAYER_ANGLE]
    lea ebx, [ebp + 0xa00]
    and ebx, 0x7ff
    movsx ebx, word [nosplit ebx * 2 + SINE_TABLE]
    mov [esp + 0x4], ebx
    movsx ebx, byte [eax + FORCED_FORWARD]
    imul ebx, edx
    mov edi, [esp + 0x4]
    imul edi, ebx
    sar edi, byte 0x4
    lea edx, [ebp + 0x800]
    and edx, 0x7ff
    movsx edx, word [nosplit edx * 2 + SINE_TABLE]
    imul ebx, edx
    sar ebx, byte 0x4
    mov dl, [eax + FORCED_FORWARD]
    mov [eax + FORWARD_INPUT], dl
    push dword 0x0
    push dword 0x400
    push dword 0x400
    push dword 0x80
    push ebx
    push edi
    jmp near .clip_movement

; Resolve forward and strafe input into a world-space vector.
.check_input:
    movsx edx, byte [eax + FORWARD_INPUT]
    movsx eax, byte [eax + STRAFE_INPUT]
    or eax, edx
    jz near .read_sector_heights
    mov ax, [ecx + INPUT_FLAGS]
    xor al, al
    and ah, 0x1
    test ax, ax
    setg al
    movzx ecx, al
    movzx eax, byte [TICK_STEP]
    lea edx, [eax + eax]
    add edx, eax
    shl edx, cl
    xor edi, edi
    xor ebx, ebx
    movsx eax, si
    cmp byte [eax + FORWARD_INPUT], 0x0
    jz short .check_strafe
    movsx ecx, word [nosplit eax * 2 + PLAYER_ANGLE]
    lea ebx, [ecx + 0xa00]
    and ebx, 0x7ff
    movsx edi, word [nosplit ebx * 2 + SINE_TABLE]
    movsx ebx, byte [eax + FORWARD_INPUT]
    imul ebx, edx
    imul edi, ebx
    sar edi, byte 0x4
    lea eax, [ecx + 0x800]
    and eax, 0x7ff
    movsx eax, word [nosplit eax * 2 + SINE_TABLE]
    imul ebx, eax
    sar ebx, byte 0x4
.check_strafe:
    movsx eax, si
    cmp byte [eax + STRAFE_INPUT], 0x0
    jz short .push_movement
    movsx ecx, word [nosplit eax * 2 + PLAYER_ANGLE]
    mov [esp + 0x4], ecx
    add ecx, 0x800
    and ecx, 0x7ff
    movsx ecx, word [nosplit ecx * 2 + SINE_TABLE]
    movsx eax, byte [eax + STRAFE_INPUT]
    imul edx, eax
    imul ecx, edx
    sar ecx, byte 0x4
    add edi, ecx
    mov eax, [esp + 0x4]
    add eax, 0x600
    and eax, 0x7ff
    movsx eax, word [nosplit eax * 2 + SINE_TABLE]
    imul eax, edx
    sar eax, byte 0x4
    add ebx, eax
.push_movement:
    push dword 0x0
    push dword 0x400
    push dword 0x400
    push dword 0x80
    push ebx
    push edi
    movsx eax, si
    lea ecx, [eax + eax]
.clip_movement:
    add ecx, PLAYER_SECTOR
    shl eax, byte 0x2
    mov ebx, PLAYER_Z
    add ebx, eax
    mov edx, PLAYER_Y
    add edx, eax
    add eax, PLAYER_X
    call CLIP_MOVE

; Read the resulting sector heights and apply the turn input.
.read_sector_heights:
    movsx ebx, si
    lea eax, [ebx + ebx]
    movsx edx, word [eax + PLAYER_SECTOR]
    shl edx, byte 0x5
    mov ecx, [edx + SECTORS + 20]
    mov [esp + 0x14], ecx
    mov edx, [edx + SECTORS + 8]
    mov [esp + 0xc], edx
    cmp word [esp + 0x20], 0x0
    jnz short .adjust_view_pitch
    test byte [eax + INPUT_FLAGS + 1], 0x2
    jnz short .adjust_view_pitch
    cmp byte [ebx + TURN_INPUT], 0x0
    jz short .adjust_view_pitch
    movzx edx, byte [TICK_STEP]
    mov ax, [eax + INPUT_FLAGS]
    xor al, al
    and ah, 0x1
    test ax, ax
    jng short .apply_turn
    mov eax, edx
    sar eax, 1
    add edx, eax
.apply_turn:
    movsx ebx, si
    mov eax, ebx
    movsx ebx, byte [ebx + TURN_INPUT]
    imul ebx, edx
    sar ebx, byte 0x4
    movsx edx, word [nosplit eax * 2 + PLAYER_ANGLE]
    add edx, ebx
    mov [nosplit eax * 2 + PLAYER_ANGLE], dx
    add dh, 0x8
    and dh, 0x7
    mov [nosplit eax * 2 + PLAYER_ANGLE], dx

; Adjust pitch or ease it back to the centered value of 100.
.adjust_view_pitch:
    movsx edx, si
    lea eax, [edx + edx]
    test byte [eax + INPUT_FLAGS], 0x8
    jnz short .check_look_up
    test byte [eax + INPUT_FLAGS], 0x4
    jnz short .check_look_up
    mov eax, edx
    shl eax, byte 0x2
    cmp dword [eax + VIEW_PITCH], 0x64
    jz short .check_look_up
    jng short .raise_to_center
    sub dword [eax + VIEW_PITCH], 0x2
    jmp short .after_pitch
.raise_to_center:
    add dword [eax + VIEW_PITCH], 0x2
    jmp short .after_pitch
.check_look_up:
    movsx edx, si
    mov ax, [nosplit edx * 2 + INPUT_FLAGS]
    xor ah, ah
    and al, 0x8
    test ax, ax
    jng short .check_look_down
    mov eax, edx
    shl eax, byte 0x2
    cmp dword [eax + VIEW_PITCH], 0x0
    jng short .check_look_down
    sub dword [eax + VIEW_PITCH], 0x4
    jmp short .after_pitch
.check_look_down:
    movsx edx, si
    mov ax, [nosplit edx * 2 + INPUT_FLAGS]
    xor ah, ah
    and al, 0x4
    test ax, ax
    jng short .after_pitch
    mov eax, edx
    shl eax, byte 0x2
    cmp dword [eax + VIEW_PITCH], 0xc8
    jnl short .after_pitch
    add dword [eax + VIEW_PITCH], 0x4

; Compute the desired height from sector geometry and vertical input.
.after_pitch:
    mov edi, [esp + 0x14]
    sub edi, 0x2000
    movsx ebx, si
    lea edx, [ebx + ebx]
    movsx eax, word [edx + PLAYER_SECTOR]
    shl eax, byte 0x5
    cmp dword [eax + SECTORS + 28], 0x4
    jnz short .check_headroom
    mov edi, [esp + 0x14]
    sub edi, 0x800
    mov eax, ebx
    shl eax, byte 0x2
    mov ebx, [esp + 0x14]
    sub ebx, 0xa00
    cmp ebx, [eax + PLAYER_Z]
    jg short .check_headroom
    push dword 0x0
    push dword 0x400
    push dword 0x400
    push dword 0x80
    movzx ebx, byte [TICK_STEP]
    shl ebx, byte 0xe
    neg ebx
    push ebx
    push ebx
    mov ecx, PLAYER_SECTOR
    add ecx, edx
    mov ebx, PLAYER_Z
    add ebx, eax
    mov edx, PLAYER_Y
    add edx, eax
    add eax, PLAYER_X
    call CLIP_MOVE
.check_headroom:
    mov eax, [esp + 0xc]
    add eax, 0x1000
    cmp edi, eax
    jnl short .check_up_input
    mov edi, [esp + 0x14]
    add edi, [esp + 0xc]
    sar edi, 1
.check_up_input:
    movsx eax, si
    add eax, eax
    mov dx, [eax + INPUT_FLAGS]
    xor dh, dh
    and dl, 0x1
    test dx, dx
    jng short .check_down_input
    mov ax, [eax + INPUT_FLAGS]
    xor al, al
    and ah, 0x1
    sub edi, 0x1000
    test ax, ax
    jng short .check_down_input
    sub edi, 0x1800
.check_down_input:
    movsx eax, si
    add eax, eax
    mov dx, [eax + INPUT_FLAGS]
    xor dh, dh
    and dl, 0x2
    test dx, dx
    jng short .check_height_tile
    mov ax, [eax + INPUT_FLAGS]
    xor al, al
    and ah, 0x1
    add edi, 0xc00
    test ax, ax
    jng short .check_height_tile
    add edi, 0xc00

; A flagged sector samples a 64 by 64 tile to offset the target height.
.check_height_tile:
    movsx eax, si
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov dl, [eax + SECTORS + 16]
    and dl, 0x2
    test dl, dl
    jna short .apply_target_height
    movsx edx, word [eax + SECTORS + 26]
    cmp dword [edx * 4 + HEIGHT_TILE_CACHE], -1
    jnz short .sample_height_tile
    mov eax, edx
    call LOAD_HEIGHT_TILE
.sample_height_tile:
    movsx ebx, si
    movsx eax, word [nosplit ebx * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    movsx edx, word [eax + SECTORS + 26]
    mov eax, ebx
    mov ebx, [ebx * 4 + PLAYER_X]
    sar ebx, byte 0x4
    and ebx, 0x3f
    shl ebx, byte 0x6
    mov edx, [edx * 4 + HEIGHT_TILE_CACHE]
    add edx, ebx
    mov eax, [eax * 4 + PLAYER_Y]
    sar eax, byte 0x4
    and eax, 0x3f
    movzx eax, byte [edx + eax]
    shl eax, byte 0x8
    sub edi, eax

; Apply vertical velocity and clamp to the saved floor and ceiling.
.apply_target_height:
    movsx eax, si
    shl eax, byte 0x2
    cmp edi, [eax + PLAYER_Z]
    jz near .after_vertical_movement
    cmp byte [VERTICAL_SMOOTHING], 0x0
    jz near .set_direct_height
    cmp edi, [eax + PLAYER_Z]
    jng short .check_upward_motion
    movzx edx, byte [TICK_STEP]
    shl edx, byte 0x6
    add [eax + PLAYER_Z_VELOCITY], edx
.check_upward_motion:
    movsx eax, si
    shl eax, byte 0x2
    cmp edi, [eax + PLAYER_Z]
    jnl short .integrate_velocity
    sub edi, [eax + PLAYER_Z]
    movzx edx, byte [TICK_STEP]
    imul edx, edi
    sar edx, byte 0x5
    mov [eax + PLAYER_Z_VELOCITY], edx
.integrate_velocity:
    movsx eax, si
    shl eax, byte 0x2
    mov edx, [eax + PLAYER_Z_VELOCITY]
    add [eax + PLAYER_Z], edx
    mov edx, [esp + 0x14]
    sub edx, 0x400
    cmp edx, [eax + PLAYER_Z]
    jnl short .clamp_to_ceiling
    mov [eax + PLAYER_Z], edx
    mov dword [eax + PLAYER_Z_VELOCITY], 0x0
.clamp_to_ceiling:
    movsx eax, si
    shl eax, byte 0x2
    mov edx, [esp + 0xc]
    add edx, 0x400
    cmp edx, [eax + PLAYER_Z]
    jng short .after_vertical_movement
    mov [eax + PLAYER_Z], edx
    mov dword [eax + PLAYER_Z_VELOCITY], 0x0
    jmp short .after_vertical_movement
.set_direct_height:
    mov [eax + PLAYER_Z], edi

; Resize the map view or the local 3D viewport according to the view mode.
.after_vertical_movement:
    movsx eax, si
    lea edi, [eax + eax]
    cmp byte [eax + VIEW_MODE], 0x2
    jnz short .check_shrink_view
    mov dx, [edi + INPUT_FLAGS]
    xor dh, dh
    and dl, 0x20
    test dx, dx
    jng short .check_map_zoom_in
    shl eax, byte 0x2
    cmp dword [eax + MAP_ZOOM], 0x30
    jng short .check_map_zoom_in
    mov edx, [eax + MAP_ZOOM]
    sar edx, byte 0x4
    sub [eax + MAP_ZOOM], edx
.check_map_zoom_in:
    movsx edx, si
    mov ax, [nosplit edx * 2 + INPUT_FLAGS]
    xor ah, ah
    and al, 0x10
    test ax, ax
    jng near .after_view_size
    mov eax, edx
    shl eax, byte 0x2
    cmp dword [eax + MAP_ZOOM], 0x1000
    jnl near .after_view_size
    mov edx, [eax + MAP_ZOOM]
    sar edx, byte 0x4
    add [eax + MAP_ZOOM], edx
    jmp near .after_view_size
.check_shrink_view:
    mov ax, [edi + INPUT_FLAGS]
    xor ah, ah
    and al, 0x20
    test ax, ax
    jng near .check_grow_view
    cmp word [edi + VIEW_WIDTH], 0x40
    jng near .check_grow_view
    sub word [edi + VIEW_WIDTH], 0x8
    cmp si, [LOCAL_PLAYER]
    jnz near .check_grow_view
    movsx edx, word [edi + VIEW_WIDTH]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov [esp + 0x18], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov [esp + 0x1c], ebx
    add eax, ebx
    dec eax
    mov [esp + 0x10], eax
    mov eax, ebp
    mov edx, ebx
    mov ebx, [esp + 0x18]
    mov ecx, [esp + 0x10]
    call SET_VIEWPORT

; Redraw the four strips exposed when the viewport shrinks.
    movsx edx, word [edi + VIEW_WIDTH]
    add edx, 0x8
    mov eax, edx
    sar eax, 1
    mov ecx, 0xa0
    sub ecx, eax
    lea eax, [edx + ebp - 0x1]
    mov [esp], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    mov edi, eax
    sar edi, 1
    mov edx, 0x64
    sub edx, edi
    mov edi, edx
    add eax, [esp + 0x1c]
    dec eax
    mov [esp + 0x8], eax
    push eax
    lea eax, [ebp - 0x1]
    push eax
    push edx
    push ecx
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_VIEW_BORDER
    push dword [esp + 0x8]
    push dword [esp + 0x4]
    push edi
    mov eax, [esp + 0x24]
    inc eax
    push eax
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_VIEW_BORDER
    mov eax, [esp + 0x1c]
    dec eax
    push eax
    push dword [esp + 0x1c]
    push edi
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_VIEW_BORDER
    push dword [esp + 0x8]
    push dword [esp + 0x1c]
    mov eax, [esp + 0x18]
    inc eax
    push eax
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_VIEW_BORDER
.check_grow_view:
    movsx eax, si
    add eax, eax
    mov dx, [eax + INPUT_FLAGS]
    xor dh, dh
    and dl, 0x10
    test dx, dx
    jng near .after_view_size
    cmp word [eax + VIEW_WIDTH], 0x140
    jg near .after_view_size
    add word [eax + VIEW_WIDTH], 0x8
    cmp si, [LOCAL_PLAYER]
    jnz near .after_view_size
    cmp word [eax + VIEW_WIDTH], 0x140
    jng short .measure_grown_view
    xor ebp, ebp
    mov [esp + 0x1c], ebp
    mov dword [esp + 0x18], 0x13f
    mov dword [esp + 0x10], 0xc7
    jmp short .set_grown_view
.measure_grown_view:
    movsx edx, word [eax + VIEW_WIDTH]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov [esp + 0x18], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov [esp + 0x1c], ebx
    add eax, ebx
    dec eax
    mov [esp + 0x10], eax
.set_grown_view:
    mov eax, ebp
    mov edx, [esp + 0x1c]
    mov ebx, [esp + 0x18]
    mov ecx, [esp + 0x10]
    call SET_VIEWPORT

; Update the player sprite and play the warning sound for invalid geometry.
.after_view_size:
    movsx ebp, si
    mov edi, ebp
    shl edi, byte 0x2
    mov ecx, [edi + PLAYER_Z]
    add ecx, 0x2000
    mov ebx, [edi + PLAYER_Y]
    mov edx, [edi + PLAYER_X]
    add ebp, ebp
    movsx eax, word [ebp + PLAYER_SPRITE]
    call POSITION_SPRITE
    movsx edx, word [ebp + PLAYER_SPRITE]
    mov eax, edx
    shl eax, byte 0x2
    add eax, edx
    mov dx, [ebp + PLAYER_ANGLE]
    mov [eax * 8 + SPRITE_ANGLE], dx
    cmp word [ebp + PLAYER_SECTOR], 0x0
    jl short .invalid_player_sector
    mov ax, [ebp + PLAYER_SECTOR]
    cmp ax, [SECTOR_COUNT]
    jl short .check_sector_clearance
.invalid_player_sector:
    movsx eax, si
    mov edx, [eax * 4 + PLAYER_Y]
    mov eax, [eax * 4 + PLAYER_X]
    jmp short .play_clearance_warning
.check_sector_clearance:
    mov eax, [esp + 0xc]
    add eax, 0x800
    cmp eax, [esp + 0x14]
    jng short .after_sprite_update
    mov edx, [edi + PLAYER_Y]
    mov eax, [edi + PLAYER_X]
.play_clearance_warning:
    call SOUND_SOURCE
    mov edx, eax
    mov eax, OUCH_SOUND
    call PLAY_NAMED_SOUND

; Search for tagged geometry in front of the player when use is held.
.after_sprite_update:
    movsx edx, si
    lea eax, [edx + edx]
    mov bx, [eax + INPUT_FLAGS]
    xor bl, bl
    and bh, 0x4
    test bx, bx
    jng near .release_use
    push dword 0x400
    push dword NEAR_TAG_DISTANCE
    push dword NEAR_TAG_SPRITE
    push dword NEAR_TAG_WALL
    push dword NEAR_TAG_SECTOR
    movsx ebx, word [eax + PLAYER_ANGLE]
    push ebx
    movsx ecx, word [eax + PLAYER_SECTOR]
    mov eax, edx
    mov ebx, [edx * 4 + PLAYER_Z]
    mov edx, [edx * 4 + PLAYER_Y]
    mov eax, [eax * 4 + PLAYER_X]
    call FIND_NEAR_TAG

; Tagged water walls change tile and repeat their sound on a timer.
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    cmp dword [eax + WALL_TAGS], 0x7
    jnz near .check_control_wall
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    cmp word [eax + WALL_OVERPIC], 0x36
    jnz short .check_primary_water_tile
    movsx eax, si
    mov edx, [eax * 4 + PLAYER_Y]
    movsx eax, si
    mov eax, [eax * 4 + PLAYER_X]
    call SOUND_SOURCE
    mov edx, eax
    mov eax, WATER_SOUND
    call PLAY_NAMED_SOUND
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_OVERPIC], 0x35
    jmp short .remember_water_wall
.check_primary_water_tile:
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    cmp word [eax + WALL_PIC], 0x36
    jnz short .check_water_wall
    movsx eax, si
    mov edx, [eax * 4 + PLAYER_Y]
    movsx eax, si
    mov eax, [eax * 4 + PLAYER_X]
    call SOUND_SOURCE
    mov edx, eax
    mov eax, WATER_SOUND
    call PLAY_NAMED_SOUND
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x35
.remember_water_wall:
    movsx eax, si
    mov dx, [NEAR_TAG_WALL]
    mov [nosplit eax * 2 + PLAYER_WATER_WALL], dx
.check_water_wall:
    movsx eax, si
    add eax, eax
    cmp word [eax + PLAYER_WATER_WALL], 0x0
    jl near .operate_nearby_geometry
    movzx dx, byte [TICK_STEP]
    sub [eax + WATER_SOUND_TIMER], dx
.repeat_water_sound:
    movsx edx, si
    lea eax, [edx + edx]
    cmp word [eax + WATER_SOUND_TIMER], 0x0
    jnl near .operate_nearby_geometry
    mov ebx, [edx * 4 + PLAYER_Y]
    mov edx, [edx * 4 + PLAYER_X]
    add word [eax + WATER_SOUND_TIMER], 0x78
    mov eax, edx
    mov edx, ebx
    call SOUND_SOURCE
    mov edx, eax
    mov eax, WATER_SOUND
    call PLAY_NAMED_SOUND
    jmp short .repeat_water_sound

; Control walls update the current selection or start a timed effect.
.check_control_wall:
    cmp dword [eax + WALL_TAGS], 0x65
    jnz near .check_other_wall_tags
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov ax, [eax + WALL_PIC]
    cmp ax, 0x325
    jc near .dispatch_saved_tile
    cmp ax, 0x327
    jna near .check_timed_control
    cmp ax, 0x33e
    jc near .dispatch_saved_tile
    cmp ax, 0x345
    ja near .dispatch_saved_tile
    cmp dword [ACTIVE_CONTROL_WALL], 0x0
    jz short .activate_control_wall
    mov eax, [ACTIVE_CONTROL_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_SHADE], 0x0
    mov eax, [ACTIVE_CONTROL_WALL]
    shl eax, byte 0x5
    mov dx, [SAVED_CONTROL_TILE]
    mov [eax + WALL_PIC], dx
.activate_control_wall:
    movsx edx, word [NEAR_TAG_WALL]
    mov eax, edx
    shl eax, byte 0x5
    mov byte [eax + WALL_SHADE], 0xf6
    mov [ACTIVE_CONTROL_WALL], edx
    movsx edx, word [eax + WALL_PIC]
    mov [SAVED_CONTROL_TILE], edx
    mov edx, [CONTROL_LINK_WALL]
    shl edx, byte 0x5
    add word [eax + WALL_PIC], 0x2c6
    mov byte [edx + WALL_STATUS], 0x0
    mov eax, [CONTROL_OTHER_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x0
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    jmp short .play_control_sound
.check_timed_control:
    cmp word [TIMED_CONTROL_ACTIVE], 0x0
    jnz short .dispatch_saved_tile
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_SHADE], 0xf6
    movsx eax, word [NEAR_TAG_WALL]
    mov [TIMED_CONTROL_WALL], eax
    mov word [TIMED_CONTROL_ACTIVE], 0x1
    mov eax, [GAME_CLOCK]
    mov [TIMED_CONTROL_START], eax
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x29
.play_control_sound:
    call PLAY_EFFECT
.dispatch_saved_tile:
    mov eax, [SAVED_CONTROL_TILE]
    sub eax, 0x33e
    cmp eax, 0x7
    ja short .check_control_command
    jmp dword near [cs:eax * 4 + PLAYER_DISPATCH]
    mov dword [CONTROL_SELECTION], 0x11
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x12
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x13
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x14
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x15
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x16
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x17
    jmp short .check_control_command
    mov dword [CONTROL_SELECTION], 0x18
.check_control_command:
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov ax, [eax + WALL_PIC]
    cmp ax, 0x326
    jc short .check_command_one
    jna short .command_two
    cmp ax, 0x327
    jz short .command_three
    jmp near .operate_nearby_geometry
.check_command_one:
    cmp ax, 0x325
    jnz near .operate_nearby_geometry
    mov dword [CONTROL_COMMAND], 0x1
    jmp near .operate_nearby_geometry
.command_two:
    mov dword [CONTROL_COMMAND], 0x2
    jmp near .operate_nearby_geometry
.command_three:
    mov dword [CONTROL_COMMAND], 0x3
.operate_nearby_geometry:
    movsx eax, si
    cmp byte [eax + USE_LATCH], 0x0
    jnz near .after_use
    cmp word [NEAR_TAG_SECTOR], 0x0
    jl short .check_nearby_wall
    movsx edx, word [NEAR_TAG_SECTOR]
    mov eax, edx
    shl eax, byte 0x5
    test word [eax + SECTOR_HIGH_TAG], 0xffff
    jnz short .latch_use
    mov eax, edx
    call OPERATE_SECTOR
.latch_use:
    movsx eax, si
    mov byte [eax + USE_LATCH], 0x1
.check_nearby_wall:
    cmp word [NEAR_TAG_WALL], 0x0
    jl near .after_use
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov eax, [eax + WALL_TAGS]
    and eax, 0xffff
    cmp eax, 0x2
    jnz near .after_use
    xor edx, edx
    jmp near .check_linked_sector

; Tag 102 steps through the control tiles and selects the associated resource.
.check_other_wall_tags:
    cmp dword [eax + WALL_TAGS], 0x66
    jnz near .check_next_wall_tag
    cmp dword [PANEL_ACTIVE], 0x0
    jz near .dispatch_inactive_panel
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov ax, [eax + WALL_PIC]
    db 0x81, 0xe8
    dd 0x32a  ; sub eax, 0x32a
    cmp ax, strict word 0x9
    ja near .operate_nearby_geometry
    movzx eax, ax
    jmp dword near [cs:eax * 4 + PLAYER_DISPATCH + 0x20]
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32b
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x1
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x5e
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32c
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x2
.select_resource_2:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x5f
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32d
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x3
.select_resource_3:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x60
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32e
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x4
.select_resource_4:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x61
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32f
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x5
.select_resource_5:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x62
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x330
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x6
.select_resource_6:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x63
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x331
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x7
.select_resource_7:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x16
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x332
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x8
.select_resource_8:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x15
    jmp short .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x333
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x9
.select_resource_9:
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    xor ebx, ebx
    xor edx, edx
    mov eax, 0x25
.play_panel_sound:
    call PLAY_EFFECT
    jmp near .operate_nearby_geometry
    mov dword [PANEL_ACTIVE], 0x0
    jmp near .operate_nearby_geometry
.dispatch_inactive_panel:
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov ax, [eax + WALL_PIC]
    db 0x81, 0xe8
    dd 0x32a  ; sub eax, 0x32a
    cmp ax, strict word 0x9
    ja near .operate_nearby_geometry
    movzx eax, ax
    jmp dword near [cs:eax * 4 + PLAYER_DISPATCH + 0x48]
    mov dword [PANEL_ACTIVE], 0x1
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32a
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x0
    mov eax, [PANEL_RESOURCES]
    call SELECT_PANEL_RESOURCE
    mov eax, 0x5e
    xor edx, edx
    xor ebx, ebx
    jmp near .play_panel_sound
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32b
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x1
    jmp near .select_resource_2
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32c
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x2
    jmp near .select_resource_3
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32d
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x3
    jmp near .select_resource_4
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32e
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x4
    jmp near .select_resource_5
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x32f
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x5
    jmp near .select_resource_6
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x330
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x6
    jmp near .select_resource_7
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x331
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x7
    jmp near .select_resource_8
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x332
    cmp word [PANEL_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [PANEL_RESOURCE_INDEX], 0x8
    jmp near .select_resource_9

; Tag 103 changes the wall tile and selects the corresponding resource.
.check_next_wall_tag:
    cmp dword [eax + WALL_TAGS], 0x67
    jnz near .operate_nearby_geometry
    cmp word [SELECTOR_ACTIVE], 0x0
    jz near .dispatch_inactive_selector
    mov ax, [eax + WALL_PIC]
    db 0x81, 0xe8
    dd 0x334  ; sub eax, 0x334
    cmp ax, strict word 0x9
    ja near .operate_nearby_geometry
    movzx eax, ax
    jmp dword near [cs:eax * 4 + PLAYER_DISPATCH + 0x70]
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x335
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x1
.load_selected_resource:
    movsx eax, word [SELECTOR_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
.apply_selected_resource:
    call APPLY_SELECTOR_RESOURCE
    jmp near .operate_nearby_geometry
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x336
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x2
    jmp short .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x337
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x3
    jmp short .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x338
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x4
    jmp near .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x339
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x5
    jmp near .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x33a
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x6
    jmp near .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x33b
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x7
    jmp near .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x33c
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x8
    jmp near .load_selected_resource
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_PIC], 0x33d
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x9
    jmp near .load_selected_resource
    mov word [SELECTOR_ACTIVE], 0x0
    jmp near .operate_nearby_geometry
.dispatch_inactive_selector:
    mov dx, [eax + WALL_PIC]
    sub edx, 0x334
    cmp dx, 0x9
    ja near .operate_nearby_geometry
    movzx edx, dx
    jmp dword near [cs:edx * 4 + PLAYER_DISPATCH + 0x98]
    mov word [SELECTOR_ACTIVE], 0x1
    jmp near .operate_nearby_geometry
    mov word [eax + WALL_PIC], 0x334
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x0
    mov eax, [PANEL_RESOURCES]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x335
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x1
    mov eax, [PANEL_RESOURCES + 4]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x336
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x2
    mov eax, [PANEL_RESOURCES + 8]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x337
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x3
    mov eax, [PANEL_RESOURCES + 12]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x338
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x4
    mov eax, [PANEL_RESOURCES + 16]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x339
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x5
    mov eax, [PANEL_RESOURCES + 20]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x33a
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x6
    mov eax, [PANEL_RESOURCES + 24]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x33b
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x7
    mov eax, [PANEL_RESOURCES + 28]
    jmp near .apply_selected_resource
    mov word [eax + WALL_PIC], 0x33c
    cmp word [SELECTOR_RESOURCE_ENABLED], 0x0
    jz near .operate_nearby_geometry
    mov word [SELECTOR_RESOURCE_INDEX], 0x8
    mov eax, [PANEL_RESOURCES + 32]
    jmp near .apply_selected_resource

; Operate sectors with the same high tag, then update the wall overlay.
.test_linked_sector:
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov ebx, [eax + WALL_TAGS]
    or bx, -1
    mov eax, edx
    shl eax, byte 0x5
    mov edi, [eax + SECTORS + 28]
    or di, -1
    cmp edi, ebx
    jnz short .next_linked_sector
    mov eax, [eax + SECTORS + 28]
    and eax, 0xffff
    cmp eax, 0x1
    jz short .next_linked_sector
    movsx eax, dx
    call OPERATE_SECTOR
.next_linked_sector:
    inc edx
.check_linked_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edx, eax
    jl short .test_linked_sector
    movsx edx, word [TRIGGER_SPRITE_HEAD]
.walk_status_sprites:
    cmp edx, -1
    jz short .update_switch_tile
    movsx edx, word [nosplit edx * 2 + NEXT_STATUS_SPRITE]
    jmp short .walk_status_sprites
.update_switch_tile:
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    movsx edx, word [eax + WALL_OVERPIC]
    cmp edx, 0x3b
    jnz short .check_overlay_55
    mov word [eax + WALL_OVERPIC], 0x37
    mov dword [eax + WALL_TAGS], 0x0
.check_overlay_55:
    cmp edx, 0x37
    jnz short .check_overlay_5
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_OVERPIC], 0x3b
    mov dword [eax + WALL_TAGS], 0x0
.check_overlay_5:
    cmp edx, 0x5
    jnz short .check_overlay_9
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_OVERPIC], 0x9
.check_overlay_9:
    cmp edx, 0x9
    jnz short .latch_wall_use
    movsx eax, word [NEAR_TAG_WALL]
    shl eax, byte 0x5
    mov word [eax + WALL_OVERPIC], 0x5
.latch_wall_use:
    movsx eax, si
    mov byte [eax + USE_LATCH], 0x1
    jmp short .after_use
.release_use:
    mov [edx + USE_LATCH], bl

; Toggle map display once per press and update the movement bob.
.after_use:
    movsx eax, si
    mov dx, [nosplit eax * 2 + INPUT_FLAGS]
    xor dl, dl
    and dh, 0x10
    test dx, dx
    jng short .release_view_toggle
    cmp byte [eax + VIEW_TOGGLE_LATCH], 0x0
    jnz short .check_movement_bob
    cmp byte [eax + VIEW_MODE], 0x3
    jnz short .show_other_view
    mov byte [eax + VIEW_MODE], 0x2
    cmp si, [LOCAL_PLAYER]
    jnz short .latch_view_toggle
    call PREPARE_MAP_VIEW
    jmp short .latch_view_toggle
.show_other_view:
    mov byte [eax + VIEW_MODE], 0x3
    cmp si, [LOCAL_PLAYER]
    jnz short .latch_view_toggle
    call PREPARE_OTHER_VIEW
.latch_view_toggle:
    movsx eax, si
    mov byte [eax + VIEW_TOGGLE_LATCH], 0x1
    jmp short .check_movement_bob
.release_view_toggle:
    mov [eax + VIEW_TOGGLE_LATCH], dl
.check_movement_bob:
    cmp word [BOB_PENDING], 0x0
    jnz short .advance_bob
    movsx eax, si
    cmp byte [eax + FORWARD_INPUT], 0x7b
    jnl short .advance_bob
    movsx edx, byte [eax + FORWARD_INPUT]
    cmp edx, -123
    jg near .reset_movement_bob
.advance_bob:
    movsx edx, si
    cmp byte [edx + MOVEMENT_TICKS], 0x4
    jc near .count_moving_tick
    lea eax, [edx + edx]
    mov bx, [eax + BOB_PHASE]
    inc ebx
    xor bh, bh
    and bl, 0xf
    mov [eax + BOB_PHASE], bx
    cmp word [eax + BOB_OFFSET_LOCK], 0x0
    jnz short .apply_bob_pitch
    movsx eax, bx
    mov ebx, 0x8
    sub ebx, eax
    mov eax, ebx
    call ABS_BOB_DELTA
    mov ebx, 0x8
    sub ebx, eax
    add ebx, ebx
    mov [edx * 4 + BOB_OFFSET_Y], ebx
    mov [edx * 4 + BOB_OFFSET_X], ebx
.apply_bob_pitch:
    movsx eax, si
    mov edx, eax
    movsx eax, word [nosplit eax * 2 + BOB_PHASE]
    mov ebx, 0x8
    sub ebx, eax
    mov eax, ebx
    call ABS_BOB_DELTA
    mov ebx, 0x8
    sub ebx, eax
    lea eax, [ebx + ebx]
    add eax, [edx * 4 + NEUTRAL_VIEW_PITCH]
    mov [edx * 4 + VIEW_PITCH], eax
.count_moving_tick:
    movsx eax, si
    mov word [BOB_PENDING], 0x0
    inc byte [eax + MOVEMENT_TICKS]
    jmp short .check_train_sound
.reset_movement_bob:
    mov byte [eax + MOVEMENT_TICKS], 0x0
    mov word [nosplit eax * 2 + BOB_PHASE], 0x0
    shl eax, byte 0x2
    mov edx, [eax + VIEW_PITCH]
    cmp edx, [eax + NEUTRAL_VIEW_PITCH]
    jnl short .lower_bob_pitch
    inc dword [eax + VIEW_PITCH]
    jmp short .check_train_sound
.lower_bob_pitch:
    jng short .check_train_sound
    dec dword [eax + VIEW_PITCH]

; Rate-limit the train sound before restoring the player-update frame.
.check_train_sound:
    cmp word [TRAIN_SOUND_INHIBIT], 0x0
    jnz short .finish_player_update
    cmp word [TRAIN_HAS_RIDER], 0x0
    jnz short .finish_player_update
    cmp dword [TRAIN_STATE], 0x0
    jz short .finish_player_update
    movsx ebx, si
    shl ebx, byte 0x2
    mov eax, [GAME_CLOCK]
    sub eax, [ebx + LAST_PLAYER_TRAIN_SOUND]
    cmp eax, 0x12c
    jng short .finish_player_update
    mov edx, [PLAYER_TRAIN_SOUND_SOURCE]
    mov eax, 0x5d
    call PLAY_PLAYER_TRAIN_SOUND
    mov eax, [GAME_CLOCK]
    mov [ebx + LAST_PLAYER_TRAIN_SOUND], eax
.finish_player_update:
    add esp, 0x24
    jmp near PLAYER_UPDATE_EPILOGUE
