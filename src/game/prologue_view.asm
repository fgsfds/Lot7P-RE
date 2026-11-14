bits 32

; Clamp the 8-bit fixed-point fraction and interpolate each connected player.
draw_prologue_view:
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x30
    mov edi, eax
    mov ebx, edx
    test edx, edx
    jnl short .check_fraction_max
    xor ebx, edx
    jmp short .load_first_player
.check_fraction_max:
    cmp edx, 0x100
    jng short .load_first_player
    mov ebx, 0x100
.load_first_player:
    movsx edx, word [FIRST_PLAYER]
.interpolate_player:
    cmp edx, -1
    jz near .draw_interpolated_view
    mov ecx, [edx * 4 + PLAYER_X]
    sub ecx, [edx * 4 + OLD_PLAYER_X]
    imul ecx, ebx
    sar ecx, byte 0x8
    add ecx, [edx * 4 + OLD_PLAYER_X]
    mov [esp + edx * 4], ecx
    mov ecx, [edx * 4 + PLAYER_Y]
    sub ecx, [edx * 4 + OLD_PLAYER_Y]
    imul ecx, ebx
    sar ecx, byte 0x8
    add ecx, [edx * 4 + OLD_PLAYER_Y]
    mov [esp + edx * 4 + 0x20], ecx
    mov ecx, [edx * 4 + PLAYER_Z]
    sub ecx, [edx * 4 + OLD_PLAYER_Z]
    imul ecx, ebx
    sar ecx, byte 0x8
    add ecx, [edx * 4 + OLD_PLAYER_Z]
    mov [esp + edx * 4 + 0x8], ecx
    mov ecx, [edx * 4 + VIEW_PITCH]
    sub ecx, [edx * 4 + OLD_VIEW_PITCH]
    imul ecx, ebx
    sar ecx, byte 0x8
    mov esi, [edx * 4 + OLD_VIEW_PITCH]
    add esi, ecx
    mov [esp + edx * 4 + 0x18], esi
    ; Wrap the angle difference to the shortest signed arc.
    movsx ecx, word [nosplit edx * 2 + PLAYER_ANGLE]
    movsx esi, word [nosplit edx * 2 + OLD_PLAYER_ANGLE]
    add ecx, 0x400
    sub ecx, esi
    and ecx, 0x7ff
    sub ecx, 0x400
    imul ecx, ebx
    sar ecx, byte 0x8
    add esi, ecx
    mov [esp + edx * 2 + 0x28], si
    mov ecx, [edx * 4 + MAP_ZOOM]
    sub ecx, [edx * 4 + OLD_MAP_ZOOM]
    imul ecx, ebx
    sar ecx, byte 0x8
    add ecx, [edx * 4 + OLD_MAP_ZOOM]
    mov [esp + edx * 4 + 0x10], ecx
    movsx edx, word [nosplit edx * 2 + NEXT_PLAYER]
    jmp near .interpolate_player
.draw_interpolated_view:
