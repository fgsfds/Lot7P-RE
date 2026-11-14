bits 32

%define PROFILE_COUNTS (MAP_VERSION - 0xd7174)
%define FRAME_COUNT (MAP_VERSION + 0x40)
%define ELAPSED_TICKS (MAP_VERSION + 0x44)
%define ANIMATION_TICK (MAP_VERSION - 0x610)
%define SERIAL_TICK_PTR (MAP_VERSION + 0x18)
%define LAST_RECEIVE_TICK_PTR (MAP_VERSION + 0x14)

; Clear the render counters and reset the shared timing state.
reset_timing_counters:
    push ebx
    xor eax, eax
.clear_category:
    xor ebx, ebx
    mov [eax*4 + PROFILE_COUNTS], ebx
    inc eax
    cmp eax, 0xa
    jl short .clear_category
    mov [FRAME_COUNT], ebx
    mov [ELAPSED_TICKS], ebx
    mov [ANIMATION_TICK], ebx
    mov eax, [SERIAL_TICK_PTR]
    mov [eax], ebx
    mov eax, [LAST_RECEIVE_TICK_PTR]
    mov [eax], ebx
    pop ebx
    ret

; Test a segment against the diagonals of a square after bounding rejection.
segment_crosses_box:
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    mov esi, [esp + 0x2c]
    test eax, eax
    jnl short .check_right
    test ebx, ebx
    jl near .outside
.check_right:
    cmp eax, esi
    jl short .check_top
    cmp ebx, esi
    jnl near .outside
.check_top:
    test edx, edx
    jnl short .check_bottom
    test ecx, ecx
    jl near .outside
.check_bottom:
    cmp edx, esi
    jl short .test_diagonal
    cmp ecx, esi
    jnl near .outside
.test_diagonal:
    mov edi, ebx
    sub edi, eax
    mov [esp + 0x8], edi
    mov edi, edx
    neg edi
    mov ebp, [esp + 0x8]
    imul ebp, edi
    mov [esp + 0x4], ebp
    mov edi, ecx
    sub edi, edx
    mov ebp, eax
    neg ebp
    imul edi, ebp
    mov ebp, [esp + 0x4]
    sub ebp, edi
    mov [esp], ebp
    mov ebp, esi
    sub ebp, edx
    mov [esp + 0x4], ebp
    mov ebp, [esp + 0x8]
    imul ebp, [esp + 0x4]
    sub ebp, edi
    mov [esp + 0x14], ebp
    cmp dword [esp], 0x0
    setng byte [esp + 0x18]
    movzx ebp, byte [esp + 0x18]
    cmp dword [esp + 0x14], 0x0
    setng byte [esp + 0x18]
    movzx edi, byte [esp + 0x18]
    cmp ebp, edi
    jz short .test_second_diagonal
.intersects:
    mov eax, 0x1
    jmp near .return
.test_second_diagonal:
    mov edi, esi
    sub edi, eax
    mov ebp, ecx
    sub ebp, edx
    imul ebp, edi
    mov [esp + 0x8], ebp
    mov edi, ebx
    sub edi, eax
    mov [esp + 0x4], edi
    mov edi, edx
    neg edi
    imul edi, [esp + 0x4]
    sub edi, [esp + 0x8]
    cmp dword [esp + 0x14], 0x0
    setng byte [esp + 0x18]
    movzx ebp, byte [esp + 0x18]
    mov [esp + 0x10], ebp
    test edi, edi
    setng byte [esp + 0x18]
    movzx ebp, byte [esp + 0x18]
    mov [esp + 0xc], ebp
    mov ebp, [esp + 0x10]
    cmp ebp, [esp + 0xc]
    jnz short .intersects
    sub ebx, eax
    mov [esp + 0x8], ebx
    mov ebx, esi
    sub ebx, edx
    imul ebx, [esp + 0x8]
    sub esi, eax
    sub ecx, edx
    imul esi, ecx
    sub ebx, esi
    test edi, edi
    setng al
    and eax, 0xff
    mov edx, eax
    test ebx, ebx
    setng al
    and eax, 0xff
    cmp edx, eax
    jnz near .intersects
.outside:
    xor eax, eax
.return:
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    ret word 0x4
