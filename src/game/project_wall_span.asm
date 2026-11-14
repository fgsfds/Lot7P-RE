bits 32

%include "table_sqrt.inc"

; Project one sector wall and append its visible screen span.
project_wall_span:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    push eax
    push edx
    movsx eax, dx
    shl eax, byte 0x5
    mov ecx, [eax + WALL_X]
    mov edx, [VIEW_X]
    sub ecx, edx
    mov [esp + 0x10], ecx
    mov ebp, [eax + WALL_Y]
    mov ebx, [VIEW_Y]
    sub ebp, ebx
    movsx ecx, word [eax + WALL_POINT2]
    shl ecx, byte 0x5
    mov esi, [ecx + WALL_X]
    sub esi, edx
    mov [esp + 0x14], esi
    mov ecx, [ecx + WALL_Y]
    sub ecx, ebx
    mov [esp + 0x18], ecx

    ; Queue an unvisited portal neighbor if the viewer is close to its wall line.
    mov si, [eax + WALL_NEXT_SECTOR]
    test si, si
    jl near .transform_endpoints
    test byte [eax + WALL_FLAGS], 0x20
    jnz near .transform_endpoints
    movsx eax, si
    cmp byte [eax + VISITED_SECTORS], 0x0
    jnz near .transform_endpoints
    mov eax, [esp + 0x14]
    mov ebx, [esp + 0x10]
    sub eax, ebx
    mov ebx, eax
    imul ebx, eax
    mov eax, ecx
    sub eax, ebp
    imul eax, eax
    add eax, ebx
    lookup_sqrt_abs .check_wall_length
.check_wall_length:
    mov ecx, eax
    test eax, eax
    jng short .transform_endpoints
    mov ebx, [esp + 0x10]
    imul ebx, [esp + 0x18]
    mov eax, [esp + 0x14]
    imul eax, ebp
    sub ebx, eax
    mov eax, ebx
    or eax, eax
    jns short .check_portal_distance
    neg eax
.check_portal_distance:
    shl ecx, byte 0x5
    cmp eax, ecx
    jg short .transform_endpoints
    mov bx, [SECTOR_STACK_COUNT]
    movsx eax, bx
    mov [nosplit eax * 2 + SECTOR_STACK], si
    inc ebx
    mov [SECTOR_STACK_COUNT], bx

.transform_endpoints:
    ; Rotate both endpoints to camera space with 14-bit fixed-point sine and cosine.
    mov edi, [VIEW_SIN]
    mov esi, [esp + 0x10]
    neg esi
    mov ebx, [VIEW_COS]
    mov eax, ebp
    mov ecx, 0xe
    imul ebx
    xchg eax, esi
    mov ebx, edx
    imul edi
    add eax, esi
    adc edx, ebx
    shrd eax, edx, cl
    mov [esp + 0x8], eax
    mov [esp + 0x20], eax
    mov edi, [VIEW_SIN]
    mov ebx, [VIEW_COS]
    mov eax, [esp + 0x10]
    mov esi, ebp
    mov ecx, 0xe
    imul ebx
    xchg eax, esi
    mov ebx, edx
    imul edi
    add eax, esi
    adc edx, ebx
    shrd eax, edx, cl
    mov ebp, eax
    mov edi, [VIEW_SIN]
    mov esi, [esp + 0x14]
    neg esi
    mov ebx, [VIEW_COS]
    mov eax, [esp + 0x18]
    mov ecx, 0xe
    imul ebx
    xchg eax, esi
    mov ebx, edx
    imul edi
    add eax, esi
    adc edx, ebx
    shrd eax, edx, cl
    mov [esp + 0xc], eax
    mov [esp + 0x1c], eax
    mov edi, [VIEW_SIN]
    mov ebx, [VIEW_COS]
    mov eax, [esp + 0x14]
    mov esi, [esp + 0x18]
    mov ecx, 0xe
    imul ebx
    xchg eax, esi
    mov ebx, edx
    imul edi
    add eax, esi
    adc edx, ebx
    shrd eax, edx, cl
    mov ecx, eax
    mov esi, eax

    ; Cull back-facing walls and reject walls entirely behind the viewer.
    mov ebx, [esp + 0x8]
    imul ebx, eax
    mov eax, [esp + 0xc]
    imul eax, ebp
    cmp ebx, eax
    jng short .check_positive_depth
.reject_wall:
    xor eax, eax
    jmp near PROJECT_WALL_RETURN
.check_positive_depth:
    test ebp, ebp
    jg short .project_left
    test ecx, ecx
    jng short .reject_wall
.project_left:
    ; Project the left endpoint or interpolate its depth at the screen edge.
    mov eax, ebp
    neg eax
    mov ecx, [esp + 0x20]
    cmp eax, ecx
    jg near .clip_to_left_edge
    cmp ebp, ecx
    jl short .reject_wall
    test ebp, ebp
    jz short .reject_wall
    mov edi, [VIEW_WIDTH]
    sar edi, 1
    mov eax, ecx
    mov ebx, edi
    mov ecx, ebp
    imul ebx
    idiv ecx
    add edi, eax
    movsx eax, word [SCAN_COUNT]
    shl eax, byte 0x2
    mov [eax + SCAN_LEFT], edi
    cmp dword [esp + 0x20], 0x0
    jl short .clamp_left
    lea ebx, [edi + 0x1]
    mov [eax + SCAN_LEFT], ebx
.clamp_left:
    movsx eax, word [SCAN_COUNT]
    shl eax, byte 0x2
    mov ebx, [eax + SCAN_LEFT]
    mov ecx, [VIEW_WIDTH]
    cmp ebx, ecx
    jl short .save_left_depth
    lea ebx, [ecx - 0x1]
    mov [eax + SCAN_LEFT], ebx
.save_left_depth:
    movsx eax, word [SCAN_COUNT]
    mov [eax * 4 + SCAN_LEFT_DEPTH], ebp
    jmp short .project_right
.clip_to_left_edge:
    mov eax, esi
    neg eax
    mov edi, [esp + 0x1c]
    cmp eax, edi
    jg near .reject_wall
    movsx eax, word [SCAN_COUNT]
    xor edx, edx
    mov [eax * 4 + SCAN_LEFT], edx
    mov ecx, ebp
    sub ecx, esi
    mov ebx, [esp + 0x20]
    add ecx, ebx
    sub ecx, edi
    jz near .reject_wall
    add ebx, ebp
    mov eax, esi
    sub eax, ebp
    imul ebx
    idiv ecx
    lea ebx, [eax + ebp]
    movsx eax, word [SCAN_COUNT]
    mov [eax * 4 + SCAN_LEFT_DEPTH], ebx

.project_right:
    ; Project or clip the right endpoint.
    mov edi, [esp + 0x1c]
    cmp esi, edi
    jl near .clip_to_right_edge
    mov eax, esi
    neg eax
    cmp eax, edi
    jg near .reject_wall
    test esi, esi
    jz near .reject_wall
    mov edi, [VIEW_WIDTH]
    sar edi, 1
    mov eax, [esp + 0x1c]
    mov ebx, edi
    mov ecx, esi
    imul ebx
    idiv ecx
    add edi, eax
    movsx eax, word [SCAN_COUNT]
    shl eax, byte 0x2
    dec edi
    mov [eax + SCAN_RIGHT], edi
    cmp dword [esp + 0x1c], 0x0
    jl short .clamp_right
    lea ecx, [edi + 0x1]
    mov [eax + SCAN_RIGHT], ecx
.clamp_right:
    movsx eax, word [SCAN_COUNT]
    shl eax, byte 0x2
    mov ebx, [eax + SCAN_RIGHT]
    mov edi, [VIEW_WIDTH]
    cmp ebx, edi
    jl short .save_right_depth
    lea ebx, [edi - 0x1]
    mov [eax + SCAN_RIGHT], ebx
.save_right_depth:
    movsx eax, word [SCAN_COUNT]
    mov [eax * 4 + SCAN_RIGHT_DEPTH], esi
    jmp short .check_span
.clip_to_right_edge:
    cmp ebp, [esp + 0x20]
    jl near .reject_wall
    mov ebx, [VIEW_WIDTH]
    dec ebx
    movsx eax, word [SCAN_COUNT]
    mov [eax * 4 + SCAN_RIGHT], ebx
    mov ecx, edi
    mov edx, [esp + 0x20]
    sub ecx, edx
    add ecx, ebp
    sub ecx, esi
    jz near .reject_wall
    mov ebx, ebp
    sub ebx, edx
    mov eax, esi
    sub eax, ebp
    imul ebx
    idiv ecx
    lea ebx, [eax + ebp]
    movsx eax, word [SCAN_COUNT]
    mov [eax * 4 + SCAN_RIGHT_DEPTH], ebx

.check_span:
    ; Keep only a nonempty span with positive depths at both edges.
    movsx ecx, word [SCAN_COUNT]
    mov eax, ecx
    shl eax, byte 0x2
    cmp dword [eax + SCAN_LEFT_DEPTH], 0x0
    jng near .reject_wall
    cmp dword [eax + SCAN_RIGHT_DEPTH], 0x0
    jng near .reject_wall
    mov ebx, [eax + SCAN_LEFT]
    cmp ebx, [eax + SCAN_RIGHT]
    jg near .reject_wall
    mov ebx, [esp + 0x4]
    mov [nosplit ecx * 2 + SCAN_SECTOR], bx
    mov ebx, [esp]
    mov [nosplit ecx * 2 + SCAN_WALL], bx
    mov ebx, [esp + 0x20]
    mov [eax + SCAN_LEFT_VIEW_X], ebx
    mov [eax + SCAN_LEFT_VIEW_DEPTH], ebp
    mov ebx, [esp + 0x1c]
    mov [eax + SCAN_RIGHT_VIEW_X], ebx
    mov [eax + SCAN_RIGHT_VIEW_DEPTH], esi
    mov eax, 0x1
    inc word [SCAN_COUNT]
    jmp near PROJECT_WALL_RETURN
