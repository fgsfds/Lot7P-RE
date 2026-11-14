bits 32

; Prologue player-sector triggers at the start of the sector update.
prologue_sector_tags:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x20
    mov ax, [FIRST_PLAYER]
.next_player:
    mov [esp + 0x14], eax
    movsx eax, word [esp + 0x14]
    cmp eax, -1
    jz near .after_player_tags
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 77
    jnz short .check_train_stop
    mov eax, [TRAIN_START_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x0
    mov word [TRAIN_ACTIVE], 0x1
    mov word [TRAIN_SOUND_SWITCH], 0x1
    jmp short .check_once_trigger
.check_train_stop:
    cmp eax, 78
    jnz short .check_tag_81
    mov eax, [TRAIN_STOP_WALL]
    shl eax, byte 0x5
    mov byte [eax + WALL_STATUS], 0x11
    mov word [TRAIN_ACTIVE], 0x0
    mov word [TRAIN_SOUND_SWITCH], 0x0
    mov dword [TRAIN_STATE], 0x0
    mov word [TAG_81_COUNT], 0x0
    mov word [TAG_82_COUNT], 0x0
    jmp short .check_once_trigger
.check_tag_81:
    cmp eax, 81
    jnz short .check_tag_82
    inc word [TAG_81_COUNT]
    jmp short .check_once_trigger
.check_tag_82:
    cmp eax, 82
    jnz short .check_once_trigger
    inc word [TAG_82_COUNT]
; Tag 1 operates sectors and status-list sprites with the same high tag, then clears the trigger's tags.
.check_once_trigger:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jnz near .check_entry_trigger
    xor edi, edi
    jmp short .check_once_sector
.once_sector:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_TAGS]
    or dx, -1
    mov eax, edi
    shl eax, byte 0x5
    mov ebx, [eax + SECTOR_TAGS]
    or bx, -1
    cmp ebx, edx
    jnz short .next_once_sector
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jz short .next_once_sector
    movsx eax, di
    call OPERATE_SECTOR
.next_once_sector:
    inc edi
.check_once_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edi, eax
    jl short .once_sector
    movsx edi, word [TRIGGER_SPRITE_HEAD]
.once_sprite:
    cmp edi, -1
    jz short .clear_once_tag
    movsx edx, word [nosplit edi * 2 + NEXT_STATUS_SPRITE]
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ecx, [eax + SECTOR_TAGS]
    or cx, -1
    mov eax, edi
    shl eax, byte 0x2
    add eax, edi
    mov eax, [eax * 8 + SPRITE_TAGS]
    or ax, strict word 0xffff
    cmp eax, ecx
    jnz short .next_once_sprite
    movsx eax, di
    call OPERATE_SPRITE
.next_once_sprite:
    mov edi, edx
    jmp short .once_sprite
.clear_once_tag:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov dword [eax + SECTOR_TAGS], 0x0
; Tag 2 operates the matching targets on sector entry and preserves the tags.
.check_entry_trigger:
    movsx eax, word [esp + 0x14]
    add eax, eax
    movsx edx, word [eax + PLAYER_SECTOR]
    shl edx, byte 0x5
    mov edx, [edx + SECTOR_TAGS]
    and edx, 0xffff
    cmp edx, 0x2
    jnz near .save_player_sector
    mov dx, [eax + PLAYER_SECTOR]
    cmp dx, [eax + PREVIOUS_SECTOR]
    jz near .save_player_sector
    xor edi, edi
    jmp short .check_entry_sector
.entry_sector:
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ebx, [eax + SECTOR_TAGS]
    or bx, -1
    mov eax, edi
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_TAGS]
    or dx, -1
    cmp edx, ebx
    jnz short .next_entry_sector
    mov eax, [eax + SECTOR_TAGS]
    and eax, 0xffff
    cmp eax, 0x1
    jz short .next_entry_sector
    movsx eax, di
    call OPERATE_SECTOR
.next_entry_sector:
    inc edi
.check_entry_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edi, eax
    jl short .entry_sector
    movsx edi, word [TRIGGER_SPRITE_HEAD]
.entry_sprite:
    cmp edi, -1
    jz short .save_player_sector
    movsx edx, word [nosplit edi * 2 + NEXT_STATUS_SPRITE]
    movsx eax, word [esp + 0x14]
    movsx eax, word [nosplit eax * 2 + PLAYER_SECTOR]
    shl eax, byte 0x5
    mov ecx, [eax + SECTOR_TAGS]
    or cx, -1
    mov eax, edi
    shl eax, byte 0x2
    add eax, edi
    mov eax, [eax * 8 + SPRITE_TAGS]
    or ax, strict word 0xffff
    cmp eax, ecx
    jnz short .next_entry_sprite
    movsx eax, di
    call OPERATE_SPRITE
.next_entry_sprite:
    mov edi, edx
    jmp short .entry_sprite
.save_player_sector:
    movsx eax, word [esp + 0x14]
    mov dx, [nosplit eax * 2 + PLAYER_SECTOR]
    mov [nosplit eax * 2 + PREVIOUS_SECTOR], dx
    mov ax, [nosplit eax * 2 + NEXT_PLAYER]
    jmp near .next_player
; Apply the triangular shade cycle to the tagged sectors and their walls.
.after_player_tags:
    xor edi, edi
    jmp near .check_shade_sector
.shade_sector:
    mov ax, [nosplit edi * 2 + SHADE_SECTORS]
    mov [esp + 0x10], eax
    mov eax, [SHADE_CLOCK]
    and eax, 0x7f
    sar eax, byte 0x2
    mov [esp + 0xc], eax
    cmp eax, 0x10
    jl short .apply_shade
    mov eax, 0x1f
    sub eax, [esp + 0xc]
    mov [esp + 0xc], eax
.apply_shade:
    movsx eax, word [esp + 0x10]
    shl eax, byte 0x5
    mov dl, [esp + 0xc]
    mov [eax + CEILING_SHADE], dl
    mov [eax + FLOOR_SHADE], dl
    mov dx, [eax + SECTORS]
    mov [esp + 0x18], edx
    mov ecx, edx
    add cx, [eax + SECTORS + 2]
    dec ecx
    movsx edx, dx
    mov bl, [esp + 0xc]
    jmp short .check_shade_wall
.shade_wall:
    mov eax, edx
    shl eax, byte 0x5
    mov [eax + WALL_SHADE], bl
    inc edx
.check_shade_wall:
    movsx eax, cx
    cmp edx, eax
    jng short .shade_wall
    inc edi
.check_shade_sector:
    movsx eax, word [SHADE_SECTOR_COUNT]
    cmp edi, eax
    jl near .shade_sector
