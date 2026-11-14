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
    add esp, 0x10
    jmp near MENU_EPILOGUE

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
    jna short .clear_movement
    mov word [INTERFACE_STATE], 0x0
    mov eax, [SAVED_CLOCK]
    mov [GAME_CLOCK], eax
    mov byte [KEY_STATE + 0x1], 0x0
    mov eax, 0x2d
    xor edx, edx
    mov ebx, 0xa
    call PLAY_MENU_SOUND
.clear_movement:
    movsx eax, cx
    mov byte [eax + FORWARD_INPUT], 0x0
    mov byte [eax + STRAFE_INPUT], 0x0
    mov byte [eax + TURN_INPUT], 0x0
    pop edx
    pop ecx
    pop ebx
    ret
