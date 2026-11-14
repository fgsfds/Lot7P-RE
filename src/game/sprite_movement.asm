bits 32

; Sprite position and collision-aware movement.
set_sprite_position:
    push esi
    push edi
    sub esp, 0x4
    mov esi, edx
    mov edx, ebx
    mov ebx, ecx
    ; Compute the byte offset of the 40-byte sprite record.
    movsx edi, ax
    mov ecx, edi
    shl ecx, byte 0x2
    add ecx, edi
    shl ecx, byte 0x3
    mov [ecx + SPRITES_X], esi
    mov [ecx + SPRITES_Y], edx
    mov [ecx + SPRITES_Z], ebx
    mov ax, [ecx + SPRITES_SECTOR]
    ; Resolve the destination sector using the old sector as a hint.
    mov [esp], eax
    mov eax, esi
    mov ebx, esp
    call UPDATE_SECTOR
    mov edx, [esp]
    test dx, dx
    jnl short .check_sector_change
    mov eax, -1
    jmp short .return
.check_sector_change:
    cmp dx, [ecx + SPRITES_SECTOR]
    jz short .success
    movsx edx, dx
    mov eax, edi
    call CHANGE_SPRITE_SECTOR
.success:
    xor eax, eax
.return:
    add esp, 0x4
    pop edi
    pop esi
    ret

move_sprite:
    push esi
    push edi
    push ebp
    sub esp, 0xc
    push eax
    mov ebp, ecx
    movsx edi, ax
    mov esi, edi
    shl esi, byte 0x2
    add esi, edi
    shl esi, byte 0x3
    mov ax, [esi + SPRITES_SECTOR]
    mov [esp + 0xc], eax
    mov eax, [esi + SPRITES_Z]
    mov [esp + 0x4], eax
    ; Use the scaled tile height to offset the Z coordinate for clipping.
    movsx eax, word [esi + SPRITES_TILE]
    movsx eax, word [nosplit eax * 2 + TILE_HEIGHTS]
    mov [esp + 0x8], eax
    xor eax, eax
    mov al, [esi + SPRITES_Y_REPEAT]
    imul eax, [esp + 0x8]
    add eax, eax
    sub [esp + 0x4], eax
    xor eax, eax
    mov al, [esp + 0x2c]
    push eax
    mov eax, [esp + 0x2c]
    push eax
    mov ecx, [esp + 0x2c]
    push ecx
    mov eax, [esp + 0x2c]
    push eax
    mov ecx, [esp + 0x40]
    ; Convert the horizontal velocity to the clip mover's fixed-point units.
    imul ebx, ecx
    shl ebx, byte 0xb
    push ebx
    imul edx, ecx
    shl edx, byte 0xb
    push edx
    mov eax, SPRITES_X
    add eax, esi
    lea edx, [eax + 0x4]
    lea ebx, [esp + 0x1c]
    lea ecx, [esp + 0x24]
    call CLIP_MOVE
    mov ebx, eax
    mov eax, [esp + 0xc]
    cmp ax, [esi + SPRITES_SECTOR]
    jz short .apply_vertical_motion
    test ax, ax
    jl short .apply_vertical_motion
    movsx edx, ax
    mov eax, edi
    call CHANGE_SPRITE_SECTOR
.apply_vertical_motion:
    movsx edx, word [esp]
    mov eax, edx
    shl eax, byte 0x2
    add edx, eax
    shl edx, byte 0x3
    imul ebp, [esp + 0x30]
    sar ebp, byte 0x3
    mov eax, [edx + SPRITES_Z]
    add eax, ebp
    mov [esp + 0x4], eax
    movsx esi, word [esp + 0xc]
    shl esi, byte 0x5
    cmp eax, [esi + SECTOR_CEILING_Z]
    jng short .vertical_collision
    cmp eax, [esi + SECTOR_FLOOR_Z]
    jg short .vertical_collision
    mov [edx + SPRITES_Z], eax
    jmp short .return_collision
.vertical_collision:
    ; Keep an existing collision result. Otherwise report the sector hit.
    test bx, bx
    jnz short .return_collision
    movsx eax, word [esp + 0xc]
    add eax, 0x4000
    jmp short .return
.return_collision:
    movsx eax, bx
.return:
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    ret 0x14
