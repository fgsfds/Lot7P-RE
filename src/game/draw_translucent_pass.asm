bits 32

; Select VGA planes and draw the translucent wall columns in a screen span.
draw_translucent_pass:
    push ebx
    push ecx
    push esi
    sub esp, 8
    mov ebx, edx
    movsx edx, word [TEXTURE_TILE]
    add edx, edx
    cmp word [edx + TILE_WIDTHS], 0
    jle near .done
    cmp word [edx + TILE_HEIGHTS], 0
    jle near .done
    cmp byte [DRAW_MODE], 0
    jne near .linear_mode
    mov dl, byte [VIEW_LEFT]
    add dl, al
    and dl, 3
    mov byte [esp + 4], dl
    mov byte [esp], dl
    mov edx, ebx
    sub edx, eax
    cmp edx, 4
    jge short .begin_planes
    mov dl, bl
    inc dl
    add dl, byte [VIEW_LEFT]
    and dl, 3
    mov byte [esp], dl
.begin_planes:
    mov esi, eax
.select_plane:
    mov cl, byte [esp + 4]
    mov eax, 1
    shl eax, cl
    shl eax, 8
    add eax, 2
    mov edx, 0x3c4
    out dx, ax
    mov al, cl
    xor ah, ah
    and al, 3
    cwde 
    shl eax, 8
    add eax, 4
    mov edx, 0x3ce
    out dx, ax
    mov edx, esi
.skip_closed_planar:
    mov ecx, dword [edx*4 + CLIP_UPPER_Y]
    cmp ecx, dword [edx*4 + CLIP_LOWER_Y]
    jle short .check_planar_columns
    cmp edx, ebx
    jg short .check_planar_columns
    add edx, 4
    jmp short .skip_closed_planar
.check_planar_columns:
    cmp edx, ebx
    jg short .next_plane
    mov eax, edx
    call DRAW_TRANSLUCENT_COLUMN
    add edx, 4
    jmp short .check_planar_columns
.next_plane:
    mov al, byte [esp + 4]
    inc al
    and al, 3
    mov byte [esp + 4], al
    inc esi
    cmp al, byte [esp]
    jne short .select_plane
.done:
    add esp, 8
    pop esi
    pop ecx
    pop ebx
    ret 
.linear_mode:
    mov edx, eax
.skip_closed_linear:
    mov ecx, dword [edx*4 + CLIP_UPPER_Y]
    cmp ecx, dword [edx*4 + CLIP_LOWER_Y]
    jle short .check_linear_columns
    cmp edx, ebx
    jg short .check_linear_columns
    inc edx
    jmp short .skip_closed_linear
.check_linear_columns:
    cmp edx, ebx
    jg short .done
    mov eax, edx
    call DRAW_TRANSLUCENT_COLUMN
    inc edx
    jmp short .check_linear_columns
