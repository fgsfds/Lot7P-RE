bits 32

; Test XY segment intersection and interpolate the hit X, Y, and Z.
intersect_segments:
    push esi
    push edi
    push ebp
    sub esp, 0x18
    mov edi, eax
    mov esi, edx
    mov [esp + 0x10], ebx
    mov ebp, [esp + 0x3c]
    cmp word [esp + 0x4c], 0x0
    jnz near .cross_products
    mov edx, [esp + 0x30]
    cmp eax, edx
    jnl short .reject_right_of_segment
    mov ebx, [esp + 0x38]
    cmp eax, ebx
    jnl short .reject_right_of_segment
    cmp ecx, edx
    jnl short .reject_right_of_segment
    cmp ecx, ebx
    jl near .miss
.reject_right_of_segment:
    mov ebx, [esp + 0x30]
    cmp edi, ebx
    jng short .reject_below_segment
    mov eax, [esp + 0x38]
    cmp edi, eax
    jng short .reject_below_segment
    cmp ecx, ebx
    jng short .reject_below_segment
    cmp ecx, eax
    jg near .miss
.reject_below_segment:
    cmp esi, [esp + 0x34]
    jnl short .reject_above_segment
    cmp esi, ebp
    jnl short .reject_above_segment
    mov eax, [esp + 0x28]
    cmp eax, [esp + 0x34]
    jnl short .reject_above_segment
    cmp ebp, eax
    jg near .miss
.reject_above_segment:
    cmp esi, [esp + 0x34]
    jng short .cross_products
    cmp esi, ebp
    jng short .cross_products
    mov eax, [esp + 0x28]
    cmp eax, [esp + 0x34]
    jng short .cross_products
    cmp ebp, eax
    jl near .miss
.cross_products:
    xor ebx, ebx
    mov [esp + 0x14], ebx
    mov eax, [esp + 0x30]
    sub eax, edi
    mov edx, [esp + 0x28]
    sub edx, esi
    mov [esp + 0x4], edx
    imul edx, eax
    mov [esp], edx
    mov edx, [esp + 0x34]
    sub edx, esi
    mov eax, ecx
    sub eax, edi
    imul edx, eax
    mov ebx, [esp]
    sub ebx, edx
    mov edx, ebx
    mov ebx, [esp + 0x38]
    sub ebx, edi
    imul ebx, [esp + 0x4]
    mov [esp], ebx
    mov ebx, ebp
    sub ebx, esi
    imul eax, ebx
    mov ebx, [esp]
    sub ebx, eax
    mov eax, ebx
    test edx, edx
    jg short .check_first_side_order
    test ebx, ebx
    jnl short .test_second_segment
.check_first_side_order:
    test edx, edx
    jl near .require_hit
    test eax, eax
    jg near .require_hit
.test_second_segment:
    mov edx, edi
    sub edx, [esp + 0x30]
    mov eax, ebp
    mov ebx, [esp + 0x34]
    sub eax, ebx
    imul edx, eax
    mov [esp + 0x4], edx
    mov edx, esi
    sub edx, ebx
    mov ebx, [esp + 0x38]
    sub ebx, [esp + 0x30]
    mov [esp], ebx
    imul edx, ebx
    mov ebx, [esp + 0x4]
    sub ebx, edx
    mov edx, ebx
    mov ebx, ecx
    sub ebx, [esp + 0x30]
    imul ebx, eax
    mov [esp + 0x4], ebx
    mov eax, [esp + 0x28]
    sub eax, [esp + 0x34]
    imul eax, [esp]
    mov ebx, [esp + 0x4]
    sub ebx, eax
    mov eax, ebx
    test edx, edx
    jg short .check_second_side_order
    test ebx, ebx
    jnl short .record_hit
.check_second_side_order:
    test edx, edx
    jl short .check_mode
    test eax, eax
    jg short .check_mode
.record_hit:
    mov dword [esp + 0x14], 0x1
.check_mode:
    cmp word [esp + 0x4c], 0x1
    jnz short .require_hit
    or eax, eax
    jns short .first_magnitude
    neg eax
.first_magnitude:
    mov ebx, eax
    mov eax, edx
    or eax, eax
    jns short .second_magnitude
    neg eax
.second_magnitude:
    cmp ebx, eax
    jl short .calculate_intersection
.require_hit:
    cmp word [esp + 0x14], 0x1
    jnz near .miss
.calculate_intersection:
    mov eax, ecx
    sub eax, edi
    mov edx, [esp + 0x34]
    sub edx, ebp
    mov ebp, eax
    imul ebp, edx
    mov ebx, [esp + 0x30]
    sub ebx, [esp + 0x38]
    mov ecx, [esp + 0x28]
    sub ecx, esi
    mov [esp + 0x8], ecx
    imul ecx, ebx
    sub ebp, ecx
    mov ecx, [esp + 0x30]
    sub ecx, edi
    imul ecx, edx
    mov edx, [esp + 0x34]
    sub edx, esi
    imul ebx, edx
    mov edx, ecx
    sub edx, ebx
    mov [esp + 0xc], edx
    test ebp, ebp
    jnz short .interpolate
    mov eax, [esp + 0x40]
    mov [eax], edi
    mov eax, [esp + 0x44]
    mov [eax], esi
    mov eax, [esp + 0x10]
    mov edx, [esp + 0x48]
    mov [edx], eax
    jmp short .hit
.interpolate:
    mov ebx, edx
    mov ecx, ebp
    imul ebx
    idiv ecx
    add edi, eax
    mov eax, [esp + 0x40]
    mov [eax], edi
    mov eax, [esp + 0x8]
    mov ebx, [esp + 0xc]
    mov ecx, ebp
    imul ebx
    idiv ecx
    add esi, eax
    mov eax, [esp + 0x44]
    mov [eax], esi
    mov eax, [esp + 0x2c]
    mov esi, [esp + 0x10]
    sub eax, esi
    mov ebx, [esp + 0xc]
    mov ecx, ebp
    imul ebx
    idiv ecx
    lea edx, [esi+eax]
    mov eax, [esp + 0x48]
    mov [eax], edx
.hit:
    mov eax, 0x1
    jmp short .return
.miss:
    xor eax, eax
.return:
    add esp, 0x18
    pop ebp
    pop edi
    pop esi
    ret word 0x28
