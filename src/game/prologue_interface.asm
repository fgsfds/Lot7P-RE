bits 32

; Draw the interface frame and, when requested, the three selected tiles.
draw_control_frame:
    push esi
    push edi
    push ebp
    sub esp, 0x4
    mov edi, eax
    mov esi, edx
    mov ebp, ebx
    mov [esp], ecx
    push dword 0x2
    add eax, 0x58
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x86]
    mov edx, esi
    mov ebx, 0x265
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x9d]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0xcb]
    mov edx, esi
    mov ebx, 0x266
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0xe2]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x110]
    mov edx, esi
    mov ebx, 0x267
    xor ecx, ecx
    call DRAW_TILE
    cmp dword [esp + 0x18], 0x0
    jz near FRAME_EPILOGUE
    push dword 0x2
    lea ebx, [ebp + 0x267]
    lea eax, [edi + 0x6f]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    mov ebx, [esp + 0x4]
    add ebx, 0x267
    lea eax, [edi + 0xb4]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    mov ebx, [esp + 0x18]
    add ebx, 0x267
    lea eax, [edi + 0xf9]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    jmp near FRAME_EPILOGUE

; Draw the stacked control tiles and alternate the selection marker.
draw_control_menu:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10
    mov ecx, 0x4
    mov edi, esp
    mov esi, MENU_ROWS
    rep movsd
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x4]
    mov ebx, 0x285
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x4]
    mov ebx, 0x286
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x8]
    mov ebx, 0x287
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x8]
    mov ebx, 0x288
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0xc]
    mov ebx, 0x289
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0xc]
    mov ebx, 0x288
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x10]
    mov ebx, 0x28c
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x10]
    mov ebx, 0x28d
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    movsx ebx, word [MARKER_FRAME]
    add ebx, 0x272
    movsx eax, word [MENU_SELECTION]
    mov edx, [esp + eax * 4 + 0x4]
    mov eax, 0x45
    xor ecx, ecx
    call DRAW_TILE
    mov eax, 0x1
    sub ax, [MARKER_FRAME]
    mov [MARKER_FRAME], ax
menu_frame_epilogue:
    add esp, 0x10
    jmp near restore_menu_registers

; Four code-object pointers follow the two-byte alignment instruction.
    db 0x8b, 0xc0  ; mov eax, eax
    dd FIRST_MENU_CASE, FIRST_MENU_CASE + 0x25, FIRST_MENU_CASE + 0x1a, FIRST_MENU_CASE + 0x25

; Read menu keys, wrap the selection, and dispatch the chosen action.
update_control_menu:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jnl short .check_previous_keys
    mov eax, [GAME_CLOCK]
    sub eax, [ANIMATION_CLOCK]
    cmp eax, 0xff
    jng short .set_tick_step
    mov eax, 0xff
.set_tick_step:
    mov [TICK_STEP], al
.check_previous_keys:
    cmp byte [KEY_STATE + 0x48], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0xc8], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0x4d], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0xcd], 0x0
    jna short .check_next_keys
.select_previous:
    dec word [MENU_SELECTION]
    cmp word [MENU_SELECTION], 0x0
    jnl short .play_previous_sound
    mov word [MENU_SELECTION], 0x3
.play_previous_sound:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x48], 0x0
    mov byte [KEY_STATE + 0xc8], 0x0
    mov byte [KEY_STATE + 0x4d], 0x0
    mov byte [KEY_STATE + 0xcd], 0x0
.check_next_keys:
    cmp byte [KEY_STATE + 0x50], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0xd0], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0x4b], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0xcb], 0x0
    jna short .check_confirm_keys
.select_next:
    inc word [MENU_SELECTION]
    cmp word [MENU_SELECTION], 0x3
    jng short .play_next_sound
    mov word [MENU_SELECTION], 0x0
.play_next_sound:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x50], 0x0
    mov byte [KEY_STATE + 0xd0], 0x0
    mov byte [KEY_STATE + 0x4b], 0x0
    mov byte [KEY_STATE + 0xcb], 0x0
.check_confirm_keys:
    cmp byte [KEY_STATE + 0x1c], 0x0
    ja short .dispatch_selection
    cmp byte [KEY_STATE + 0x9c], 0x0
    jna short .check_cancel_key
.dispatch_selection:
    cmp word [MENU_SELECTION], 0x3
    ja short .confirm_selection
    movzx eax, word [MENU_SELECTION]
    jmp dword near [cs:eax * 4 + MENU_DISPATCH]
    call SHOW_PROLOGUE_SCREENS
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov word [INTERFACE_STATE], 0x0
    jmp short .confirm_selection
    mov word [INTERFACE_STATE], 0x4
    jmp short .confirm_selection
    mov word [INTERFACE_STATE], 0x8
.confirm_selection:
    mov eax, [GAME_CLOCK]
    mov [MENU_ACTION_TIME], eax
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x1c], 0x0
    mov byte [KEY_STATE + 0x9c], 0x0
.check_cancel_key:
    cmp byte [KEY_STATE + 0x1], 0x0
    jna short clear_menu_movement
    mov word [INTERFACE_STATE], 0x0
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov byte [KEY_STATE + 0x1], 0x0
    mov eax, 0x2d
play_menu_exit_sound:
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
clear_menu_movement:
    movsx eax, cx
    mov byte [eax + FORWARD_INPUT], 0x0
    mov byte [eax + STRAFE_INPUT], 0x0
    mov byte [eax + TURN_INPUT], 0x0
    pop edx
    pop ecx
    pop ebx
    ret

; Draw the confirmation panel using separate tile lists for its two columns.
draw_confirmation_panel:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10
    lea edi, [esp + 0x8]
    mov esi, OPTION_TILES_LEFT
    movsd
    movsd
    mov edi, esp
    mov esi, OPTION_TILES_RIGHT
    movsd
    movsd
    push dword 0x3
    mov eax, 0x30
    mov edx, 0x64
    mov ebx, 0x28e
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    movsx eax, word [MENU_SELECTION]
    movsx ebx, word [esp + eax * 2 + 0xc]
    mov eax, 0x7a
    mov edx, 0x64
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    movsx eax, word [MENU_SELECTION]
    movsx ebx, word [esp + eax * 2 + 0x4]
    mov eax, 0xc4
    mov edx, 0x64
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x10e
    mov edx, 0x64
    mov ebx, 0x28f
    xor ecx, ecx
    call DRAW_TILE
    jmp near menu_frame_epilogue

    db 0x8b, 0xc0  ; mov eax, eax
    dd RESOURCE_MENU_CASE, RESOURCE_MENU_CASE + 0x98
    dd RESOURCE_MENU_CASE + 0xab, RESOURCE_MENU_CASE + 0xdc

; Confirm a menu action or close the menu and restore the saved clock.
update_confirmation_menu:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jnl short .check_action_key
    mov eax, [GAME_CLOCK]
    sub eax, [ANIMATION_CLOCK]
    cmp eax, 0xff
    jng short .set_tick_step
    mov eax, 0xff
.set_tick_step:
    mov [TICK_STEP], al
.check_action_key:
    cmp byte [KEY_STATE + 0x15], 0x0
    jna near .check_close_keys
    cmp word [MENU_SELECTION], 0x3
    ja near .check_close_keys
    movzx eax, word [MENU_SELECTION]
    jmp dword near [cs:eax * 4 + RESOURCE_MENU_DISPATCH]
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov word [INTERFACE_STATE], 0x0
    mov eax, 0x25
.prepare_action_sound:
    xor edx, edx
    mov ebx, 0xa
.play_action_sound:
    call PLAY_MENU_SOUND
.check_close_keys:
    cmp byte [KEY_STATE + 0x1], 0x0
    ja short .close_menu
    cmp byte [KEY_STATE + 0x31], 0x0
    ja short .close_menu
    cmp byte [KEY_STATE + 0x9c], 0x0
    ja short .close_menu
    cmp byte [KEY_STATE + 0x1c], 0x0
    jna near clear_menu_movement
.close_menu:
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov word [INTERFACE_STATE], 0x0
    mov byte [KEY_STATE + 0x1], 0x0
    mov eax, 0x2e
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x1], 0x0
    mov byte [KEY_STATE + 0x31], 0x0
    mov byte [KEY_STATE + 0x9c], 0x0
    mov byte [KEY_STATE + 0x1c], 0x0
    jmp near clear_menu_movement
    mov word [INTERFACE_STATE], 0x3
    mov eax, 0x27
    jmp near .prepare_action_sound
    mov word [INTERFACE_STATE], 0x9
    mov eax, 0x2a
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov word [RESOURCE_MENU_FLAG], 0x1
    mov word [RESOURCE_MENU_VALUE], 0x6
    jmp near .check_close_keys
    mov word [INTERFACE_STATE], 0x9
    mov word [TIMED_CONTROL_ACTIVE], 0x9
    mov eax, 0x5b
    xor edx, edx
    xor ebx, ebx
    jmp near .play_action_sound

; Draw the resource list from the nine setup records.
draw_resource_menu:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    push dword 0x3
    mov eax, 0x7a
    mov edx, 0x32
    mov ebx, 0x289
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc4
    mov edx, 0x32
    mov ebx, 0x288
    xor ecx, ecx
    call DRAW_TILE
    xor esi, esi
.draw_resource_row:
    push dword 0x2
    lea ebx, [esi + 0x268]
    imul edi, esi, 0x14
    add edi, 0xb
    mov eax, 0x3a
    mov edx, edi
    xor ecx, ecx
    call DRAW_TILE
    imul ecx, esi, 0x27
    movzx edx, byte [ecx + SETUP_RECORD_SOUND]
    mov ebx, edx
    movzx bx, byte [edx + ebx * 4 + SOUND_NUMBERS]
    movsx edx, bx
    mov ebp, 0x64
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebp
    mov ebp, eax
    mov dword [esp + 0x8], 0x64
    mov eax, ebx
    cwd
    idiv word [esp + 0x8]
    movsx ebx, dx
    mov dword [esp + 0x4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, byte 0x1f
    idiv dword [esp + 0x4]
    mov [esp], eax
    mov dword [esp + 0x4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, byte 0x1f
    idiv dword [esp + 0x4]
    mov ebx, edx
    movzx edx, byte [ecx + SETUP_RECORDS]
    push edx
    push dword [esp + 0x4]
    xor eax, eax
    mov edx, edi
    mov ecx, ebp
    call draw_control_frame
    inc esi
    cmp esi, 0x9
    jl near .draw_resource_row
    push dword 0x2
    movsx ebx, word [MARKER_FRAME]
    add ebx, 0x272
    movsx edx, word [RESOURCE_SELECTION]
    imul edx, edx, 0x14
    add edx, 0x2
    mov eax, 0x9
    xor ecx, ecx
    call DRAW_TILE
    mov eax, 0x1
    sub ax, [MARKER_FRAME]
    mov [MARKER_FRAME], ax
    add esp, 0xc
    pop ebp
restore_menu_registers:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

; Wrap the nine-entry resource selection and check whether it can open.
update_resource_menu:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jnl short .check_previous_keys
    mov eax, [GAME_CLOCK]
    sub eax, [ANIMATION_CLOCK]
    cmp eax, 0xff
    jng short .set_tick_step
    mov eax, 0xff
.set_tick_step:
    mov [TICK_STEP], al
.check_previous_keys:
    cmp byte [KEY_STATE + 0x48], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0xc8], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0x4d], 0x0
    ja short .select_previous
    cmp byte [KEY_STATE + 0xcd], 0x0
    jna short .check_next_keys
.select_previous:
    dec word [RESOURCE_SELECTION]
    cmp word [RESOURCE_SELECTION], 0x0
    jnl short .play_previous_sound
    mov word [RESOURCE_SELECTION], 0x8
.play_previous_sound:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x48], 0x0
    mov byte [KEY_STATE + 0xc8], 0x0
    mov byte [KEY_STATE + 0x4d], 0x0
    mov byte [KEY_STATE + 0xcd], 0x0
.check_next_keys:
    cmp byte [KEY_STATE + 0x50], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0xd0], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0x4b], 0x0
    ja short .select_next
    cmp byte [KEY_STATE + 0xcb], 0x0
    jna short .check_confirm_keys
.select_next:
    inc word [RESOURCE_SELECTION]
    cmp word [RESOURCE_SELECTION], 0x8
    jng short .play_next_sound
    mov word [RESOURCE_SELECTION], 0x0
.play_next_sound:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x50], 0x0
    mov byte [KEY_STATE + 0xd0], 0x0
    mov byte [KEY_STATE + 0x4b], 0x0
    mov byte [KEY_STATE + 0xcb], 0x0
.check_confirm_keys:
    cmp byte [KEY_STATE + 0x1c], 0x0
    ja short .check_menu_selection
    cmp byte [KEY_STATE + 0x9c], 0x0
    jna short .check_cancel_key
.check_menu_selection:
    cmp word [MENU_SELECTION], 0x2
    jnz short .set_interface_state
    movsx eax, word [RESOURCE_SELECTION]
    imul eax, eax, 0x27
    cmp byte [eax + SETUP_RECORDS], 0x0
    jz short .play_confirm_sound
.set_interface_state:
    mov word [INTERFACE_STATE], 0x8
.play_confirm_sound:
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
    mov byte [KEY_STATE + 0x1c], 0x0
    mov byte [KEY_STATE + 0x9c], 0x0
.check_cancel_key:
    cmp byte [KEY_STATE + 0x1], 0x0
    jna near clear_menu_movement
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov word [INTERFACE_STATE], 0x0
    mov byte [KEY_STATE + 0x1], 0x0
    mov eax, 0x2f
    jmp near play_menu_exit_sound
