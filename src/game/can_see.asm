bits 32

%define WALLS (SECTORS + 0x8000)

; Relative targets in the original code object.
%define INTERSECT_SEGMENTS 0xddb
%define RETURN_POP_16 (-0x3853)

; Follow two endpoints through adjoining sectors. Any wall intersection
; outside either sector's vertical opening blocks the sight line.
can_see:
    push esi
    push edi
    push ebp
    sub esp, 0x24
    push eax
    mov ebp, edx
    mov [esp + 0x14], ebx
    cmp eax, [esp + 0x38]
    jne .seed
    cmp ebp, [esp + 0x3c]
    je near .visible
.seed:
    mov [SECTOR_QUEUE], cx
    mov eax, [esp + 0x44]
    mov [SECTOR_QUEUE + 2], ax
    xor edx, edx
    mov [esp + 0x18], edx
    mov edi, 2
.visit_sector:
    mov ebx, [esp + 0x18]
    cmp di, bx
    jle near .visible
    movsx eax, bx
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    mov [esp + 0x20], eax
    cwde
    shl eax, 5
    mov dx, [eax + SECTORS]
    mov ax, [eax + SECTORS + 2]
    add eax, edx
    dec eax
    mov [esp + 0x1c], eax
    mov [esp + 0x24], edx
    jmp near .check_wall
.visit_wall:
    movsx esi, ax
    shl esi, 5
    mov eax, [esi + WALLS]
    mov [esp + 0x10], eax
    mov ebx, [esi + WALLS + 4]
    movsx eax, word [esi + WALLS + 8]
    shl eax, 5
    mov edx, [eax + WALLS]
    mov ecx, [eax + WALLS + 4]
    push byte 0
    lea eax, [esp + 8]
    push eax
    lea eax, [esp + 0x10]
    push eax
    lea eax, [esp + 0x18]
    push eax
    push ecx
    push edx
    push ebx
    mov ecx, [esp + 0x2c]
    push ecx
    mov eax, [esp + 0x60]
    push eax
    mov edx, [esp + 0x60]
    push edx
    mov eax, [esp + 0x28]
    mov edx, ebp
    mov ebx, [esp + 0x3c]
    mov ecx, [esp + 0x60]
    call INTERSECT_SEGMENTS
    cmp eax, 1
    jne near .next_wall
    mov si, [esi + WALLS + 20]
    movsx ebx, si
    cmp ebx, -1
    jne .opening
.blocked:
    xor eax, eax
    jmp near .return
.opening:
    movsx edx, word [esp + 0x20]
    shl edx, 5
    mov eax, [esp + 4]
    cmp eax, [edx + SECTORS + 8]
    jle .blocked
    cmp eax, [edx + SECTORS + 20]
    jge .blocked
    mov edx, ebx
    shl edx, 5
    cmp eax, [edx + SECTORS + 8]
    jle .blocked
    cmp eax, [edx + SECTORS + 20]
    jge .blocked
    xor ebx, ebx
    xor edx, edx
    jmp .check_queue
.find_sector:
    movsx eax, dx
    db 0x66, 0x3b, 0x34, 0x45  ; cmp si, [eax*2 + SECTOR_QUEUE]
    dd SECTOR_QUEUE
    je .next_wall
    inc edx
.check_queue:
    cmp dx, di
    jl .find_sector
    test bx, bx
    jne .next_wall
    movsx eax, di
    db 0x66, 0x89, 0x34, 0x45  ; mov [eax*2 + SECTOR_QUEUE], si
    dd SECTOR_QUEUE
    inc edi
.next_wall:
    inc dword [esp + 0x24]
.check_wall:
    mov eax, [esp + 0x24]
    cmp ax, [esp + 0x1c]
    jle near .visit_wall
    inc dword [esp + 0x18]
    jmp near .visit_sector
.visible:
    mov eax, 1
.return:
    add esp, 0x28
    jmp near RETURN_POP_16
