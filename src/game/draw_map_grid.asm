bits 32

%define VIDEO_OFFSET (SCREEN_HEIGHT + 4)
%define GRAPHICS_INDEX 0x3ce
%define GRAPHICS_DATA 0x3cf
%define FRAMEBUFFER 0xa0000
%define DRAW_VGA_LINE (-0x7ef)
%define RETURN_POP_4 (-0x6b25)

; Project and draw a fixed-point grid over the planar map view.
draw_map_grid:
    push esi
    push edi
    push ebp
    sub esp, 0x14
    push eax
    push edx
    push ecx
    cmp word [esp + 0x30], 0x0
    jng near .return
    mov eax, [esp + 0x4]
    add eax, 0x10000
    mov ebx, ecx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edi, 0xc8
    sub edi, eax
    test edi, edi
    jnl short .calculate_bottom
    xor edi, edi
.calculate_bottom:
    mov eax, [esp + 0x4]
    sub eax, 0x10000
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebx, 0xc8
    sub ebx, eax
    mov edx, [SCREEN_HEIGHT]
    cmp ebx, edx
    jl short .check_span
    lea ebx, [edx - 0x1]
.check_span:
    cmp edi, [SCREEN_HEIGHT]
    jnl near .prepare_horizontal_lines
    test ebx, ebx
    jl near .prepare_horizontal_lines
    cmp ebx, edi
    jl near .prepare_horizontal_lines

    ; Set the VGA color and bit-mask register for the vertical pass.
    mov eax, 0x8
    mov dx, GRAPHICS_INDEX
    shl ax, 0x8
    out dx, ax
    mov edx, GRAPHICS_INDEX
    mov eax, 0x8
    out dx, al
    mov eax, edi
    shl eax, 0x2
    add eax, edi
    shl eax, 0x7
    add eax, [VIDEO_OFFSET]
    sar eax, 0x3
    add eax, FRAMEBUFFER
    mov [esp + 0xc], eax
    sub ebx, edi
    inc ebx
    mov [esp + 0x10], ebx
    xor ah, ah
    mov [esp + 0x1c], ah
    mov eax, [esp + 0x8]
    add eax, 0x10000
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebx, 0x140
    sub ebx, eax
    mov [esp + 0x18], ebx

    ; Project the grid positions and collect columns that share a VGA byte.
    mov ebp, 0xffff0000
.advance_column:
    mov eax, [esp + 0x18]
    mov [esp + 0x14], eax
    mov eax, [esp + 0x8]
    sub eax, ebp
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebx, 0x140
    sub ebx, eax
    mov [esp + 0x18], ebx
    cmp ebx, 0x280
    jnl near .finish_span
    test ebx, ebx
    jl near .next_column
    or bl, 0x7
    mov eax, [esp + 0x14]
    or al, 0x7
    cmp ebx, eax
    jz short .add_column_bit
    mov edx, GRAPHICS_DATA
    xor eax, eax
    mov al, [esp + 0x1c]
    out dx, al
    mov ecx, [esp + 0x14]
    sar ecx, 0x3
    test ecx, ecx
    jl short .clear_mask
    cmp ecx, 0x50
    jnl short .clear_mask
    mov edi, [esp + 0xc]
    add edi, ecx
    mov ecx, [esp + 0x10]
    mov al, [edi]
    mov eax, ecx
    shr ecx, 0x2
.fill_column_group:
    mov [edi], al
    mov [edi + 0x50], al
    mov [edi + 0xa0], al
    mov [edi + 0xf0], al
    add edi, 0x140
    loop .fill_column_group
    mov ecx, eax
    and ecx, 0x3
    jz short .clear_mask
.fill_column_tail:
    mov [edi], al
    add edi, 0x50
    loop .fill_column_tail
.clear_mask:
    xor dl, dl
    mov [esp + 0x1c], dl
.add_column_bit:
    mov cl, [esp + 0x18]
    and cl, 0x7
    xor cl, 0x7
    mov al, 0x1
    shl al, cl
    or [esp + 0x1c], al
.next_column:
    movsx ecx, word [esp + 0x30]
    mov eax, 0x800
    sar eax, cl
    add ebp, eax
    cmp ebp, 0x10000
    jng near .advance_column
.finish_span:
    cmp ebp, 0x10000
    jl short .flush_mask
    mov edx, [esp + 0x18]
    cmp edx, 0x280
    jnl short .flush_mask
    mov [esp + 0x14], edx
.flush_mask:
    cmp byte [esp + 0x1c], 0x0
    jz short .prepare_horizontal_lines
    mov ebx, [esp + 0x14]
    sar ebx, 0x3
    test ebx, ebx
    jl short .prepare_horizontal_lines
    cmp ebx, 0x50
    jnl short .prepare_horizontal_lines
    mov edx, GRAPHICS_DATA
    xor eax, eax
    mov al, [esp + 0x1c]
    out dx, al
    mov edi, [esp + 0xc]
    add edi, ebx
    mov ecx, [esp + 0x10]
    mov al, [edi]
    mov eax, ecx
    shr ecx, 0x2
.flush_column_group:
    mov [edi], al
    mov [edi + 0x50], al
    mov [edi + 0xa0], al
    mov [edi + 0xf0], al
    add edi, 0x140
    loop .flush_column_group
    mov ecx, eax
    and ecx, 0x3
    jz short .prepare_horizontal_lines
.flush_column_tail:
    mov [edi], al
    add edi, 0x50
    loop .flush_column_tail

    ; Draw the horizontal grid lines at their projected rows.
.prepare_horizontal_lines:
    mov eax, [esp + 0x8]
    add eax, 0x10000
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x18], eax
    mov eax, [esp + 0x8]
    sub eax, 0x10000
    mov ebx, [esp]
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x14], eax
    mov dword [esp + 0x10], 0x80000000
    mov ebp, 0xffff0000
.horizontal_line:
    mov edi, [esp + 0x4]
    sub edi, ebp
    imul edi, [esp]
    sar edi, 0xe
    cmp edi, [esp + 0x10]
    jz short .next_horizontal_line
    cmp edi, 0xffffff38
    jng short .next_horizontal_line
    cmp edi, 0xc8
    jg short .next_horizontal_line
    push dword 0x8
    mov ecx, 0xc8
    sub ecx, edi
    mov ebx, 0x140
    sub ebx, [esp + 0x18]
    mov eax, 0x140
    sub eax, [esp + 0x1c]
    mov edx, ecx
    call DRAW_VGA_LINE
    mov [esp + 0x10], edi
.next_horizontal_line:
    movsx ecx, word [esp + 0x30]
    mov eax, 0x800
    sar eax, cl
    add ebp, eax
    cmp ebp, 0x10000
    jng short .horizontal_line
.return:
    add esp, 0x20
    jmp near RETURN_POP_4
