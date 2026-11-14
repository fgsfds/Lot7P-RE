bits 32

%define WALLS (SECTORS + 0x8000)
%define SINE_TABLE (SPRITES - 0x1100)
%define NEXT_SECTOR_SPRITE (SPRITES - 0x14300)
%define SCREEN_HEIGHT (MAP_VERSION - 0x5a4)
%define VIDEO_OFFSET (SCREEN_HEIGHT + 4)
%define HIGHLIGHT_STATE (MAP_VERSION + 0x40)
%define SECTOR_SPRITE_HEAD (MAP_VERSION + 0x8a)
%define WALL_VISIBILITY (SECTOR_VISIBILITY + 0x200)
%define MAP_HIGHLIGHT_MODE (SECTOR_COUNT - 0x28)
%define SELECTED_WALL (SECTOR_COUNT - 0x26)
%define SELECTED_SPRITE (SECTOR_COUNT - 0x24)
%define WALL_COUNT (SECTOR_COUNT - 2)
%define VGA_GRAPHICS_INDEX 0x3ce
%define VGA_GRAPHICS_DATA 0x3cf
%define VGA_FRAMEBUFFER 0xa0000

; Targets relative to the entry in the original code object.
%define CLEAR_PLANAR_SCREEN (-0x31f)
%define DRAW_MAP_GRID (-0x2ce)
%define DRAW_VGA_LINE (-0xabd)
%define RETURN_POP_4 (-0x6df3)

; Emit one inline marker pixel in the original VGA instruction order.
%macro marker_pixel 1
    lea edi, [ebx + %1]
    mov cx, di
    and cl, 7
    xor cl, 7
    mov ah, 1
    shl ah, cl
    mov dx, VGA_GRAPHICS_INDEX
    mov al, 8
    out dx, ax
    shr edi, 3
    mov al, [edi + VGA_FRAMEBUFFER]
    mov [edi + VGA_FRAMEBUFFER], al
%endmacro

; Draw discovered walls, sprite markers, and the viewer on the planar map.
draw_automap:
    push esi
    push edi
    push ebp
    sub esp, 0x34
    push eax
    push edx
    push ebx
    push ecx
    cmp dword [SAVED_MODE_HEIGHT], 0xc8
    jz near .return
    cmp word [MAP_DRAW_MODE], 0x0
    jnz short .begin_walls
    call CLEAR_PLANAR_SCREEN
    movsx eax, word [esp + 0x54]
    push eax
    movsx ebx, bx
    mov eax, [esp + 0x10]
    mov edx, [esp + 0xc]
    call DRAW_MAP_GRID
.begin_walls:
    xor ebx, ebx
    mov [esp + 0x34], ebx
    jmp near .check_wall_count
.visit_wall:
    xor bl, bl
    mov esi, ecx
    shl esi, 0x5
    cmp word [MAP_DRAW_MODE], 0x0
    jnz short .check_other_wall
    mov eax, [esp + 0x34]
    sar eax, 0x3
    mov al, [eax + WALL_VISIBILITY]
    and eax, 0xff
    mov ecx, [esp + 0x34]
    and ecx, 0x7
    mov edx, 0x1
    shl edx, cl
    and eax, edx
    test eax, eax
    jng near .next_wall
    movsx esi, word [esi + WALLS + 22]
    test esi, esi
    jl short .check_wall_visible
    cmp esi, [esp + 0x34]
    jnl short .check_wall_visible
    mov eax, esi
    sar eax, 0x3
    mov al, [eax + WALL_VISIBILITY]
    and eax, 0xff
    mov ecx, esi
    and ecx, 0x7
    mov edx, 0x1
    shl edx, cl
    and eax, edx
    test eax, eax
    jng short .check_wall_visible
    jmp near .next_wall
.check_other_wall:
    movsx esi, word [esi + WALLS + 22]
    test esi, esi
    jl short .check_wall_visible
    cmp esi, [esp + 0x34]
    jl near .next_wall
.check_wall_visible:
    test bl, bl
    jnz near .next_wall
    mov eax, [esp + 0x34]
    shl eax, 0x5
    movsx edx, word [eax + WALLS + 22]
    cmp edx, 0xffffffffffffffff
    jnz short .portal_color
    mov byte [esp + 0x40], 0x7
    movsx eax, word [SELECTED_WALL]
    cmp eax, [esp + 0x34]
    jnz near .project_wall
    mov al, [HIGHLIGHT_STATE]
    and al, 0x2
    shl al, 0x2
    add al, 0x7
    mov [esp + 0x40], al
    jmp short .project_wall
.portal_color:
    mov byte [esp + 0x40], 0x4
    mov al, [eax + WALLS + 10]
    and al, 0x1
    test al, al
    jna short .check_masked_flag
    mov byte [esp + 0x40], 0x5
.check_masked_flag:
    mov eax, [esp + 0x34]
    shl eax, 0x5
    mov al, [eax + WALLS + 10]
    and al, 0x40
    test al, al
    jna short .check_selected_wall
    mov byte [esp + 0x40], 0x85
.check_selected_wall:
    movsx eax, word [SELECTED_WALL]
    mov edx, [esp + 0x34]
    cmp eax, edx
    jz short .highlight_wall
    cmp word [SELECTED_WALL], 0x0
    jl short .project_wall
    shl eax, 0x5
    movsx eax, word [eax + WALLS + 22]
    cmp eax, edx
    jnz short .project_wall
.highlight_wall:
    mov al, [HIGHLIGHT_STATE]
    and al, 0x2
    shl al, 0x2
    add [esp + 0x40], al
.project_wall:
    mov esi, [esp + 0x34]
    shl esi, 0x5
    mov eax, [esi + WALLS]
    mov edi, [esp + 0xc]
    sub eax, edi
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x28], eax
    mov [esp + 0x24], eax
    mov eax, [esi + WALLS + 4]
    mov ebp, [esp + 0x8]
    sub eax, ebp
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x18], eax
    mov [esp + 0x20], eax
    movsx eax, word [esi + WALLS + 8]
    shl eax, 0x5
    mov eax, [eax + WALLS]
    sub eax, edi
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x2c], eax
    movsx eax, word [esi + WALLS + 8]
    shl eax, 0x5
    mov eax, [eax + WALLS + 4]
    sub eax, ebp
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x10], eax
    mov edi, [esp + 0x28]
    add edi, 0x140
    mov ebp, [esp + 0x2c]
    add ebp, 0x140
    mov eax, [esp + 0x18]
    add eax, 0xc8
    mov [esp + 0x30], eax
    mov esi, [esp + 0x10]
    add esi, 0xc8
    mov ch, [esp + 0x40]
    cmp ch, 0x10
    jc near .draw_wall_line
    mov al, ch
    sub al, 0x80
    and eax, 0xff
    mov [esp + 0x14], eax
    push eax
    mov ebx, [esp + 0x30]
    add ebx, 0x141
    mov eax, [esp + 0x2c]
    add eax, 0x141
    mov edx, [esp + 0x34]
    mov ecx, esi
    call DRAW_VGA_LINE
    mov eax, [esp + 0x14]
    push eax
    mov ebx, [esp + 0x30]
    add ebx, 0x13f
    mov eax, [esp + 0x2c]
    add eax, 0x13f
    mov edx, [esp + 0x34]
    mov ecx, esi
    call DRAW_VGA_LINE
    mov edx, [esp + 0x14]
    push edx
    mov ecx, [esp + 0x14]
    add ecx, 0xc9
    mov edx, [esp + 0x1c]
    add edx, 0xc9
    mov eax, edi
    mov ebx, ebp
    call DRAW_VGA_LINE
    mov ebx, [esp + 0x14]
    push ebx
    mov ecx, [esp + 0x14]
    add ecx, 0xc7
    mov edx, [esp + 0x1c]
    add edx, 0xc7
    mov eax, edi
    mov ebx, ebp
    call DRAW_VGA_LINE
    push dword 0xd
    jmp short .check_wall_marker
.draw_wall_line:
    xor eax, eax
    mov al, ch
    push eax
.check_wall_marker:
    mov eax, edi
    mov edx, [esp + 0x34]
    mov ebx, ebp
    mov ecx, esi
    call DRAW_VGA_LINE
    cmp dword [esp], 0x100
    jl near .next_wall
    mov di, [MAP_DRAW_MODE]
    cmp di, 0x1
    jnz near .next_wall
    mov eax, [esp + 0x24]
    add eax, 0x140
    cmp eax, 0x2
    jl near .next_wall
    cmp eax, 0x27d
    jg near .next_wall
    mov eax, [esp + 0x20]
    add eax, 0xc8
    cmp eax, 0x2
    jl near .next_wall
    mov edx, [SCREEN_HEIGHT]
    sub edx, 0x3
    cmp eax, edx
    jg near .next_wall
    mov byte [esp + 0x40], 0x2
    movsx eax, word [SELECTED_SPRITE]
    mov bl, [HIGHLIGHT_STATE]
    and bl, 0x2
    shl bl, 0x2
    add bl, 0x2
    mov esi, [esp + 0x34]
    cmp eax, esi
    jz short .save_marker_color
    cmp word [MAP_HIGHLIGHT_MODE], 0x0
    jng short .draw_wall_marker
    cmp di, di
    jnz short .draw_wall_marker
    mov eax, esi
    sar eax, 0x3
    mov al, [eax + WALL_VISIBILITY]
    and eax, 0xff
    mov ecx, esi
    and ecx, 0x7
    mov edx, 0x1
    shl edx, cl
    and eax, edx
    test eax, eax
    jng short .draw_wall_marker
.save_marker_color:
    mov [esp + 0x40], bl
.draw_wall_marker:
    mov edx, [esp + 0x20]
    add edx, 0xc8
    mov eax, edx
    shl eax, 0x2
    add edx, eax
    shl edx, 0x7
    mov eax, [esp + 0x24]
    add eax, 0x140
    add eax, edx
    mov ebx, [VIDEO_OFFSET]
    add ebx, eax
    xor eax, eax
    mov al, [esp + 0x40]
    mov dx, VGA_GRAPHICS_INDEX
    shl ax, 0x8
    out dx, ax
    marker_pixel -0x502
    marker_pixel -0x501
    marker_pixel -0x500
    marker_pixel -0x4ff
    marker_pixel -0x4fe
    marker_pixel 0x4fe
    marker_pixel 0x4ff
    marker_pixel 0x500
    marker_pixel 0x501
    marker_pixel 0x502
    marker_pixel -0x282
    marker_pixel -0x2
    marker_pixel 0x27e
    marker_pixel -0x27e
    marker_pixel 0x2
    marker_pixel 0x282
.next_wall:
    inc dword [esp + 0x34]
.check_wall_count:
    movsx eax, word [WALL_COUNT]
    mov ecx, [esp + 0x34]
    cmp eax, ecx
    jg near .visit_wall
    cmp dword [esp], 0x100
    jnl short .begin_sectors
    cmp word [MAP_DRAW_MODE], 0x0
    jnz near .draw_view_marker
.begin_sectors:
    xor edi, edi
    mov [esp + 0x34], edi
    jmp near .check_sector_count
.visit_sector:
    db 0x0f, 0xbf, 0x34, 0x6d  ; movsx esi, word [ebp*2 + SECTOR_SPRITE_HEAD]
    dd SECTOR_SPRITE_HEAD
.check_sprite_index:
    cmp esi, 0xffffffffffffffff
    jz near .next_sector
    cmp word [MAP_DRAW_MODE], 0x1
    jz short .check_sprite_visible
    mov eax, esi
    sar eax, 0x3
    xor edx, edx
    mov dl, [eax + SECTOR_VISIBILITY]
    mov ecx, esi
    and ecx, 0x7
    mov eax, 0x1
    shl eax, cl
    and eax, edx
    test eax, eax
    jng near .next_sprite
.check_sprite_visible:
    mov byte [esp + 0x40], 0x3
    mov ebx, esi
    shl ebx, 0x2
    add ebx, esi
    mov al, [ebx*8 + SPRITES + 12]
    and al, 0x1
    test al, al
    jna short .check_sprite_mode
    mov byte [esp + 0x40], 0x5
.check_sprite_mode:
    mov cx, [MAP_DRAW_MODE]
    cmp cx, 0x1
    jnz short .project_sprite
    movsx edx, word [SELECTED_SPRITE]
    lea eax, [esi + 0x1000]
    mov bl, [HIGHLIGHT_STATE]
    and bl, 0x2
    shl bl, 0x2
    add bl, [esp + 0x40]
    cmp eax, edx
    jz short .save_sprite_color
    cmp word [MAP_HIGHLIGHT_MODE], 0x0
    jng short .project_sprite
    cmp cx, cx
    jnz short .project_sprite
    mov eax, esi
    sar eax, 0x3
    mov al, [eax + SECTOR_VISIBILITY]
    and eax, 0xff
    mov ecx, esi
    and ecx, 0x7
    mov edx, 0x1
    shl edx, cl
    and eax, edx
    test eax, eax
    jng short .project_sprite
.save_sprite_color:
    mov [esp + 0x40], bl
.project_sprite:
    mov ebp, esi
    shl ebp, 0x2
    add ebp, esi
    shl ebp, 0x3
    mov eax, [ebp + SPRITES]
    sub eax, [esp + 0xc]
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
    mov eax, [ebp + SPRITES + 4]
    sub eax, [esp + 0x8]
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add edi, 0x140
    mov [esp + 0x3c], edi
    cmp edi, 0x2
    jl near .next_sprite
    cmp edi, 0x27d
    jg near .next_sprite
    add eax, 0xc8
    mov [esp + 0x1c], eax
    cmp eax, 0x2
    jl near .next_sprite
    mov eax, [SCREEN_HEIGHT]
    sub eax, 0x3
    mov edx, [esp + 0x1c]
    cmp eax, edx
    jl near .next_sprite
    mov eax, edx
    mov ebx, edx
    shl ebx, 0x2
    add ebx, edx
    shl ebx, 0x7
    add ebx, edi
    add ebx, [VIDEO_OFFSET]
    xor eax, edx
    mov al, [esp + 0x40]
    mov [esp + 0x38], eax
    mov dx, VGA_GRAPHICS_INDEX
    shl ax, 0x8
    out dx, ax
    marker_pixel -0x501
    marker_pixel -0x500
    marker_pixel -0x4ff
    marker_pixel 0x4ff
    marker_pixel 0x500
    marker_pixel 0x501
    marker_pixel -0x282
    marker_pixel -0x2
    marker_pixel 0x27e
    marker_pixel -0x27e
    marker_pixel 0x2
    marker_pixel 0x282
    marker_pixel 0x281
    marker_pixel 0x27f
    marker_pixel -0x27f
    marker_pixel -0x281
    movsx eax, word [ebp + SPRITES + 18]
    add eax, 0xa00
    and eax, 0x7ff
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SINE_TABLE]
    dd SINE_TABLE
    cwde
    mov ebx, [esp]
    mov ecx, 0xb
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov ebx, 0x300
    sar edx, 0x1f
    idiv ebx
    mov edi, eax
    movsx eax, word [ebp + SPRITES + 18]
    add eax, 0x800
    and eax, 0x7ff
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SINE_TABLE]
    dd SINE_TABLE
    cwde
    mov ebx, [esp]
    mov ecx, 0xb
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov ebx, 0x300
    sar edx, 0x1f
    idiv ebx
    mov ebp, [esp + 0x38]
    push ebp
    mov ecx, [esp + 0x20]
    add ecx, eax
    mov ebx, [esp + 0x40]
    add ebx, edi
    mov eax, [esp + 0x40]
    mov edx, [esp + 0x20]
    call DRAW_VGA_LINE
.next_sprite:
    db 0x0f, 0xbf, 0x34, 0x75  ; movsx esi, word [esi*2 + NEXT_SECTOR_SPRITE]
    dd NEXT_SECTOR_SPRITE
    jmp near .check_sprite_index
.next_sector:
    inc dword [esp + 0x34]
.check_sector_count:
    movsx eax, word [SECTOR_COUNT]
    mov ebp, [esp + 0x34]
    cmp eax, ebp
    jg near .visit_sector
.draw_view_marker:
    movsx esi, word [esp + 0x4]
    lea eax, [esi + 0xa00]
    and eax, 0x7ff
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SINE_TABLE]
    dd SINE_TABLE
    cwde
    mov ebx, [esp]
    mov ecx, 0xb
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov ebx, 0x300
    sar edx, 0x1f
    idiv ebx
    mov [esp + 0x24], eax
    lea eax, [esi + 0x800]
    and eax, 0x7ff
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SINE_TABLE]
    dd SINE_TABLE
    cwde
    mov ebx, [esp]
    mov ecx, 0xb
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov ebx, 0x300
    sar edx, 0x1f
    idiv ebx
    mov [esp + 0x20], eax
    push dword 0xf
    mov ecx, 0xc8
    sub ecx, eax
    mov ebx, 0x140
    mov edx, [esp + 0x28]
    sub ebx, edx
    lea edi, [eax + 0xc8]
    lea esi, [edx + 0x140]
    mov eax, esi
    mov edx, edi
    call DRAW_VGA_LINE
    push dword 0xf
    mov ecx, 0xc8
    sub ecx, [esp + 0x28]
    mov ebx, [esp + 0x24]
    add ebx, 0x140
    mov eax, esi
    mov edx, edi
    call DRAW_VGA_LINE
    push dword 0xf
    mov ecx, [esp + 0x28]
    add ecx, 0xc8
    mov ebx, 0x140
    sub ebx, [esp + 0x24]
    mov eax, esi
    mov edx, edi
    call DRAW_VGA_LINE
.return:
    add esp, 0x44
    jmp near RETURN_POP_4
