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
.after_vertical_movement:
