bits 32

%define RADAR_ANGLE (MAP_VERSION - 0x833dc)
%define SQRT_TABLE (MAP_VERSION - 0x8315c)

; Convert a vector to a 2,048-unit angle using a signed ratio lookup.
vector_angle:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    or eax, edx
    jz near .done
    test ebx, ebx
    jnz short .check_y_axis
    test edx, edx
    setl al
    and eax, strict dword 0xff
    shl eax, byte 0xa
    add eax, strict dword 0x200
    pop ecx
    pop ebx
    ret
.check_y_axis:
    test edx, edx
    jnz short .check_diagonal
    test ebx, ebx
    setl al
    and eax, strict dword 0xff
    shl eax, byte 0xa
    pop ecx
    pop ebx
    ret
.check_diagonal:
    cmp ebx, edx
    jnz short .check_opposite_diagonal
    test edx, edx
    setl al
    and eax, strict dword 0xff
    shl eax, byte 0xa
    add eax, strict dword 0x100
    pop ecx
    pop ebx
    ret
.check_opposite_diagonal:
    mov eax, edx
    neg eax
    cmp ebx, eax
    jnz short .absolute_x
    test eax, eax
    setg al
    and eax, strict dword 0xff
    shl eax, byte 0xa
    add eax, strict dword 0x300
    pop ecx
    pop ebx
    ret
.absolute_x:
    mov eax, ebx
    or eax, eax
    jns short .absolute_y
    neg eax
.absolute_y:
    mov edx, eax
    mov eax, ecx
    or eax, eax
    jns short .dominant_axis
    neg eax
.dominant_axis:
    cmp edx, eax
    jng short .y_dominant
    mov edx, ecx
    shl edx, byte 0x2
    add edx, ecx
    shl edx, byte 0x5
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    ; movsx edx, word [eax * 2 + RADAR_ANGLE + 0x140]
    db 0x0f, 0xbf, 0x14, 0x45
    dd RADAR_ANGLE + 0x140
    test ebx, ebx
    jmp short .quadrant
.y_dominant:
    mov edx, ebx
    shl edx, byte 0x2
    add edx, ebx
    shl edx, byte 0x5
    mov eax, edx
    sar edx, byte 0x1f
    idiv ecx
    mov edx, 0xa0
    sub edx, eax
    ; movsx eax, word [edx * 2 + RADAR_ANGLE]
    db 0x0f, 0xbf, 0x04, 0x55
    dd RADAR_ANGLE
    lea edx, [eax + 0x200]
    test ecx, ecx
.quadrant:
    setl al
    and eax, strict dword 0xff
    shl eax, byte 0xa
    add eax, edx
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
.done:
    pop ecx
    pop ebx
    ret

; Approximate sqrt(abs(x)) with a fixed-point lookup and power-of-two scaling.
table_sqrt:
    push ebx
    push ecx
    push edx
    or eax, eax
    jz short .done
    jns short .lookup
    neg eax
.lookup:
    bsr ecx, eax
    cmp ecx, 0xb
    jnl short .rescale
    mov eax, [eax * 4 + SQRT_TABLE]
    shr eax, byte 0xa
    jmp near .done
.rescale:
    sub cl, 0x9
    and cl, 0xfe
    shr eax, cl
    mov eax, [eax * 4 + SQRT_TABLE]
    shr cl, 1
    shl eax, cl
    shr eax, byte 0xa
.done:
    pop edx
    pop ecx
    pop ebx
    ret

; Iterate the integer Newton average until the estimate changes by at most one.
iterative_sqrt:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    test eax, eax
    jnl short .initialize
    mov eax, 0xffffffff
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.initialize:
    mov ebx, 0x80
.iterate:
    mov esi, ebx
    mov eax, ecx
    mov edx, ecx
    sar edx, byte 0x1f
    idiv ebx
    add ebx, eax
    sar ebx, 1
    mov eax, esi
    sub eax, ebx
    or eax, eax
    jns short .check_error
    neg eax
.check_error:
    cmp eax, 0x1
    jg short .iterate
    mov eax, ebx
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
