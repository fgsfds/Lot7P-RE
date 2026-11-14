bits 32

%define WALLS (SECTORS + 0x8000)

; Toggle the inside flag for each crossing of the horizontal ray.
point_in_sector:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov ebp, eax
    mov esi, edx
    test bx, bx
    jl short .invalid
    cmp bx, [SECTOR_COUNT]
    jl short .initialize
.invalid:
    mov eax, 0xffffffff
    jmp near .return
.initialize:
    xor ecx, ecx
    mov [esp + 0x4], cx
    movsx eax, bx
    shl eax, 0x5
    mov dx, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, edx
    dec eax
    mov [esp + 0x8], eax
    mov [esp], edx
    jmp near .check_wall
.wall:
    cwde
    shl eax, 0x5
    mov ebx, [eax + WALLS]
    movsx ecx, word [eax + WALLS + 8]
    shl ecx, 0x5
    mov ecx, [ecx + WALLS]
    cmp ebx, ebp
    jnl short .read_y
    cmp ecx, ebp
    jl short .next_wall
.read_y:
    movsx eax, word [esp]
    shl eax, 0x5
    mov edx, [eax + WALLS + 4]
    movsx eax, word [eax + WALLS + 8]
    shl eax, 0x5
    mov eax, [eax + WALLS + 4]
    cmp edx, eax
    jng short .test_crossing
    mov edi, ebx
    mov ebx, ecx
    mov ecx, edi
    mov edi, edx
    mov edx, eax
    mov eax, edi
.test_crossing:
    cmp edx, esi
    jg short .next_wall
    cmp eax, esi
    jng short .next_wall
    mov edi, esi
    sub edi, eax
    imul edi, ebx
    mov ebx, edx
    sub ebx, esi
    imul ebx, ecx
    add ebx, edi
    sub edx, eax
    imul edx, ebp
    cmp ebx, edx
    jg short .next_wall
    xor byte [esp + 0x4], 0x1
.next_wall:
    inc dword [esp]
.check_wall:
    mov eax, [esp]
    cmp ax, [esp + 0x8]
    jng near .wall
    movsx eax, word [esp + 0x4]
.return:
    add esp, 0xc
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
