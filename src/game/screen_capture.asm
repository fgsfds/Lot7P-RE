bits 32

%define VIDEO_OFFSET (MAP_VERSION - 0x5a0)
%define VIDEO_PAGE (MAP_VERSION - 0x57c)
%define LINEAR_FRAMEBUFFER (MAP_VERSION - 0x5a8)
%define LINEAR_VIDEO (MAP_VERSION + 0x108e)
%define CAPTURE_NUMBER (MAP_VERSION + 0x10c8)
%define OUTPUT_BUFFER (MAP_VERSION - 0x6eedc)
%define PCX_HEADER (MODE_HEIGHT + 9)
%define PALETTE (MODE_HEIGHT + 0x89)
%define CLOSE_FILE (OPEN_FILE + 0x339)
%define WRITE_FILE (OPEN_FILE + 0x36c)
%define RETURN_SAVED 0x96d5
%define CAPTURE_RETURN (-0x367)

; Read one 4-bit pixel from the VGA planes.
read_planar_pixel:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov ebx, eax
    mov ecx, eax
    and ecx, 0x7
    xor cl, 0x7
    mov esi, 0x1
    shl esi, cl
    mov eax, [VIDEO_OFFSET]
    add eax, ebx
    cmp dword [MODE_HEIGHT], 0x1e0
    jnz short .apply_video_offset
    cmp ebx, 0x34800
    jl short .apply_video_offset
    sub ebx, 0x34800
    jmp short .select_plane
.apply_video_offset:
    mov ebx, eax
.select_plane:
    sar ebx, 0x3
    mov edx, 0x3ce
    mov eax, 0x4
    out dx, al
    mov edx, 0x3cf
    xor eax, eax
    out dx, al
    lea edi, [ebx + 0xa0000]
    xor eax, eax
    mov al, [edi]
    and eax, esi
    test eax, eax
    setg al
    mov ecx, eax
    and ecx, 0xff
    mov edx, 0x3cf
    mov eax, 0x1
    out dx, al
    lea edi, [ebx + 0xa0000]
    xor eax, eax
    mov al, [edi]
    and eax, esi
    test eax, eax
    setg al
    and eax, 0xff
    add eax, eax
    add ecx, eax
    mov edx, 0x3cf
    mov eax, 0x2
    out dx, al
    lea edi, [ebx + 0xa0000]
    xor eax, eax
    mov al, [edi]
    and eax, esi
    test eax, eax
    setg al
    and eax, 0xff
    shl eax, 0x2
    add ecx, eax
    mov edx, 0x3cf
    mov eax, 0x3
    out dx, al
    lea edi, [ebx + 0xa0000]
    xor eax, eax
    mov al, [edi]
    and eax, esi
    test eax, eax
    setg al
    and eax, 0xff
    shl eax, 0x3
    add eax, ecx
    jmp near RETURN_SAVED

; Capture the screen as a PCX file with run-length encoded pixels.
save_pcx:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x20
    mov edi, esp
    mov esi, CAPTURE_NAME
    movsd
    movsd
    movsd
    movsb
    movsx ebx, word [CAPTURE_NUMBER]
    mov ecx, 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    add eax, 0x30
    mov [esp + 0x6], al
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    add edx, 0x30
    mov [esp + 0x7], dl
    push strict dword 0x80
    push dword 0x261
    lea eax, [esp + 0x8]
    push eax
    inc word [CAPTURE_NUMBER]
    call OPEN_FILE
    add esp, 0xc
    mov edi, eax
    cmp eax, -1
    jnz short .open_succeeded
    mov edx, eax
    jmp near .undo_capture_number
.open_succeeded:
    cmp dword [MODE_HEIGHT], 0xc8
    jnz short .wide_header
    mov byte [PCX_HEADER + 8], 0x3f
    mov al, 0x1
    mov [PCX_HEADER + 9], al
    mov byte [PCX_HEADER + 10], 0xc7
    xor dl, dl
    mov [PCX_HEADER + 11], dl
    mov dh, 0x40
    mov [PCX_HEADER + 12], dh
    mov [PCX_HEADER + 13], al
    mov byte [PCX_HEADER + 14], 0xc8
    mov [PCX_HEADER + 15], dl
    mov [PCX_HEADER + 66], dh
    mov [PCX_HEADER + 67], al
    jmp short .write_header
.wide_header:
    mov byte [PCX_HEADER + 8], 0x7f
    mov dl, 0x2
    mov [PCX_HEADER + 9], dl
    mov al, [MODE_HEIGHT]
    dec al
    mov [PCX_HEADER + 10], al
    mov eax, [MODE_HEIGHT]
    dec eax
    sar eax, 0x8
    and eax, 0xff
    mov [PCX_HEADER + 11], al
    mov dh, 0x80
    mov [PCX_HEADER + 12], dh
    mov [PCX_HEADER + 13], dl
    mov al, [MODE_HEIGHT]
    mov [PCX_HEADER + 14], al
    mov eax, [MODE_HEIGHT]
    sar eax, 0x8
    and eax, 0xff
    mov [PCX_HEADER + 15], al
    mov [PCX_HEADER + 66], dh
    mov [PCX_HEADER + 67], dl
.write_header:
    mov eax, edi
    mov edx, PCX_HEADER
    mov ebx, 0x80
    call WRITE_FILE
    mov ebx, [MODE_HEIGHT]
    cmp ebx, 0xc8
    jnz short .wide_capture
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .linear_buffer
    mov ebp, [VIDEO_PAGE]
    shl ebp, 0xe
    add ebp, 0xa0000
    jmp short .setup_320
.linear_buffer:
    mov ebp, [LINEAR_FRAMEBUFFER]
.setup_320:
    mov dword [esp + 0x1c], 0xfa00
    mov dword [esp + 0x10], 0x140
    jmp short .begin_pixels
.wide_capture:
    mov eax, ebx
    shl eax, 0x2
    add eax, ebx
    shl eax, 0x7
    mov [esp + 0x1c], eax
    mov dword [esp + 0x10], 0x280
.begin_pixels:
    xor esi, esi
    xor ecx, ecx
.next_run:
    cmp ecx, [esp + 0x1c]
    jnl near .finish_pixels
    mov edx, 0x61
    in al, dx
    or al, 0x3
    mov edx, 0x61
    out dx, al
    lea ebx, [ecx + 0x1]
    cmp dword [MODE_HEIGHT], 0xc8
    jnz short .read_planar_pixel
    lea eax, [ebp + 0x1]
    mov [esp + 0x18], eax
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .read_linear_pixel
    mov edx, 0x3ce
    mov eax, 0x4
    out dx, al
    mov eax, ecx
    and eax, 0x3
    mov edx, 0x3cf
    out dx, al
    xor eax, eax
    mov al, [ebp + 0x0]
    mov [esp + 0x14], eax
    mov ecx, ebx
    test bl, 0x3
    jnz short .start_run
.advance_pixel_pointer:
    mov ebp, [esp + 0x18]
    jmp short .start_run
.read_linear_pixel:
    xor eax, eax
    mov al, [ebp + 0x0]
    mov [esp + 0x14], eax
    mov ecx, ebx
    jmp short .advance_pixel_pointer
.read_planar_pixel:
    mov eax, ecx
    call read_planar_pixel
    mov [esp + 0x14], eax
    mov ecx, ebx
.start_run:
    mov ebx, 0x1
    cmp dword [MODE_HEIGHT], 0xc8
    jnz short .sample_planar
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .sample_linear
.select_read_plane:
    mov edx, 0x3ce
    mov eax, 0x4
    out dx, al
    mov eax, ecx
    and eax, 0x3
    mov edx, 0x3cf
    out dx, al
.sample_linear:
    xor eax, eax
    mov al, [ebp + 0x0]
    jmp short .compare_pixel
.sample_planar:
    mov eax, ecx
.read_planar_run:
    call read_planar_pixel
.compare_pixel:
    cmp eax, [esp + 0x14]
    jnz short .end_run
    cmp ecx, [esp + 0x1c]
    jnl short .end_run
    cmp ebx, 0x3f
    jnl short .end_run
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp + 0x10]
    test edx, edx
    jz short .end_run
    inc ebx
    lea eax, [ecx + 0x1]
    cmp dword [MODE_HEIGHT], 0xc8
    jnz short .advance_planar
    lea edx, [ebp + 0x1]
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .advance_linear
    mov ecx, eax
    test al, 0x3
    jnz short .select_read_plane
    mov ebp, edx
    jmp short .select_read_plane
.advance_linear:
    mov ecx, eax
    mov ebp, edx
    xor eax, eax
    mov al, [edx]
    jmp short .compare_pixel
.advance_planar:
    mov ecx, eax
    jmp short .read_planar_run
.end_run:
    mov edx, 0x61
    in al, dx
    and eax, 0xfc
    mov edx, 0x61
    out dx, al
    cmp ebx, 0x1
    jg short .encode_run
    cmp dword [esp + 0x14], 0xc0
    jl short .queue_color
.encode_run:
    mov al, bl
    or al, 0xc0
    mov [esi + OUTPUT_BUFFER], al
    inc esi
    cmp esi, 0x100
    jnz short .queue_color
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jnl short .reset_output_buffer
.write_failed:
    mov eax, edi
    call CLOSE_FILE
    mov edx, 0xffffffff
.undo_capture_number:
    dec word [CAPTURE_NUMBER]
    jmp near .finish_capture
.reset_output_buffer:
    xor esi, esi
.queue_color:
    mov al, [esp + 0x14]
    mov [esi + OUTPUT_BUFFER], al
    inc esi
    cmp esi, 0x100
    jnz near .next_run
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jl short .write_failed
    xor esi, esi
    jmp near .next_run
.finish_pixels:
    mov byte [esi + OUTPUT_BUFFER], 0xc
    inc esi
    cmp esi, 0x100
    jnz short .select_palette
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jl short .write_failed
    xor esi, esi
.select_palette:
    cmp dword [MODE_HEIGHT], 0xc8
    jnz short .read_wide_palette
    mov edx, 0x3c7
    xor eax, eax
    out dx, al
    xor ecx, ecx
.next_palette_color:
    mov edx, 0x3c9
    in al, dx
    shl al, 0x2
    mov [esi + OUTPUT_BUFFER], al
    inc esi
    cmp esi, 0x100
    jnz short .queue_palette_component
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jl near .write_failed
    xor esi, esi
.queue_palette_component:
    inc ecx
    cmp ecx, 0x300
    jl short .next_palette_color
    jmp short .flush_palette
.read_wide_palette:
    xor ecx, ecx
    jmp short .check_palette_index
.read_palette_byte:
    cmp ecx, 0x30
    jnl short .linear_palette
.check_palette_index:
    mov al, [ecx + PALETTE]
    shl al, 0x2
    jmp short .advance_palette_pointer
.linear_palette:
    xor al, al
.advance_palette_pointer:
    mov [esi + OUTPUT_BUFFER], al
    inc esi
    cmp esi, 0x100
    jnz short .advance_palette_component
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jl near .write_failed
    xor esi, esi
.advance_palette_component:
    inc ecx
    cmp ecx, 0x300
    jl short .read_palette_byte
.flush_palette:
    test esi, esi
    jng short .close_capture
    mov eax, edi
    mov edx, OUTPUT_BUFFER
    mov ebx, esi
    call WRITE_FILE
    cmp eax, esi
    jl near .write_failed
.close_capture:
    mov eax, edi
    call CLOSE_FILE
    xor edx, edx
.finish_capture:
    mov eax, edx
    add esp, 0x20
    jmp near CAPTURE_RETURN
