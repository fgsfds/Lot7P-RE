bits 32

; Create an in-world sprite for each connected player.
initialize_player_sprites:
    push ebx
    push ecx
    push edx
    push esi
    mov si, [FIRST_PLAYER]
.next_player:
    movsx ecx, si
    cmp ecx, -1
    jz near RESTORE_REGISTERS
    mov ebx, ecx
    movsx eax, word [nosplit ecx * 2 + PLAYER_SECTOR]
    xor edx, edx
    call INSERT_SPRITE
    mov [nosplit ecx * 2 + PLAYER_SPRITE], ax
    movsx ecx, ax
    mov eax, ecx
    shl eax, byte 0x2
    add eax, ecx
    mov ecx, [ebx * 4 + PLAYER_X]
    mov [eax * 8 + SPRITE_X], ecx
    mov ecx, [ebx * 4 + PLAYER_Y]
    mov [eax * 8 + SPRITE_Y], ecx
    mov edx, [ebx * 4 + PLAYER_Z]
    add edx, 0x2000
    mov [eax * 8 + SPRITE_Z], edx
    mov byte [eax * 8 + SPRITE_STATUS], 0x1
    mov word [eax * 8 + SPRITE_TILE], 50
    mov byte [eax * 8 + SPRITE_SHADE], 0x0
    mov byte [eax * 8 + SPRITE_X_REPEAT], 0x40
    mov byte [eax * 8 + SPRITE_Y_REPEAT], 0x40
    mov dx, [nosplit ebx * 2 + PLAYER_ANGLE]
    mov [eax * 8 + SPRITE_ANGLE], dx
    mov word [eax * 8 + SPRITE_X_VELOCITY], 0x0
    mov word [eax * 8 + SPRITE_Y_VELOCITY], 0x0
    mov word [eax * 8 + SPRITE_Z_VELOCITY], 0x0
    add esi, 0x1000
    mov [eax * 8 + SPRITE_OWNER], si
    mov dword [eax * 8 + SPRITE_TAGS], 0x0
    mov si, [nosplit ebx * 2 + NEXT_PLAYER]
    jmp near .next_player

; Center the viewport and draw the border for a reduced view.
initialize_player_view:
    push ebx
    push ecx
    push edx
    push esi
    call PREPARE_DISPLAY
    movsx eax, word [LOCAL_PLAYER]
    add eax, eax
    cmp word [eax + VIEW_WIDTH], 0x140
    jng short .measure_view
    xor ebx, ebx
    xor edx, edx
    mov esi, 0x13f
    mov ecx, 0xc7
    jmp short .set_view
.measure_view:
    movsx edx, word [eax + VIEW_WIDTH]
    mov ebx, edx
    sar ebx, 1
    mov eax, 0xa0
    sub eax, ebx
    mov ebx, eax
    lea esi, [eax + edx - 0x1]
    imul edx, edx, 0xc8
    mov ecx, 0x140
    mov eax, edx
    sar edx, byte 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 1
    mov ecx, 0x64
    sub ecx, edx
    mov edx, ecx
    add eax, ecx
    lea ecx, [eax - 0x1]
.set_view:
    mov eax, ebx
    mov ebx, esi
    call SET_VIEWPORT
    movsx eax, word [LOCAL_PLAYER]
    cmp word [nosplit eax * 2 + VIEW_WIDTH], 0x140
    jnl short .done
    push dword 0xc7
    push dword 0x13f
    push dword 0x0
    push dword 0x0
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_VIEW_BORDER
.done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
