bits 32

%define POINT2 (WALLS + 8)
%define OPPOSITE_WALL (WALLS + 0x16)
%define MAX_WALLS 4096
; Shared epilogue returns the index in EAX and restores ESI/EDX/ECX/EBX.
%define RETURN_PREVIOUS (-0x49a0)

; Update each wall record representing the same vertex.
drag_point:
    push ecx
    push esi
    push edi
    mov edi, eax
    mov ecx, edx
    mov esi, ebx
    cwde
    shl eax, 5
    mov [eax + WALLS], edx
    mov [eax + WALLS + 4], ebx
    mov ebx, MAX_WALLS
    mov edx, edi
.forward:
    movsx eax, dx
    shl eax, 5
    mov dx, [eax + OPPOSITE_WALL]
    test dx, dx
    jge .cross_portal
    mov edx, edi
.reverse:
    movsx edx, dx
    mov eax, edx
    call previous_wall
    shl eax, 5
    cmp word [eax + OPPOSITE_WALL], 0
    jl .done
    mov eax, edx
    call previous_wall
    mov edx, eax
    shl edx, 5
    mov dx, [edx + OPPOSITE_WALL]
    movsx eax, dx
    shl eax, 5
    mov [eax + WALLS], ecx
    mov [eax + WALLS + 4], esi
    dec ebx
    cmp dx, di
    je .done
    test bx, bx
    jg .reverse
    pop edi
    pop esi
    pop ecx
    ret
.cross_portal:
    movsx edx, dx
    shl edx, 5
    mov dx, [edx + POINT2]
    movsx eax, dx
    shl eax, 5
    mov [eax + WALLS], ecx
    mov [eax + WALLS + 4], esi
    dec ebx
    cmp dx, di
    je .done
    test bx, bx
    jg near .forward
.done:
    pop edi
    pop esi
    pop ecx
    ret

; Follow the wall loop until the next index is the requested wall.
previous_wall:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    movsx ebx, ax
    mov edx, MAX_WALLS
.walk:
    mov eax, ebx
    shl eax, 5
    mov si, [eax + POINT2]
    cmp cx, si
    je .finish
    test edx, edx
    jle .finish
    movsx ebx, si
    dec edx
    jmp .walk
.finish:
    test edx, edx
    jg near RETURN_PREVIOUS
    movsx ebx, cx
    jmp near RETURN_PREVIOUS
