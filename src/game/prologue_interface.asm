bits 32

; Draw the interface frame and, when requested, the three selected tiles.
draw_control_frame:
    push esi
    push edi
    push ebp
    sub esp, 0x4
    mov edi, eax
    mov esi, edx
    mov ebp, ebx
    mov [esp], ecx
    push dword 0x2
    add eax, 0x58
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x86]
    mov edx, esi
    mov ebx, 0x265
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x9d]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0xcb]
    mov edx, esi
    mov ebx, 0x266
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0xe2]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    lea eax, [edi + 0x110]
    mov edx, esi
    mov ebx, 0x267
    xor ecx, ecx
    call DRAW_TILE
    cmp dword [esp + 0x18], 0x0
    jz near FRAME_EPILOGUE
    push dword 0x2
    lea ebx, [ebp + 0x267]
    lea eax, [edi + 0x6f]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    mov ebx, [esp + 0x4]
    add ebx, 0x267
    lea eax, [edi + 0xb4]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x2
    mov ebx, [esp + 0x18]
    add ebx, 0x267
    lea eax, [edi + 0xf9]
    mov edx, esi
    xor ecx, ecx
    call DRAW_TILE
    jmp near FRAME_EPILOGUE

; Draw the stacked control tiles and alternate the selection marker.
draw_control_menu:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10
    mov ecx, 0x4
    mov edi, esp
    mov esi, MENU_ROWS
    rep movsd
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x4]
    mov ebx, 0x285
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x4]
    mov ebx, 0x286
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x8]
    mov ebx, 0x287
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x8]
    mov ebx, 0x288
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0xc]
    mov ebx, 0x289
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0xc]
    mov ebx, 0x288
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0x7e
    mov edx, [esp + 0x10]
    mov ebx, 0x28c
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    mov eax, 0xc8
    mov edx, [esp + 0x10]
    mov ebx, 0x28d
    xor ecx, ecx
    call DRAW_TILE
    push dword 0x3
    movsx ebx, word [MARKER_FRAME]
    add ebx, 0x272
    movsx eax, word [MENU_SELECTION]
    mov edx, [esp + eax * 4 + 0x4]
    mov eax, 0x45
    xor ecx, ecx
    call DRAW_TILE
    mov eax, 0x1
    sub ax, [MARKER_FRAME]
    mov [MARKER_FRAME], ax
    add esp, 0x10
    jmp near MENU_EPILOGUE

; Four code-object pointers follow the two-byte alignment instruction.
    db 0x8b, 0xc0  ; mov eax, eax
    dd FIRST_MENU_CASE, FIRST_MENU_CASE + 0x25, FIRST_MENU_CASE + 0x1a, FIRST_MENU_CASE + 0x25
