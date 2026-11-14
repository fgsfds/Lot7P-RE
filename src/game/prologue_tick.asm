bits 32

; Save the previous view state before advancing the simulation tick.
update_prologue_tick:
    push ebx
    push edx
    mov ax, [FIRST_PLAYER]
.save_player_state:
    movsx edx, ax
    cmp edx, -1
    jz short .advance_clock
    mov ebx, [edx * 4 + PLAYER_X]
    mov [edx * 4 + OLD_PLAYER_X], ebx
    mov ebx, [edx * 4 + PLAYER_Y]
    mov [edx * 4 + OLD_PLAYER_Y], ebx
    mov ebx, [edx * 4 + PLAYER_Z]
    mov [edx * 4 + OLD_PLAYER_Z], ebx
    mov ebx, [edx * 4 + VIEW_PITCH]
    mov [edx * 4 + OLD_VIEW_PITCH], ebx
    mov bx, [nosplit edx * 2 + PLAYER_ANGLE]
    mov [nosplit edx * 2 + OLD_PLAYER_ANGLE], bx
    mov ebx, [edx * 4 + MAP_ZOOM]
    mov [edx * 4 + OLD_MAP_ZOOM], ebx
    mov ax, [nosplit edx * 2 + NEXT_PLAYER]
    jmp short .save_player_state
.advance_clock:
    movzx eax, byte [TICK_STEP]
    add [ANIMATION_CLOCK], eax
    mov ax, [FIRST_PLAYER]
.update_player:
    movsx edx, ax
    cmp edx, -1
    jz short .update_world
    mov eax, edx
    call UPDATE_PLAYER
    mov ax, [nosplit edx * 2 + NEXT_PLAYER]
    jmp short .update_player
.update_world:
    movzx eax, byte [TICK_STEP]
    call ADVANCE_ANIMATIONS
    call UPDATE_SECTORS
    mov al, [TICK_STEP]
    mov [PREVIOUS_TICK_STEP], al
    mov byte [TICK_STEP], 0x0
    pop edx
    pop ebx
    ret

; Set sound volume from squared distance to the local player.
prologue_sound_volume:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    movsx eax, word [LOCAL_PLAYER]
    mov edx, [eax * 4 + PLAYER_X]
    sub edx, ebx
    imul edx, edx
    mov eax, [eax * 4 + PLAYER_Y]
    sub eax, ecx
    imul eax, eax
    add edx, eax
    cmp edx, 0x200000
    jnl short .attenuate
    mov eax, 0xff
    pop ecx
    pop ebx
    ret
.attenuate:
    sar edx, byte 0x15
    lea ebx, [edx + 0x4]
    mov eax, 0x3ff
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    pop ecx
    pop ebx
    ret
