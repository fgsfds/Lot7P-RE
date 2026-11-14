bits 32

%define VGA_GRAPHICS_INDEX 0x3ce
%define VGA_GRAPHICS_DATA 0x3cf
%define VGA_FRAMEBUFFER 0xa0000
%define RETURN_POP_4 (-0x6336)

; Clip and draw a line in the 640-pixel-wide planar VGA mode.
draw_vga_line:
    push esi
    push edi
    push ebp
    sub esp, 0x14
    push eax
    push edx
    push ebx
    push ecx
    test eax, eax
    jnl short .check_right_bounds
    test ebx, ebx
    jl near .return
.check_right_bounds:
    cmp dword [esp + 0xc], 0x280
    jl short .check_top_bounds
    cmp dword [esp + 0x4], 0x280
    jnl near .return
.check_top_bounds:
    cmp dword [esp + 0x8], 0x0
    jnl short .check_bottom_bounds
    cmp dword [esp], 0x0
    jl near .return
.check_bottom_bounds:
    mov eax, [esp + 0x8]
    mov edx, [SCREEN_HEIGHT]
    cmp eax, edx
    jl short .set_color
    cmp edx, [esp]
    jng near .return
.set_color:
    xor eax, eax
    mov al, [esp + 0x34]
    mov dx, VGA_GRAPHICS_INDEX
    shl ax, 0x8
    out dx, ax
    mov eax, [esp + 0xc]
    mov ecx, [esp + 0x4]
    cmp eax, ecx
    jnz near .check_horizontal

    ; Draw a vertical line by advancing one hardware scanline per pixel.
    mov eax, [esp]
    mov esi, [esp + 0x8]
    cmp eax, esi
    jnl short .clip_vertical_top
    mov [esp + 0x8], eax
    mov [esp], esi
.clip_vertical_top:
    cmp dword [esp + 0x8], 0x0
    jnl short .clip_vertical_bottom
    xor ebp, ebp
    mov [esp + 0x8], ebp
.clip_vertical_bottom:
    mov eax, [esp]
    mov edx, [SCREEN_HEIGHT]
    cmp eax, edx
    jl short .prepare_vertical
    lea eax, [edx - 0x1]
    mov [esp], eax
.prepare_vertical:
    mov eax, [esp]
    mov ebx, [esp + 0x8]
    sub eax, ebx
    inc eax
    mov [esp + 0x14], eax
    mov eax, ebx
    shl ebx, 0x2
    add ebx, eax
    shl ebx, 0x7
    mov ecx, [esp + 0xc]
    add ebx, ecx
    add ebx, [VIDEO_OFFSET]
    sar ebx, 0x3
    add ebx, VGA_FRAMEBUFFER
    mov edx, VGA_GRAPHICS_INDEX
    mov eax, 0x8
    out dx, al
    and ecx, 0x7
    xor cl, 0x7
    mov eax, 0x1
    shl eax, cl
    mov edx, VGA_GRAPHICS_DATA
    out dx, al
    mov edi, ebx
    mov ecx, [esp + 0x14]
    mov esi, edi
.vertical_pixel:
    movsb
    add edi, 0x4f
    add esi, 0x4f
    loop .vertical_pixel
    jmp near .return
.check_horizontal:
    mov eax, [esp + 0x8]
    mov esi, [esp]
    cmp eax, esi
    jnz near .clip_diagonal_left_start

    ; Clip the horizontal line and write its edge masks and interior bytes.
    mov ebx, [esp + 0xc]
    cmp ecx, ebx
    jnl short .clip_horizontal_left
    mov [esp + 0xc], ecx
    mov [esp + 0x4], ebx
.clip_horizontal_left:
    cmp dword [esp + 0xc], 0x0
    jnl short .clip_horizontal_right
    xor esi, esi
    mov [esp + 0xc], esi
.clip_horizontal_right:
    cmp dword [esp + 0x4], 0x280
    jl short .prepare_horizontal
    mov dword [esp + 0x4], 0x27f
.prepare_horizontal:
    mov ecx, [esp + 0xc]
    and ecx, 0x7
    mov eax, 0xff
    sar eax, cl
    mov [esp + 0x1c], al
    mov ecx, [esp + 0x4]
    and ecx, 0x7
    mov eax, 0xff80
    sar eax, cl
    mov [esp + 0x20], al
    mov eax, [esp + 0x8]
    mov ebx, eax
    shl ebx, 0x2
    add ebx, eax
    shl ebx, 0x7
    add ebx, [esp + 0xc]
    add ebx, [VIDEO_OFFSET]
    sar ebx, 0x3
    add ebx, VGA_FRAMEBUFFER
    mov edx, VGA_GRAPHICS_INDEX
    mov eax, 0x8
    out dx, al
    mov esi, [esp + 0xc]
    or si, 0x7
    mov ecx, [esp + 0x4]
    or cl, 0x7
    cmp esi, ecx
    jnz short .write_first_byte
    xor eax, eax
    mov al, [esp + 0x1c]
    xor edx, edx
    mov dl, [esp + 0x20]
    and eax, edx
    mov edx, VGA_GRAPHICS_DATA
.write_last_byte:
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    mov [edi], al
    jmp near .return
.write_first_byte:
    mov edx, VGA_GRAPHICS_DATA
    xor eax, eax
    mov al, [esp + 0x1c]
    out dx, al
    mov edi, ebx
    xor eax, eax
    mov al, [edi]
    mov edi, ebx
    mov [edi], al
    inc ebx
    mov edx, VGA_GRAPHICS_DATA
    mov eax, 0xff
    out dx, al
    sub ecx, esi
    sar ecx, 0x3
    dec ecx
    mov [esp + 0x18], ecx
    test ecx, ecx
    jng short .prepare_last_byte
    mov edi, ebx
    mov eax, ecx
    shr ecx, 0x2
    rep stosd
    mov ecx, eax
    and ecx, 0x3
    rep stosb
    mov eax, edi
    mov ebx, eax
.prepare_last_byte:
    mov edx, VGA_GRAPHICS_DATA
    xor eax, eax
    mov al, [esp + 0x20]
    jmp short .write_last_byte

    ; Clip each endpoint against the display rectangle by integer interpolation.
.clip_diagonal_left_start:
    mov edi, [esp + 0xc]
    test edi, edi
    jnl short .clip_diagonal_left_end
    cmp edi, ecx
    jz short .clip_diagonal_left_end
    mov edx, esi
    sub edx, eax
    imul edx, edi
    mov ebx, ecx
    sub ebx, edi
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    sub [esp + 0x8], eax
    xor edi, edi
    mov [esp + 0xc], edi
.clip_diagonal_left_end:
    mov ebp, [esp + 0x4]
    test ebp, ebp
    jnl short .clip_diagonal_top_start
    mov eax, [esp + 0xc]
    cmp eax, ebp
    jz short .clip_diagonal_top_start
    mov edx, [esp]
    sub edx, [esp + 0x8]
    mov ebx, ebp
    imul edx, ebp
    sub ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    sub [esp], eax
    xor ebp, ebp
    mov [esp + 0x4], ebp
.clip_diagonal_top_start:
    mov eax, [esp + 0x8]
    test eax, eax
    jnl short .clip_diagonal_top_end
    cmp eax, [esp]
    jz short .clip_diagonal_top_end
    mov edx, [esp + 0x4]
    sub edx, [esp + 0xc]
    imul edx, eax
    mov ebx, [esp]
    sub ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    sub [esp + 0xc], eax
    xor ebp, ebp
    mov [esp + 0x8], ebp
.clip_diagonal_top_end:
    cmp dword [esp], 0x0
    jnl short .clip_diagonal_right_start
    mov eax, [esp + 0x8]
    cmp eax, [esp]
    jz short .clip_diagonal_right_start
    mov edx, [esp + 0x4]
    sub edx, [esp + 0xc]
    mov ecx, [esp]
    imul edx, ecx
    mov ebx, ecx
    sub ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    sub [esp + 0x4], eax
    xor ebp, ebp
    mov [esp], ebp
.clip_diagonal_right_start:
    mov eax, [esp + 0xc]
    cmp eax, 0x280
    jl short .clip_diagonal_right_end
    cmp eax, [esp + 0x4]
    jz short .clip_diagonal_right_end
    mov edx, [esp]
    sub edx, [esp + 0x8]
    mov eax, 0x27f
    mov ecx, [esp + 0xc]
    sub eax, ecx
    imul edx, eax
    mov ebx, [esp + 0x4]
    sub ebx, ecx
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    add [esp + 0x8], eax
    mov dword [esp + 0xc], 0x27f
.clip_diagonal_right_end:
    cmp dword [esp + 0x4], 0x280
    jl short .clip_diagonal_bottom_start
    mov eax, [esp + 0xc]
    cmp eax, [esp + 0x4]
    jz short .clip_diagonal_bottom_start
    mov eax, [esp]
    sub eax, [esp + 0x8]
    mov edx, 0x27f
    mov ecx, [esp + 0x4]
    sub edx, ecx
    imul edx, eax
    mov ebx, ecx
    sub ebx, [esp + 0xc]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    add [esp], eax
    mov dword [esp + 0x4], 0x27f
.clip_diagonal_bottom_start:
    mov eax, [esp + 0x8]
    mov edx, [SCREEN_HEIGHT]
    cmp eax, edx
    jl short .clip_diagonal_bottom_end
    cmp eax, [esp]
    jz short .clip_diagonal_bottom_end
    lea ebx, [edx - 0x1]
    mov eax, ebx
    sub eax, [esp + 0x8]
    mov edx, [esp + 0x4]
    mov esi, [esp + 0xc]
    sub edx, esi
    imul edx, eax
    mov ecx, [esp]
    sub ecx, [esp + 0x8]
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    lea ebp, [esi + eax]
    mov [esp + 0xc], ebp
    mov [esp + 0x8], ebx
.clip_diagonal_bottom_end:
    mov eax, [esp]
    mov edx, [SCREEN_HEIGHT]
    cmp eax, edx
    jl short .recheck_left_bounds
    mov eax, [esp + 0x8]
    cmp eax, [esp]
    jz short .recheck_left_bounds
    lea ebx, [edx - 0x1]
    mov edx, ebx
    mov ecx, [esp]
    sub edx, ecx
    mov eax, [esp + 0x4]
    sub eax, [esp + 0xc]
    imul edx, eax
    sub ecx, [esp + 0x8]
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    add [esp + 0x4], eax
    mov [esp], ebx
.recheck_left_bounds:
    cmp dword [esp + 0xc], 0x0
    jnl short .recheck_right_bounds
    cmp dword [esp + 0x4], 0x0
    jl near .return
.recheck_right_bounds:
    cmp dword [esp + 0xc], 0x280
    jl short .recheck_top_bounds
    cmp dword [esp + 0x4], 0x280
    jnl near .return
.recheck_top_bounds:
    cmp dword [esp + 0x8], 0x0
    jnl short .recheck_bottom_bounds
    cmp dword [esp], 0x0
    jl near .return
.recheck_bottom_bounds:
    mov eax, [esp + 0x8]
    mov ebp, [SCREEN_HEIGHT]
    cmp eax, ebp
    jl short .compute_deltas
    cmp ebp, [esp]
    jng near .return

    ; Choose the major axis and step the minor axis using an error accumulator.
.compute_deltas:
    mov eax, [esp + 0x4]
    mov ebx, [esp + 0xc]
    cmp eax, ebx
    jng short .negative_delta_x
    sub eax, ebx
    jmp short .save_delta_x
.negative_delta_x:
    mov eax, ebx
    sub eax, [esp + 0x4]
.save_delta_x:
    inc eax
    mov [esp + 0x18], eax
    mov eax, [esp]
    mov edi, [esp + 0x8]
    cmp eax, edi
    jng short .negative_delta_y
    sub eax, edi
    jmp short .save_delta_y
.negative_delta_y:
    mov eax, edi
    sub eax, [esp]
.save_delta_y:
    inc eax
    mov [esp + 0x14], eax
    mov eax, [esp + 0x18]
    cmp eax, [esp + 0x14]
    jl near .draw_y_major
    mov eax, [esp + 0x4]
    mov ecx, [esp + 0xc]
    cmp eax, ecx
    jnl short .prepare_x_major
    mov [esp + 0xc], eax
    mov [esp + 0x4], ecx
    mov ebp, [esp + 0x8]
    mov eax, [esp]
    mov [esp + 0x8], eax
    mov [esp], ebp
.prepare_x_major:
    mov eax, [esp + 0x8]
    mov ebx, eax
    shl ebx, 0x2
    add ebx, eax
    shl ebx, 0x7
    add ebx, [esp + 0xc]
    add ebx, [VIDEO_OFFSET]
    xor esi, esi
    mov eax, [esp]
    cmp eax, [esp + 0x8]
    jng short .negative_y_stride
    mov dword [esp + 0x10], 0x280
    jmp short .set_y_stride
.negative_y_stride:
    mov dword [esp + 0x10], 0xfffffd80
.set_y_stride:
    mov ebp, [esp + 0x18]
    jmp short .check_x_major
.x_major_pixel:
    mov edi, ebx
    mov cx, di
    and cl, 0x7
    xor cl, 0x7
    mov ah, 0x1
    shl ah, cl
    mov dx, VGA_GRAPHICS_INDEX
    mov al, 0x8
    out dx, ax
    shr edi, 0x3
    mov al, [edi + VGA_FRAMEBUFFER]
    mov [edi + VGA_FRAMEBUFFER], al
    add esi, [esp + 0x14]
    mov eax, [esp + 0x18]
    cmp esi, eax
    jl short .advance_x
    sub esi, eax
    add ebx, [esp + 0x10]
.advance_x:
    inc ebx
    dec ebp
.check_x_major:
    test ebp, ebp
    jg short .x_major_pixel
.draw_y_major:
    mov eax, [esp + 0x18]
    cmp eax, [esp + 0x14]
    jnl near .return
    mov eax, [esp]
    cmp eax, [esp + 0x8]
    jnl short .prepare_y_major
    mov ebp, [esp + 0xc]
    mov eax, [esp + 0x4]
    mov [esp + 0xc], eax
    mov [esp + 0x4], ebp
    mov eax, [esp]
    mov [esp + 0x8], eax
.prepare_y_major:
    mov eax, [esp + 0x8]
    mov ebx, eax
    shl ebx, 0x2
    add ebx, eax
    shl ebx, 0x7
    mov ebp, [esp + 0xc]
    add ebx, ebp
    add ebx, [VIDEO_OFFSET]
    xor esi, esi
    cmp ebp, [esp + 0x4]
    jnl short .negative_x_stride
    mov dword [esp + 0x10], 0x1
    jmp short .set_x_stride
.negative_x_stride:
    mov dword [esp + 0x10], 0xffffffff
.set_x_stride:
    mov ebp, [esp + 0x14]
    jmp short .check_y_major
.y_major_pixel:
    mov edi, ebx
    mov cx, di
    and cl, 0x7
    xor cl, 0x7
    mov ah, 0x1
    shl ah, cl
    mov dx, VGA_GRAPHICS_INDEX
    mov al, 0x8
    out dx, ax
    shr edi, 0x3
    mov al, [edi + VGA_FRAMEBUFFER]
    mov [edi + VGA_FRAMEBUFFER], al
    add esi, [esp + 0x18]
    mov edx, [esp + 0x14]
    cmp esi, edx
    jl short .advance_y
    sub esi, edx
    add ebx, [esp + 0x10]
.advance_y:
    add ebx, 0x280
    dec ebp
.check_y_major:
    test ebp, ebp
    jg short .y_major_pixel
.return:
    add esp, 0x24
    jmp near RETURN_POP_4
