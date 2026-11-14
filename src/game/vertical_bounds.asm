bits 32

%include "clip_lines.inc"

%define WALLS (SECTORS + 0x8000)
%define STEP_HEIGHT (MAP_VERSION + 0x2c)
%define SECTOR_SPRITE_HEAD (MAP_VERSION + 0x8a)
%define TILE_HEIGHT (SPRITES - 0xe300)
%define NEXT_SECTOR_SPRITE (SPRITES - 0x14300)
%define RETURN_POP_16 (-0x9112)

; Find ceiling and floor bounds through nearby passable portals and blocking sprites.
find_vertical_bounds:
    push esi
    push edi
    push ebp
    sub esp, 0x4c
    push eax
    push edx
    push ebx
    mov edi, [esp + 0x68]
    mov esi, [esp + 0x6c]
    mov eax, [esp + 0x70]
    inc eax
    mov edx, [esp + 0x8]
    sub edx, eax
    mov [esp + 0x40], edx
    mov edx, [esp + 0x4]
    sub edx, eax
    mov [esp + 0x3c], edx
    mov edx, [esp + 0x8]
    add edx, eax
    mov [esp + 0x44], edx
    mov edx, [esp + 0x4]
    add edx, eax
    mov [esp + 0xc], edx
    movsx eax, cx
    shl eax, 0x5
    mov edx, [eax + SECTORS + 8]
    mov [edi], edx
    mov eax, [eax + SECTORS + 20]
    mov [esi], eax
    xor edx, edx
    mov [esp + 0x48], edx
    mov [QUEUE_COUNT], dx
    mov [SECTOR_QUEUE], cx
    mov word [QUEUE_COUNT], 0x1
.check_sector_queue:
    mov eax, [esp + 0x48]
    cmp ax, [QUEUE_COUNT]
    jnl near .begin_sprite_scan
    cwde
    db 0x0f, 0xbf, 0x04, 0x45  ; movsx eax, word [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    shl eax, 0x5
    mov dx, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, edx
    dec eax
    mov [esp + 0x4c], eax
    movsx ecx, dx
    jmp near .check_wall
.visit_wall:
    mov eax, ecx
    shl eax, 0x5
    cmp word [eax + WALLS + 20], 0x0
    jl near .next_wall
    mov edx, [eax + WALLS]
    mov ebx, [eax + WALLS + 4]
    movsx ebp, word [eax + WALLS + 8]
    shl ebp, 0x5
    mov eax, [ebp + WALLS]
    mov [esp + 0x10], eax
    mov ebp, [ebp + WALLS + 4]
    xor eax, eax
    mov [esp + 0x50], eax
    cmp edx, [esp + 0x40]
    jnl short .check_right_edge
    mov eax, [esp + 0x10]
    cmp eax, [esp + 0x40]
    jl near .next_wall
.check_right_edge:
    cmp edx, [esp + 0x44]
    jng short .check_top_edge
    mov eax, [esp + 0x10]
    cmp eax, [esp + 0x44]
    jg near .next_wall
.check_top_edge:
    mov eax, [esp + 0x3c]
    cmp ebx, eax
    jnl short .check_bottom_edge
    cmp ebp, eax
    jl near .next_wall
.check_bottom_edge:
    mov eax, [esp + 0xc]
    cmp ebx, eax
    jng short .test_wall_side
    cmp ebp, eax
    jg near .next_wall
.test_wall_side:
    mov eax, edx
    sub eax, [esp + 0x8]
    mov [esp + 0x14], eax
    mov eax, ebp
    sub eax, [esp + 0x4]
    mov [esp + 0x18], eax
    mov eax, [esp + 0x14]
    imul eax, [esp + 0x18]
    mov [esp + 0x18], eax
    mov eax, [esp + 0x10]
    sub eax, [esp + 0x8]
    mov [esp + 0x1c], eax
    mov eax, ebx
    sub eax, [esp + 0x4]
    mov [esp + 0x14], eax
    mov eax, [esp + 0x1c]
    imul eax, [esp + 0x14]
    mov [esp + 0x1c], eax
    mov eax, [esp + 0x18]
    cmp eax, [esp + 0x1c]
    jl near .next_wall
    cmp word [esp + 0x50], 0x0
    jnz near .next_wall
    mov eax, ebp
    sub eax, ebx
    mov [esp + 0x2c], eax
    mov eax, [esp + 0x3c]
    sub eax, ebx
    mov [esp + 0x20], eax
    mov eax, [esp + 0x10]
    sub eax, edx
    mov [esp + 0x34], eax
    mov eax, [esp + 0xc]
    sub eax, ebx
    mov [esp + 0x24], eax
    mov eax, [esp + 0x34]
    imul eax, [esp + 0x20]
    mov [esp + 0x28], eax
    mov eax, [esp + 0x34]
    imul eax, [esp + 0x24]
    mov [esp + 0x30], eax
    cmp ebp, ebx
    jng short .check_reverse_wall
    mov eax, [esp + 0x44]
    sub eax, edx
    imul eax, [esp + 0x2c]
    cmp edx, [esp + 0x10]
    jnl short .check_ascending_y
    mov edx, [esp + 0x28]
    sub edx, eax
    test edx, edx
    jl short .check_portal
    jmp near .next_wall
.check_ascending_y:
    mov edx, [esp + 0x30]
    sub edx, eax
    test edx, edx
    jl short .check_portal
    jmp near .next_wall
.check_reverse_wall:
    mov eax, [esp + 0x40]
    sub eax, edx
    imul eax, [esp + 0x2c]
    cmp edx, [esp + 0x10]
    jnl short .check_descending_y
    mov edx, [esp + 0x28]
    sub edx, eax
    test edx, edx
    jl short .check_portal
    jmp near .next_wall
.check_descending_y:
    mov edx, [esp + 0x30]
    sub edx, eax
    test edx, edx
    jnl near .next_wall
.check_portal:
    mov edx, [esp + 0x50]
    test dx, dx
    jnz near .next_wall
    mov eax, ecx
    shl eax, 0x5
    movsx eax, word [eax + WALLS + 20]
    cmp eax, -1
    jnz short .check_wall_mode
    mov edx, 0x1
.check_wall_mode:
    mov ah, [esp + 0x74]
    test ah, ah
    jz short .check_blocking_flag
    cmp ah, 0x2
    jnz short .check_masked_mode
.check_blocking_flag:
    mov eax, ecx
    shl eax, 0x5
    mov al, [eax + WALLS + 10]
    and al, 0x1
    test al, al
    jna short .check_masked_mode
    mov edx, 0x1
.check_masked_mode:
    cmp byte [esp + 0x74], 0x1
    jnz short .check_height_override
    mov eax, ecx
    shl eax, 0x5
    mov al, [eax + WALLS + 10]
    and al, 0x40
    test al, al
    jna short .check_height_override
    mov edx, 0x1
.check_height_override:
    cmp word [HEIGHT_OVERRIDE], 0x0
    jnz near .consider_adjacent_sector
    mov eax, ecx
    shl eax, 0x5
    movsx eax, word [eax + WALLS + 20]
    shl eax, 0x5
    test byte [eax + SECTORS + 4], 0x1
    jnz short .check_floor_clearance
    mov eax, [eax + SECTORS + 8]
    add eax, 0x300
    cmp eax, [esp]
    jl short .check_floor_clearance
    mov edx, 0x1
.check_floor_clearance:
    mov eax, ecx
    shl eax, 0x5
    movsx eax, word [eax + WALLS + 20]
    shl eax, 0x5
    test byte [eax + SECTORS + 16], 0x1
    jnz short .consider_adjacent_sector
    mov eax, [eax + SECTORS + 20]
    sub eax, 0x300
    cmp eax, [esp]
    jg short .check_step_mode
    mov edx, 0x1
.check_step_mode:
    cmp byte [esp + 0x74], 0x2
    jnz short .consider_adjacent_sector
    mov eax, ecx
    shl eax, 0x5
    movsx eax, word [eax + WALLS + 20]
    shl eax, 0x5
    mov ebx, [esp]
    add ebx, [STEP_HEIGHT]
    cmp ebx, [eax + SECTORS + 20]
    jl near .next_wall
.consider_adjacent_sector:
    test dx, dx
    jnz near .next_wall
    xor eax, eax
    movsx ebx, word [QUEUE_COUNT]
    jmp short .check_queued_sector
.compare_queued_sector:
    mov dx, [edx + WALLS + 20]
    db 0x66, 0x3b, 0x14, 0x45  ; cmp dx, [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    jz short .next_wall
    inc eax
.check_queued_sector:
    mov edx, ecx
    shl edx, 0x5
    cmp eax, ebx
    jl short .compare_queued_sector
    cmp word [esp + 0x50], 0x0
    jnz short .next_wall
    movsx eax, word [edx + WALLS + 20]
    mov dx, [QUEUE_COUNT]
    mov [esp + 0x54], edx
    movsx edx, dx
    db 0x66, 0x89, 0x04, 0x55  ; mov [edx*2 + SECTOR_QUEUE], ax
    dd SECTOR_QUEUE
    mov edx, eax
    shl edx, 0x5
    mov ebx, [esp + 0x54]
    inc ebx
    mov [QUEUE_COUNT], bx
    mov ebx, [edx + SECTORS + 8]
    cmp ebx, [edi]
    jng short .check_lower_bound
    mov [edi], ebx
.check_lower_bound:
    shl eax, 0x5
    mov edx, [eax + SECTORS + 20]
    cmp edx, [esi]
    jnl short .next_wall
    mov [esi], edx
.next_wall:
    inc ecx
.check_wall:
    movsx eax, word [esp + 0x4c]
    cmp ecx, eax
    jng near .visit_wall
    inc dword [esp + 0x48]
    jmp near .check_sector_queue
.begin_sprite_scan:
    xor eax, eax
    jmp near .check_sprite_sector
.visit_sprite_sector:
    db 0x0f, 0xbf, 0x1c, 0x45  ; movsx ebx, word [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    db 0x0f, 0xbf, 0x1c, 0x5d  ; movsx ebx, word [ebx*2 + SECTOR_SPRITE_HEAD]
    dd SECTOR_SPRITE_HEAD
.check_sprite_index:
    cmp ebx, -1
    jz near .next_sprite_sector
    mov edx, ebx
    shl edx, 0x2
    add edx, ebx
    shl edx, 0x3
    mov cl, [edx + SPRITES + 12]
    and cl, 0x1
    test cl, cl
    jna near .next_sprite
    mov ecx, [esp + 0x40]
    sub ecx, [esp + 0x70]
    cmp ecx, [edx + SPRITES]
    jg near .next_sprite
    mov ecx, [esp + 0x44]
    add ecx, [esp + 0x70]
    cmp ecx, [edx + SPRITES]
    jl near .next_sprite
    mov ecx, [esp + 0x3c]
    sub ecx, [esp + 0x70]
    cmp ecx, [edx + SPRITES + 4]
    jg near .next_sprite
    mov ecx, [esp + 0xc]
    add ecx, [esp + 0x70]
    cmp ecx, [edx + SPRITES + 4]
    jl short .next_sprite
    mov ecx, [edx + SPRITES + 8]
    add ecx, 0x400
    mov [esp + 0x38], ecx
    movsx ecx, word [edx + SPRITES + 16]
    db 0x0f, 0xbf, 0x0c, 0x4d  ; movsx ecx, word [ecx*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    mov [esp + 0x1c], ecx
    xor ecx, ecx
    mov cl, [edx + SPRITES + 15]
    imul ecx, [esp + 0x1c]
    shl ecx, 0x2
    mov edx, [edx + SPRITES + 8]
    sub edx, 0x400
    sub edx, ecx
    mov ecx, [esp]
    mov ebp, [esp + 0x38]
    cmp ecx, ebp
    jng short .check_sprite_lower_bound
    mov ecx, ebp
    cmp ecx, [edi]
    jng short .check_sprite_lower_bound
    mov [edi], ecx
.check_sprite_lower_bound:
    cmp edx, [esp]
    jng short .next_sprite
    cmp edx, [esi]
    jnl short .next_sprite
    mov [esi], edx
.next_sprite:
    db 0x0f, 0xbf, 0x1c, 0x5d  ; movsx ebx, word [ebx*2 + NEXT_SECTOR_SPRITE]
    dd NEXT_SECTOR_SPRITE
    jmp near .check_sprite_index
.next_sprite_sector:
    inc eax
.check_sprite_sector:
    movsx edx, word [QUEUE_COUNT]
    cmp eax, edx
    jl near .visit_sprite_sector
    add esp, 0x58
    jmp near RETURN_POP_16
