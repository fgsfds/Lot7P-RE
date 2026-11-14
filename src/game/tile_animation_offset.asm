bits 32

%define TILE_FLAGS (MAP_VERSION - 0x689d4)
%define ANIMATION_TICK (MAP_VERSION - 0x610)

; Return the tick-driven offset for an animated tile.
tile_animation_offset:
    push ebx
    push ecx
    push edx
    mov edx, eax
    xor eax, eax
    movsx ebx, dx
    shl ebx, 0x2
    mov ecx, [ebx + TILE_FLAGS]
    sar ecx, 0x18
    and ecx, 0xf
    mov edx, [ANIMATION_TICK]
    sar edx, cl
    mov ecx, [ebx + TILE_FLAGS]
    and ecx, 0x3f
    test ecx, ecx
    jng short .return
    mov ebx, [ebx + TILE_FLAGS]
    and ebx, 0xc0
    cmp ebx, 0x80
    jc short .oscillating
    inc ecx
    cmp ebx, 0x80
    jna short .forward
    cmp ebx, 0xc0
    jz short .backward
    pop edx
    pop ecx
    pop ebx
    ret
.oscillating:
    cmp ebx, 0x40
    jnz short .return
    lea ebx, [ecx + ecx]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov eax, edx
    cmp edx, ecx
    jl short .return
    mov eax, ebx
    sub eax, edx
    pop edx
    pop ecx
    pop ebx
    ret
.forward:
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov eax, edx
    pop edx
    pop ecx
    pop ebx
    ret
.backward:
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov eax, edx
    neg eax
.return:
    pop edx
    pop ecx
    pop ebx
    ret
