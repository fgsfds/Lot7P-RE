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

; Try a random sector, then test the average of its wall vertices.
choose_sector_position:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x4
    push eax
    push edx
    push ebx
    mov ebp, 0x100
    jmp short .pick_sector
.retry:
    dec ebp
    test ebp, ebp
    jng near .done
.pick_sector:
    call RANDOM_NUMBER
    mov edx, eax
    movsx ecx, word [SECTOR_COUNT]
    sar edx, byte 0x1f
    idiv ecx
    mov ecx, edx
    mov eax, edx
    shl eax, byte 0x5
    mov edx, [eax + SECTORS + 8]
    cmp edx, [eax + SECTORS + 20]
    jnl short .pick_sector
    mov dx, [eax + SECTORS]
    mov [esp + 0xc], edx
    mov ebx, edx
    add bx, [eax + SECTORS + 2]
    dec ebx
    cmp bx, dx
    jng short .retry
    xor edi, edi
    xor esi, esi
    jmp short .check_wall
.sum_wall:
    movsx eax, dx
    shl eax, byte 0x5
    add edi, [eax + WALLS]
    add esi, [eax + WALLS + 4]
    inc edx
.check_wall:
    cmp dx, bx
    jng short .sum_wall
    movsx ebx, bx
    movsx eax, word [esp + 0xc]
    sub ebx, eax
    inc ebx
    mov eax, edi
    mov edx, edi
    sar edx, byte 0x1f
    idiv ebx
    mov edi, eax
    mov eax, esi
    mov edx, esi
    sar edx, byte 0x1f
    idiv ebx
    mov esi, eax
    mov eax, edi
    mov edx, esi
    mov ebx, ecx
    call POINT_IN_SECTOR
    cmp eax, 0x1
    jnz near .retry
    mov eax, [esp + 0x8]
    mov [eax], edi
    mov eax, [esp + 0x4]
    mov [eax], esi
    mov eax, [esp]
    mov [eax], cx
.done:
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret

; Derive sound direction and attenuation from a sprite and the local player.
play_sprite_sound:
    push ebx
    push ecx
    push esi
    sub esp, 0x4
    mov ecx, eax
    mov ebx, edx
    cmp word [SPATIAL_SOUND_ENABLED], 0x0
    jz near .done
    movsx edx, word [LOCAL_PLAYER]
    movsx eax, word [nosplit edx * 2 + PLAYER_ANGLE]
    mov [esp], eax
    mov eax, ebx
    shl ebx, byte 0x2
    add ebx, eax
    mov eax, edx
    mov esi, [ebx * 8 + SPRITE_Y]
    sub esi, [edx * 4 + PLAYER_Y]
    mov edx, [ebx * 8 + SPRITE_X]
    sub edx, [eax * 4 + PLAYER_X]
    mov eax, edx
    mov edx, esi
    call VECTOR_ANGLE
    lea esi, [eax + 0x800]
    sub esi, [esp]
    and esi, 0x7ff
    movsx eax, word [LOCAL_PLAYER]
    mov edx, [eax * 4 + PLAYER_X]
    sub edx, [ebx * 8 + SPRITE_X]
    imul edx, edx
    mov eax, [eax * 4 + PLAYER_Y]
    sub eax, [ebx * 8 + SPRITE_Y]
    imul eax, eax
    add edx, eax
    cmp edx, 0xc80000
    jng short .near_volume
    sar edx, byte 0x13
    add edx, 0x64
    jmp short .play_sound
.near_volume:
    sar edx, byte 0x11
.play_sound:
    mov ebx, edx
    sar ebx, 1
    mov edx, esi
    sar edx, byte 0x6
    mov eax, ecx
    call PLAY_SPATIAL_SOUND
.done:
    add esp, 0x4
    pop esi
    pop ecx
    pop ebx
    ret
