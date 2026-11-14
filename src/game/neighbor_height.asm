bits 32

%define WALLS (SECTORS + 0x8000)

; Find the closest adjacent floor or ceiling on the requested side of EDX.
find_neighbor_height:
    push esi
    push edi
    sub esp, 12
    mov esi, edx
    mov [esp + 4], ebx
    mov [esp + 8], ecx
    cmp cx, 1
    setne dl
    xor ebx, ebx
    mov bl, dl
    add ebx, 0x7fffffff
    mov ecx, -1
    cwde
    shl eax, 5
    mov di, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, edi
    dec eax
    mov [esp], eax
    jmp near .check_wall
.wall:
    movsx eax, di
    shl eax, 5
    cmp word [eax + WALLS + 20], 0
    jl near .advance
    cmp word [esp + 4], 1
    jne .ceiling
    movsx edx, word [eax + WALLS + 20]
    shl edx, 5
    mov edx, [edx + SECTORS + 20]
    cmp word [esp + 8], 1
    jne .lower_floor
.higher:
    cmp edx, esi
    jle .advance
    cmp edx, ebx
    jge .advance
    jmp .select
.lower_floor:
    cmp edx, esi
    jge .advance
    cmp edx, ebx
    jle .advance
    jmp .select
.ceiling:
    movsx edx, word [eax + WALLS + 20]
    shl edx, 5
    mov edx, [edx + SECTORS + 8]
    cmp word [esp + 8], 1
    je .higher
    cmp edx, esi
    jge .advance
    cmp edx, ebx
    jle .advance
.select:
    mov ebx, edx
    mov cx, [eax + WALLS + 20]
.advance:
    inc edi
.check_wall:
    cmp di, [esp]
    jle .wall
    movsx eax, cx
    add esp, 12
    pop edi
    pop esi
    ret
