bits 32

; Draw a horizontal textured ceiling or floor span with palette shading.
draw_plane_span:
.entry:
    push esi
    push edi
    push ebp
    sub esp, 0x14
    push eax
    push edx
    push ebx
    cmp eax, edx
    jg near .done
    mov eax, dword [VIEW_PITCH]
    dec eax
    cmp eax, ebx
    jne short .distance_from_horizon
    mov eax, dword [PLANE_Z_DELTA]
    mov ebx, 0xa0
    jmp short .project_span
.distance_from_horizon:
    sub eax, ebx
    or eax, eax
    jns short .absolute_distance
    neg eax
.absolute_distance:
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    shl ebx, 6
    mov eax, dword [PLANE_Z_DELTA]
.project_span:
    mov ecx, 0xe
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov dword [esp + 0x18], eax
    mov ebx, dword [STATE_EAF6C]
    mov eax, dword [esp + 0x18]
    mov ecx, 4
    imul ebx
    shrd eax, edx, cl
    mov ebp, eax
    mov dword [esp + 0x1c], eax
    mov ebx, dword [STATE_EAF70]
    mov eax, dword [esp + 0x18]
    mov ecx, 4
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov ebx, eax
    lea ecx, [eax + ebp]
    mov eax, dword [VIEW_WIDTH]
    sar eax, 1
    imul ecx, eax
    mov esi, dword [esp + 8]
    imul esi, ebp
    sub esi, ecx
    mov edi, dword [STATE_EAFA4]
    shl edi, 0x14
    add edi, esi
    mov ecx, ebp
    sub ecx, edx
    imul ecx, eax
    mov dword [esp + 0x10], ecx
    mov ecx, dword [esp + 8]
    imul ecx, edx
    mov esi, dword [esp + 0x10]
    add esi, ecx
    mov dword [esp + 0x10], esi
    mov esi, dword [STATE_EAF74]
    shl esi, 0x14
    mov ecx, dword [esp + 0x10]
    sub ecx, esi
    mov esi, ecx
    mov cl, byte [TEXTURE_FLAGS]
    and cl, 0x74
    test cl, cl
    jbe near .check_plane_side
    mov cl, byte [TEXTURE_FLAGS]
    and cl, 0x40
    test cl, cl
    jbe near .texture_swap
    mov ebx, dword [esp + 8]
    sub ebx, eax
    mov esi, ebp
    imul esi, ebx
    mov ecx, edx
    imul ecx, eax
    sub esi, ecx
    mov edi, dword [STATE_EAF40]
    sub esi, edi
    mov dword [esp + 0xc], esi
    mov dword [esp + 0x10], edx
    neg edx
    mov dword [esp + 0x10], edx
    imul ebx, edx
    imul eax, ebp
    sub ebx, eax
    mov esi, dword [STATE_EAF58]
    sub ebx, esi
    mov esi, ebx
    mov eax, dword [STATE_EAF44]
    mov ebx, dword [esp + 0xc]
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
    mov ebx, dword [STATE_EAF5C]
    mov eax, esi
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    add edi, eax
    mov eax, dword [STATE_EAF44]
    mov ebx, esi
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, dword [STATE_EAF5C]
    mov eax, dword [esp + 0xc]
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    sub esi, eax
    mov eax, dword [STATE_EAF44]
    mov ebx, ebp
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x14], eax
    mov ebx, dword [STATE_EAF5C]
    mov eax, dword [esp + 0x10]
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov edx, dword [esp + 0x14]
    add edx, eax
    mov dword [esp + 0x1c], edx
    mov eax, dword [STATE_EAF44]
    mov ebx, dword [esp + 0x10]
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov dword [esp + 0x14], eax
    mov ebx, dword [STATE_EAF5C]
    mov eax, ebp
    mov ecx, 0x14
    imul ebx
    shrd eax, edx, cl
    mov ebx, dword [esp + 0x14]
    sub ebx, eax
.texture_swap:
    mov al, byte [TEXTURE_FLAGS]
    and al, 4
    test al, al
    jbe short .texture_flip_x
    mov eax, edi
    mov edi, esi
    mov esi, eax
    mov eax, dword [esp + 0x1c]
    mov dword [esp + 0x1c], ebx
    mov ebx, eax
.texture_flip_x:
    mov al, byte [TEXTURE_FLAGS]
    and al, 0x10
    test al, al
    jbe short .texture_flip_y
    not edi
    not dword [esp + 0x1c]
.texture_flip_y:
    mov al, byte [TEXTURE_FLAGS]
    and al, 0x20
    test al, al
    jbe short .check_plane_side
    not esi
    not ebx
.check_plane_side:
    mov eax, dword [esp]
    cmp eax, dword [VIEW_PITCH]
    jle short .apply_texture_shift
    not esi
    not ebx
.apply_texture_shift:
    mov cl, byte [TEXTURE_U_SHIFT]
    shl edi, cl
    shl dword [esp + 0x1c], cl
    mov cl, byte [TEXTURE_V_SHIFT]
    shl esi, cl
    shl ebx, cl
    add edi, dword [STATE_EAF94]
    add esi, dword [STATE_EAF90]
    mov eax, dword [esp + 0x18]
    or eax, eax
    jns short .shade_span
    neg eax
.shade_span:
    mov cl, byte [SHADE_SHIFT]
    mov edx, eax
    sar edx, cl
    movsx eax, byte [STATE_EC5E0]
    add edx, eax
    test dx, dx
    jge short .clamp_shade
    xor edx, edx
.clamp_shade:
    mov cx, word [SHADE_COUNT]
    cmp dx, cx
    jl short .prepare_span_drawer
    mov edx, ecx
    dec edx
.prepare_span_drawer:
    mov eax, dword [esp + 0x1c]
    mov dword [STATE_EAF7C], eax
    mov dword [STATE_EAF80], ebx
    mov dword [PROFILE_INDEX], 5
    mov ecx, dword [esp + 4]
    mov ebp, dword [esp + 8]
    sub ecx, ebp
    cmp byte [DRAW_MODE], 0
    jne short .linear_destination
    mov eax, dword [STATE_EAFB8]
    lea ebx, [eax + ebp]
    sar ebx, 2
    mov eax, dword [esp]
    shl eax, 4
    lea eax, [eax + eax*4]
    add eax, ebx
    mov ebp, dword [DISPLAY_BANK]
    shl ebp, 0xe
    add eax, 0xa0000
    add ebp, eax
    mov dword [STATE_EAF84], ecx
    movsx ecx, dx
    shl ecx, 8
    mov eax, dword [esp + 4]
    inc eax
    and eax, 3
    shl eax, 8
    mov edx, dword [esp + 8]
    add edx, dword [STATE_EAFB8]
    and edx, 3
    add eax, edx
    mov ebx, esi
    xor edx, edx
    mov esi, edi
    mov edi, ebp
    call FUNCTION_3BD6C
    jmp short .profile_complete
.linear_destination:
    mov eax, dword [esp]
    shl eax, 6
    lea eax, [eax + eax*4]
    add eax, ebp
    add eax, dword [FRAMEBUFFER]
    mov ebp, dword [STATE_EAFB8]
    add ebp, eax
    inc ecx
    mov dword [STATE_EAF84], ecx
    movsx ecx, dx
    xor eax, eax
    xor ebx, ebx
    mov edx, esi
    mov esi, edi
    mov edi, ebp
    call FUNCTION_3BBFA
.profile_complete:
    mov dword [PROFILE_INDEX], 3
.done:
    add esp, 0x20
    pop ebp
    pop edi
    pop esi
    ret 
