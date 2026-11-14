bits 32

%define WALLS (SECTORS + 0x8000)
%define SINE_TABLE (SPRITES - 0x1100)
%define POINT_IN_SECTOR (-0x5c98)

; Keep the current sector when possible, then try neighbors and the full map.
update_sector:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x8
    mov esi, eax
    mov ecx, edx
    mov ebp, ebx
    mov dx, [ebx]
    test dx, dx
    jl short .scan_neighbors
    cmp dx, [SECTOR_COUNT]
    jnl short .scan_neighbors
    movsx ebx, word [ebp + 0x0]
    mov edx, ecx
    call POINT_IN_SECTOR
    test eax, eax
    jnz near .done
.scan_neighbors:
    movsx eax, word [ebp + 0x0]
    shl eax, 0x5
    mov bx, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, ebx
    dec eax
    mov [esp], eax
    mov [esp + 0x4], ebx
    jmp short .check_wall
.test_neighbor:
    movsx edi, ax
    shl edi, 0x5
    mov di, [edi + WALLS + 20]
    test di, di
    jl short .next_wall
    movsx ebx, di
    mov eax, esi
    mov edx, ecx
    call POINT_IN_SECTOR
    cmp eax, 0x1
    jnz short .next_wall
.store_sector:
    mov [ebp + 0x0], di
    jmp short .done
.next_wall:
    inc dword [esp + 0x4]
.check_wall:
    mov eax, [esp + 0x4]
    cmp ax, [esp]
    jng short .test_neighbor
    xor edi, edi
    jmp short .check_sector
.test_sector:
    movsx ebx, di
    mov eax, esi
    mov edx, ecx
    call POINT_IN_SECTOR
    cmp eax, 0x1
    jz short .store_sector
    inc edi
.check_sector:
    cmp di, [SECTOR_COUNT]
    jl short .test_sector
    mov word [ebp + 0x0], 0xffff
.done:
    add esp, 0x8
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret

; Rotate XY about a pivot using the 2,048-entry fixed-point sine table.
rotate_point:
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov edi, eax
    mov [esp + 0xc], edx
    mov [esp + 0x8], ecx
    movsx eax, word [esp + 0x20]
    mov [esp], eax
    lea esi, [eax + 0xa00]
    and esi, 0x7ff
    add esi, esi
    mov dx, [esi + SINE_TABLE]
    mov ebp, ebx
    sub ebp, edi
    mov eax, ebp
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add edi, eax
    mov [esp + 0x4], edi
    mov edi, [esp]
    add edi, 0x800
    and edi, 0x7ff
    db 0x66, 0x8b, 0x1c, 0x7d  ; mov bx, [edi*2 + SINE_TABLE]
    dd SINE_TABLE
    mov eax, [esp + 0x8]
    mov edx, [esp + 0xc]
    sub eax, edx
    mov [esp], eax
    movsx ebx, bx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebx, [esp + 0x4]
    sub ebx, eax
    mov eax, [esp + 0x24]
    mov [eax], ebx
    mov bx, [esi + SINE_TABLE]
    mov eax, [esp]
    movsx ebx, bx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov esi, [esp + 0xc]
    add esi, eax
    db 0x66, 0x8b, 0x1c, 0x7d  ; mov bx, [edi*2 + SINE_TABLE]
    dd SINE_TABLE
    mov eax, ebp
    movsx ebx, bx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov eax, [esp + 0x28]
    mov [eax], esi
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    ret word 0xc

; Read relative mouse movement and the button state through the DOS driver.
read_mouse_motion:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, ebx
    mov esi, eax
    mov edi, edx
    mov ax, 0xb
    int 0x33
    mov [esi], cx
    mov [edi], dx
    mov esi, ebp
    mov ax, 0x5
    int 0x33
    mov [esi], ax
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret

bios_print_screen:
    int 0x5
    ret
