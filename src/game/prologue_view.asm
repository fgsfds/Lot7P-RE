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
    movsx eax, di
    mov esi, eax
    shl esi, byte 0x2
    lea edx, [eax + eax]
    cmp byte [eax + VIEW_MODE], 0x3
    jnz near .check_map_view
    mov ax, [edx + PLAYER_SECTOR]
    mov [esp + 0x2c], eax
    lea eax, [esp + 0x2c]
    push eax
    push dword [esp + esi + 0x1c]
    movsx ecx, word [esp + edx + 0x30]
    mov ebx, [esp + esi + 0x10]
    mov edx, [esp + esi + 0x28]
    mov eax, [esp + esi + 0x8]
    call DRAW_ROOMS
    call DRAW_MASKS
    movsx eax, word [LOCAL_PLAYER]
    cmp word [nosplit eax * 2 + OVERLAY_GATE], 0x0
    jg near .draw_interface
    cmp dword [esi + VIEW_PITCH], 0x12c
    jnl short .check_floor
    add dword [esi + VIEW_PITCH], 0x4
.check_floor:
    movsx edx, di
    movsx eax, word [nosplit edx * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ebx, [eax + FLOOR_Z]
    sub ebx, 0x400
    mov eax, edx
    shl eax, byte 0x2
    cmp ebx, [eax + PLAYER_Z]
    jng short .check_overlay_start
    add dword [eax + PLAYER_Z], 0x100
.check_overlay_start:
    movsx eax, di
    cmp dword [eax * 4 + VIEW_PITCH], 0xc8
    jl short .check_overlay_end
    cmp word [OVERLAY_STARTED], 0x0
    jnz short .check_overlay_end
    mov eax, [GAME_CLOCK]
    mov [OVERLAY_START], eax
    mov word [OVERLAY_STARTED], 0x1
    mov dword [OVERLAY_ELAPSED], 0x0
    jmp short .update_overlay
.check_overlay_end:
    cmp dword [OVERLAY_ELAPSED], 0x180
    jnl near .draw_interface
.update_overlay:
    mov eax, [GAME_CLOCK]
    sub eax, [OVERLAY_START]
    mov [OVERLAY_ELAPSED], eax
    mov ecx, [OVERLAY_ELAPSED]
    shl ecx, byte 0x4
    cmp dword [OVERLAY_ELAPSED], 0x80
    jnl short .check_overlay_hold
    push dword 0x262
    mov ebx, [OVERLAY_ELAPSED]
.scale_overlay:
    shl ebx, byte 0x9
    mov eax, 0xa00000
    mov edx, 0x640000
.draw_overlay:
    call DRAW_SCALED_OVERLAY
    jmp short .draw_interface
.check_overlay_hold:
    cmp dword [OVERLAY_ELAPSED], 0x100
    jnl short .fade_overlay
    push dword 0x262
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, 0x10000
    xor ecx, ecx
    jmp short .draw_overlay
.fade_overlay:
    push dword 0x262
    mov ebx, 0x180
    sub ebx, [OVERLAY_ELAPSED]
    jmp short .scale_overlay
.check_map_view:
    cmp byte [eax + VIEW_MODE], 0x2
    jnz short .draw_interface
    push dword 0x0
    mov ecx, [esp + esi + 0x14]
    movsx ebx, word [esp + edx + 0x2c]
    mov edx, [esp + esi + 0x24]
    mov eax, [esp + esi + 0x4]
    call DRAW_MAP_VIEW
.draw_interface:
    mov ax, [INTERFACE_STATE]
    cmp ax, strict word 0x4
    jc short .check_interface_one
    jna short .draw_interface_four
    cmp ax, strict word 0x8
    jz short .draw_interface_eight
    jmp short .check_screen_sequence
.check_interface_one:
    cmp ax, strict word 0x1
    jnz short .check_screen_sequence
    call DRAW_INTERFACE_ONE
    jmp short .check_screen_sequence
.draw_interface_four:
    call DRAW_INTERFACE_FOUR
    jmp short .check_screen_sequence
.draw_interface_eight:
    cmp word [INTERFACE_MODE], 0x2
    jnz short .draw_interface_menu
    call DRAW_INTERFACE_FOUR
.draw_interface_menu:
    call DRAW_INTERFACE_MENU
.check_screen_sequence:
    cmp word [TAG_81_COUNT], 0x1
    jnz short .check_other_trigger
    inc word [TAG_81_COUNT]
    call SHOW_PROLOGUE_SCREENS
    jmp short .present_frame
.check_other_trigger:
    cmp word [TAG_82_COUNT], 0x1
    jnz short .present_frame
    mov word [INTERFACE_MODE], 0x2
    mov word [INTERFACE_STATE], 0x4
    inc word [TAG_82_COUNT]
.present_frame:
    call PRESENT_FRAME
    add esp, 0x30
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
