bits 32

%include "clip_lines.inc"

%define WALLS (SECTORS + 0x8000)
%define CLIP_WALL (SECTOR_QUEUE + 0xa68)
%define NEXT_SECTOR_SPRITE (SPRITES - 0x14300)
%define TILE_HEIGHT (SPRITES - 0xe300)
%define SECTOR_SPRITE_HEAD (MAP_VERSION + 0x8a)
%define STEP_HEIGHT (MAP_VERSION + 0x2c)
%define RETURN_POP_24 (-0x66c)

; Collect blocking walls and sprites around the intended movement.
build_clip_lines:
    push esi
    push edi
    push ebp
    sub esp, 0x54
    push eax
    push edx
    push ebx
    push ecx
    xor edx, edx
    mov [CLIP_COUNT], dx
    mov edx, ecx
    lea edi, [eax + ecx]
    sar edi, 1
    mov esi, [esp + 0x8]
    mov ebx, [esp + 0x74]
    add esi, ebx
    sar esi, 1
    sub edx, eax
    imul edx, edx
    mov eax, ebx
    sub eax, [esp + 0x8]
    imul eax, eax
    add eax, edx
    or eax, eax
    jz short .set_bounds
    jns short .distance_bits
    neg eax
.distance_bits:
    bsr ecx, eax
    cmp ecx, 0xb
    jnl short .scale_distance
    mov eax, [eax*4 + SQRT_TABLE]
    shr eax, 0xa
    jmp near .set_bounds
.scale_distance:
    sub cl, 0x9
    and cl, 0xfe
    shr eax, cl
    mov eax, [eax*4 + SQRT_TABLE]
    shr cl, 1
    shl eax, cl
    shr eax, 0xa

    ; Set the search bounds around the midpoint of the movement.
.set_bounds:
    add eax, [esp + 0x7c]
    add eax, 0x8
    mov [esp + 0x48], eax
    mov eax, edi
    mov ebx, [esp + 0x48]
    sub eax, ebx
    mov [esp + 0x44], eax
    mov eax, esi
    sub eax, ebx
    mov [esp + 0x3c], eax
    lea eax, [ebx + edi]
    mov [esp + 0x38], eax
    lea eax, [ebx + esi]
    mov [esp + 0x40], eax
    xor ebx, ebx
    mov [esp + 0x54], ebx
    mov [QUEUE_COUNT], bx
    mov eax, [esp + 0x78]
    mov [SECTOR_QUEUE], ax
    mov word [QUEUE_COUNT], 0x1

    ; Visit reachable sectors and collect blocking walls.
.check_queue:
    mov eax, [esp + 0x54]
    cmp ax, [QUEUE_COUNT]
    jnl near .begin_wall_caps
    cwde
    db 0x0F, 0xBF, 0x04, 0x45  ; movsx eax, word [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    shl eax, 0x5
    mov di, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, edi
    dec eax
    mov [esp + 0x5c], eax
    jmp near .check_wall_index
.read_wall:
    movsx ebx, di
    shl ebx, 0x5
    mov edx, [ebx + WALLS]
    mov eax, [ebx + WALLS + 4]
    movsx esi, word [ebx + WALLS + 8]
    shl esi, 0x5
    mov ebx, [esi + WALLS]
    mov esi, [esi + WALLS + 4]
    mov ecx, edx
    mov ebp, [esp + 0xc]
    sub ecx, ebp
    mov [esp + 0x10], ecx
    mov ecx, esi
    sub ecx, [esp + 0x8]
    mov ebp, [esp + 0x10]
    imul ebp, ecx
    mov [esp + 0x14], ebp
    mov ecx, ebx
    mov ebp, [esp + 0xc]
    sub ecx, ebp
    mov [esp + 0x10], ecx
    mov ecx, eax
    sub ecx, [esp + 0x8]
    imul ecx, [esp + 0x10]
    cmp ecx, [esp + 0x14]
    jg near .next_wall
    xor ecx, ecx
    mov [esp + 0x50], ecx
    mov ecx, [esp + 0x44]
    cmp edx, ecx
    jnl short .check_right
    cmp ebx, ecx
    jnl short .check_right
    mov dword [esp + 0x50], 0x1
.check_right:
    mov ecx, [esp + 0x38]
    cmp edx, ecx
    jng short .check_top
    cmp ebx, ecx
    jng short .check_top
    mov dword [esp + 0x50], 0x1
.check_top:
    mov ecx, [esp + 0x3c]
    cmp eax, ecx
    jnl short .check_bottom
    cmp esi, ecx
    jnl short .check_bottom
    mov dword [esp + 0x50], 0x1
.check_bottom:
    mov ecx, [esp + 0x40]
    cmp eax, ecx
    jng short .test_wall_side
    cmp esi, ecx
    jng short .test_wall_side
    mov dword [esp + 0x50], 0x1
.test_wall_side:
    mov ecx, esi
    sub ecx, eax
    mov ebp, [esp + 0x3c]
    sub ebp, eax
    mov [esp + 0x28], ebp
    mov ebp, ebx
    sub ebp, edx
    mov [esp + 0x34], ebp
    mov ebp, [esp + 0x40]
    sub ebp, eax
    mov [esp + 0x24], ebp
    mov ebp, [esp + 0x34]
    imul ebp, [esp + 0x28]
    mov [esp + 0x2c], ebp
    mov ebp, [esp + 0x34]
    imul ebp, [esp + 0x24]
    mov [esp + 0x30], ebp
    cmp esi, eax
    jng short .check_descending_x
    mov ebp, [esp + 0x38]
    sub ebp, edx
    imul ecx, ebp
    cmp ebx, edx
    jng short .check_ascending_y
    mov ebp, [esp + 0x2c]
    sub ebp, ecx
    test ebp, ebp
    jl short .check_portal
    jmp near .next_wall
.check_ascending_y:
    mov ebp, [esp + 0x30]
    sub ebp, ecx
    test ebp, ebp
    jl short .check_portal
    jmp near .next_wall
.check_descending_x:
    mov ebp, [esp + 0x44]
    sub ebp, edx
    imul ecx, ebp
    cmp ebx, edx
    jng short .check_descending_y
    mov ebp, [esp + 0x2c]
    sub ebp, ecx
    test ebp, ebp
    jl short .check_portal
    jmp near .next_wall
.check_descending_y:
    mov ebp, [esp + 0x30]
    sub ebp, ecx
    test ebp, ebp
    jnl near .next_wall

    ; Test the wall flags and the vertical clearance through its portal.
.check_portal:
    mov ecx, [esp + 0x50]
    test cx, cx
    jnz near .next_wall
    mov [esp + 0x58], ecx
    movsx ecx, di
    shl ecx, 0x5
    movsx ecx, word [ecx + WALLS + 20]
    cmp ecx, 0xffffffffffffffff
    jnz short .check_wall_mode
    mov dword [esp + 0x58], 0x1
.check_wall_mode:
    mov cl, [esp + 0x88]
    test cl, cl
    jz short .check_solid_wall
    cmp cl, 0x2
    jnz short .check_masked_wall
.check_solid_wall:
    movsx ebp, di
    shl ebp, 0x5
    mov cl, [ebp + WALLS + 10]
    and cl, 0x1
    test cl, cl
    jna short .check_masked_wall
    mov dword [esp + 0x58], 0x1
.check_masked_wall:
    cmp byte [esp + 0x88], 0x1
    jnz short .check_vertical_clearance
    movsx ebp, di
    shl ebp, 0x5
    mov cl, [ebp + WALLS + 10]
    and cl, 0x40
    test cl, cl
    jna short .check_vertical_clearance
    mov dword [esp + 0x58], 0x1
.check_vertical_clearance:
    cmp word [IGNORE_PORTAL_HEIGHT], 0x0
    jnz near .check_blocking
    movsx ecx, di
    shl ecx, 0x5
    movsx ecx, word [ecx + WALLS + 20]
    shl ecx, 0x5
    test byte [ecx + SECTORS + 4], 0x1
    jnz short .check_floor_clearance
    mov ebp, [esp + 0x80]
    dec ebp
    mov ecx, [ecx + SECTORS + 8]
    add ecx, ebp
    cmp ecx, [esp + 0x4]
    jl short .check_floor_clearance
    mov dword [esp + 0x58], 0x1
.check_floor_clearance:
    movsx ecx, di
    shl ecx, 0x5
    movsx ecx, word [ecx + WALLS + 20]
    shl ecx, 0x5
    test byte [ecx + SECTORS + 16], 0x1
    jnz short .check_blocking
    mov ebp, [esp + 0x84]
    dec ebp
    mov ecx, [ecx + SECTORS + 20]
    sub ecx, ebp
    cmp ecx, [esp + 0x4]
    jg short .check_step_height
    mov dword [esp + 0x58], 0x1
.check_step_height:
    cmp byte [esp + 0x88], 0x2
    jnz short .check_blocking
    movsx ecx, di
    shl ecx, 0x5
    movsx ecx, word [ecx + WALLS + 20]
    shl ecx, 0x5
    mov ebp, [esp + 0x4]
    add ebp, [STEP_HEIGHT]
    cmp ebp, [ecx + SECTORS + 20]
    jl short .offset_wall
.check_blocking:
    cmp word [esp + 0x58], 0x1
    jnz near .consider_neighbor

    ; Offset the blocking wall by the requested clearance.
.offset_wall:
    cmp ebx, edx
    jng short .offset_wall_y_down
    mov ecx, [esp + 0x7c]
    add eax, ecx
    add esi, ecx
    jmp short .check_wall_x_offset
.offset_wall_y_down:
    mov ecx, [esp + 0x7c]
    sub eax, ecx
    sub esi, ecx
.check_wall_x_offset:
    cmp esi, eax
    jng short .offset_wall_x_up
    mov ecx, [esp + 0x7c]
    sub edx, ecx
    sub ebx, ecx
    jmp short .save_wall_line
.offset_wall_x_up:
    mov ecx, [esp + 0x7c]
    add edx, ecx
    add ebx, ecx
.save_wall_line:
    movsx ebp, word [CLIP_COUNT]
    mov [ebp*4 + CLIP_X1], edx
    mov [ebp*4 + CLIP_Y1], eax
    mov [ebp*4 + CLIP_X2], ebx
    mov [ebp*4 + CLIP_Y2], esi
    db 0x66, 0x89, 0x3C, 0x6D  ; mov [ebp*2 + CLIP_WALL], di
    dd CLIP_WALL
    mov edx, edi
    sub dh, 0x80
    db 0x66, 0x89, 0x14, 0x6D  ; mov [ebp*2 + CLIP_OBJECT], dx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    jmp short .next_wall

    ; Enqueue the neighboring sector once if the portal is passable.
.consider_neighbor:
    xor esi, esi
    mov [esp + 0x50], esi
    xor ebx, ebx
    jmp short .check_sector_index
.compare_queued_sector:
    movsx edx, di
    shl edx, 0x5
    movsx eax, bx
    mov dx, [edx + WALLS + 20]
    db 0x66, 0x3B, 0x14, 0x45  ; cmp dx, [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    jz short .next_wall
    inc ebx
.check_sector_index:
    mov dx, [QUEUE_COUNT]
    cmp bx, dx
    jl short .compare_queued_sector
    cmp word [esp + 0x50], 0x0
    jnz short .next_wall
    movsx eax, di
    shl eax, 0x5
    mov ebx, edx
    movsx edx, dx
    mov ax, [eax + WALLS + 20]
    db 0x66, 0x89, 0x04, 0x55  ; mov [edx*2 + SECTOR_QUEUE], ax
    dd SECTOR_QUEUE
    inc ebx
    mov [QUEUE_COUNT], bx
.next_wall:
    inc edi
.check_wall_index:
    cmp di, [esp + 0x5c]
    jng near .read_wall
    inc dword [esp + 0x54]
    jmp near .check_queue

    ; Add clearance lines at the endpoints of the collected walls.
.begin_wall_caps:
    mov ax, [CLIP_COUNT]
    mov [esp + 0x60], eax
    xor edi, edi
    jmp near .check_wall_caps
.read_wall_for_caps:
    movsx eax, di
    db 0x66, 0x8B, 0x04, 0x45  ; mov ax, [eax*2 + CLIP_WALL]
    dd CLIP_WALL
    mov [esp + 0x4c], eax
    movsx ebx, ax
    shl ebx, 0x5
    mov edx, [ebx + WALLS]
    mov eax, [ebx + WALLS + 4]
    movsx esi, word [ebx + WALLS + 8]
    shl esi, 0x5
    mov ebx, [esi + WALLS]
    mov esi, [esi + WALLS + 4]
    mov ecx, [esp + 0x7c]
    add ecx, eax
    mov [esp + 0x20], ecx
    mov ecx, eax
    mov ebp, [esp + 0x7c]
    sub ecx, ebp
    mov [esp + 0x18], ecx
    mov ecx, [esp]
    cmp ecx, [esp + 0xc]
    jng short .reverse_start_x_cap
    mov ecx, edx
    mov ebp, [esp + 0x7c]
    sub ecx, ebp
    mov [esp + 0x14], ecx
    movsx ecx, word [CLIP_COUNT]
    mov ebp, [esp + 0x14]
    mov [ecx*4 + CLIP_X1], ebp
    mov ebp, [esp + 0x18]
    mov [ecx*4 + CLIP_Y1], ebp
    mov ebp, [esp + 0x14]
    mov [ecx*4 + CLIP_X2], ebp
    mov ebp, [esp + 0x20]
    jmp short .save_start_x_cap
.reverse_start_x_cap:
    mov ecx, [esp + 0x7c]
    add ecx, edx
    mov [esp + 0x14], ecx
    movsx ecx, word [CLIP_COUNT]
    mov ebp, [esp + 0x14]
    mov [ecx*4 + CLIP_X1], ebp
    mov ebp, [esp + 0x20]
    mov [ecx*4 + CLIP_Y1], ebp
    mov ebp, [esp + 0x14]
    mov [ecx*4 + CLIP_X2], ebp
    mov ebp, [esp + 0x18]
.save_start_x_cap:
    mov [ecx*4 + CLIP_Y2], ebp
    mov ecx, [esp + 0x4c]
    sub ch, 0x80
    movsx ebp, word [CLIP_COUNT]
    db 0x66, 0x89, 0x0C, 0x6D  ; mov [ebp*2 + CLIP_OBJECT], cx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    mov ecx, [esp + 0x7c]
    add ecx, edx
    mov ebp, [esp + 0x7c]
    sub edx, ebp
    mov [esp + 0x1c], edx
    mov edx, [esp + 0x74]
    cmp edx, [esp + 0x8]
    jng short .reverse_end_x_cap
    movsx edx, word [CLIP_COUNT]
    mov [edx*4 + CLIP_X1], ecx
    mov ecx, [esp + 0x7c]
    sub eax, ecx
    mov [edx*4 + CLIP_Y1], eax
    mov ecx, [esp + 0x1c]
    jmp short .save_end_x_cap
.reverse_end_x_cap:
    movsx edx, word [CLIP_COUNT]
    mov ebp, [esp + 0x1c]
    mov [edx*4 + CLIP_X1], ebp
    mov ebp, [esp + 0x7c]
    add eax, ebp
    mov [edx*4 + CLIP_Y1], eax
.save_end_x_cap:
    mov [edx*4 + CLIP_X2], ecx
    mov [edx*4 + CLIP_Y2], eax
    mov edx, [esp + 0x4c]
    sub dh, 0x80
    movsx eax, word [CLIP_COUNT]
    db 0x66, 0x89, 0x14, 0x45  ; mov [eax*2 + CLIP_OBJECT], dx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    mov edx, [esp + 0x7c]
    add edx, esi
    mov ecx, esi
    sub ecx, [esp + 0x7c]
    mov eax, [esp]
    cmp eax, [esp + 0xc]
    jng short .reverse_start_y_cap
    mov ebp, ebx
    sub ebp, [esp + 0x7c]
    movsx eax, word [CLIP_COUNT]
    mov [eax*4 + CLIP_X1], ebp
    mov [eax*4 + CLIP_Y1], ecx
    mov [eax*4 + CLIP_X2], ebp
    mov [eax*4 + CLIP_Y2], edx
    jmp short .save_start_y_cap
.reverse_start_y_cap:
    mov ebp, [esp + 0x7c]
    add ebp, ebx
    movsx eax, word [CLIP_COUNT]
    mov [eax*4 + CLIP_X1], ebp
    mov [eax*4 + CLIP_Y1], edx
    mov [eax*4 + CLIP_X2], ebp
    mov [eax*4 + CLIP_Y2], ecx
.save_start_y_cap:
    mov edx, [esp + 0x4c]
    sub dh, 0x80
    movsx eax, word [CLIP_COUNT]
    db 0x66, 0x89, 0x14, 0x45  ; mov [eax*2 + CLIP_OBJECT], dx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    mov edx, [esp + 0x7c]
    add edx, ebx
    mov ecx, [esp + 0x7c]
    sub ebx, ecx
    mov eax, [esp + 0x74]
    cmp eax, [esp + 0x8]
    jng short .reverse_end_y_cap
    movsx eax, word [CLIP_COUNT]
    mov [eax*4 + CLIP_X1], edx
    sub esi, ecx
    mov [eax*4 + CLIP_Y1], esi
    mov [eax*4 + CLIP_X2], ebx
    jmp short .save_end_y_cap
.reverse_end_y_cap:
    movsx eax, word [CLIP_COUNT]
    mov [eax*4 + CLIP_X1], ebx
    add esi, ecx
    mov [eax*4 + CLIP_Y1], esi
    mov [eax*4 + CLIP_X2], edx
.save_end_y_cap:
    mov [eax*4 + CLIP_Y2], esi
    mov edx, [esp + 0x4c]
    sub dh, 0x80
    movsx eax, word [CLIP_COUNT]
    db 0x66, 0x89, 0x14, 0x45  ; mov [eax*2 + CLIP_OBJECT], dx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    inc edi
.check_wall_caps:
    cmp di, [esp + 0x60]
    jl near .read_wall_for_caps
    xor ebx, ebx
    jmp near .check_sprite_sector
.read_sprite_sector:
    movsx eax, bx
    db 0x0F, 0xBF, 0x04, 0x45  ; movsx eax, word [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    db 0x66, 0x8B, 0x04, 0x45  ; mov ax, [eax*2 + SECTOR_SPRITE_HEAD]
    dd SECTOR_SPRITE_HEAD
.read_sprite:
    mov [esp + 0x4c], eax
    movsx eax, word [esp + 0x4c]
    cmp eax, 0xffffffffffffffff
    jz near .next_sprite_sector
    mov edx, eax
    shl eax, 0x2
    add eax, edx
    shl eax, 0x3
    mov dl, [eax + SPRITES + 12]
    and dl, 0x1
    test dl, dl
    jna near .next_sprite
    mov edx, [esp + 0x44]
    mov esi, [esp + 0x48]
    sub edx, esi
    mov edi, [eax + SPRITES]
    cmp edx, edi
    jg near .next_sprite
    mov edx, [esp + 0x38]
    add edx, esi
    cmp edx, edi
    jl near .next_sprite
    mov edx, [esp + 0x3c]
    sub edx, esi
    mov edi, [eax + SPRITES + 4]
    cmp edx, edi
    jg near .next_sprite
    mov edx, [esp + 0x40]
    add edx, esi
    cmp edx, edi
    jl near .next_sprite

    ; Reject sprites that do not overlap the requested height.
    mov esi, [eax + SPRITES + 8]
    add esi, [esp + 0x80]
    movsx edx, word [eax + SPRITES + 16]
    db 0x0F, 0xBF, 0x0C, 0x55  ; movsx ecx, word [edx*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    xor edx, edx
    mov dl, [eax + SPRITES + 15]
    imul ecx, edx
    shl ecx, 0x2
    mov edx, [eax + SPRITES + 8]
    sub edx, [esp + 0x84]
    sub edx, ecx
    mov ecx, [esp + 0x4]
    cmp esi, ecx
    jl near .next_sprite
    cmp edx, ecx
    jg near .next_sprite
    mov edx, [eax + SPRITES]
    mov eax, [eax + SPRITES + 4]
    mov esi, [esp + 0x7c]
    add esi, esi
    lea edi, [eax + esi]
    mov ebp, eax
    sub ebp, esi
    mov ecx, [esp]
    cmp ecx, [esp + 0xc]
    jng short .reverse_sprite_x
    mov ecx, edx
    sub ecx, esi
    movsx esi, word [CLIP_COUNT]
    mov [esi*4 + CLIP_X1], ecx
    mov [esi*4 + CLIP_Y1], ebp
    mov [esi*4 + CLIP_X2], ecx
    mov [esi*4 + CLIP_Y2], edi
    jmp short .save_sprite_x
.reverse_sprite_x:
    lea ecx, [edx + esi]
    movsx esi, word [CLIP_COUNT]
    mov [esi*4 + CLIP_X1], ecx
    mov [esi*4 + CLIP_Y1], edi
    mov [esi*4 + CLIP_X2], ecx
    mov [esi*4 + CLIP_Y2], ebp
.save_sprite_x:
    mov esi, [esp + 0x4c]
    add esi, 0xc000
    movsx ecx, word [CLIP_COUNT]
    db 0x66, 0x89, 0x34, 0x4d  ; mov [ecx*2 + CLIP_OBJECT], si
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
    mov ecx, [esp + 0x7c]
    add ecx, ecx
    lea edi, [edx + ecx]
    mov esi, edx
    sub esi, ecx
    mov edx, [esp + 0x74]
    cmp edx, [esp + 0x8]
    jng short .reverse_sprite_y
    movsx edx, word [CLIP_COUNT]
    mov [edx*4 + CLIP_X1], edi
    sub eax, ecx
    mov [edx*4 + CLIP_Y1], eax
    mov [edx*4 + CLIP_X2], esi
    jmp short .save_sprite_y
.reverse_sprite_y:
    movsx edx, word [CLIP_COUNT]
    mov [edx*4 + CLIP_X1], esi
    add eax, ecx
    mov [edx*4 + CLIP_Y1], eax
    mov [edx*4 + CLIP_X2], edi
.save_sprite_y:
    mov [edx*4 + CLIP_Y2], eax
    mov edx, [esp + 0x4c]
    sub dh, 0x40
    movsx eax, word [CLIP_COUNT]
    db 0x66, 0x89, 0x14, 0x45  ; mov [eax*2 + CLIP_OBJECT], dx
    dd CLIP_OBJECT
    inc word [CLIP_COUNT]
.next_sprite:
    movsx eax, word [esp + 0x4c]
    db 0x66, 0x8B, 0x04, 0x45  ; mov ax, [eax*2 + NEXT_SECTOR_SPRITE]
    dd NEXT_SECTOR_SPRITE
    jmp near .read_sprite
.next_sprite_sector:
    inc ebx
.check_sprite_sector:
    cmp bx, [QUEUE_COUNT]
    jl near .read_sprite_sector
    add esp, 0x64
    jmp near RETURN_POP_24
