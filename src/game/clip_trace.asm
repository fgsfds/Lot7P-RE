bits 32

%include "clip_lines.inc"

; Relative targets for shared epilogues in the original code object.
%define RETURN_NUDGE (-0x9556)
%define RETURN_TRACE (-0x8a63)

; Move the point by single units until it is on the allowed side.
nudge_from_clip_line:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov ecx, eax
    mov [esp + 0x8], ebx
    xor ebx, ebx
    mov [esp + 0x4], ebx
    xor ebp, ebp
    movsx eax, word [esp + 0x8]
    mov ebx, [eax*4 + CLIP_X2]
    cmp ebx, [eax*4 + CLIP_X1]
    jng short .x_negative
    mov ebp, 0x1
.x_negative:
    movsx eax, word [esp + 0x8]
    mov ebx, [eax*4 + CLIP_X2]
    cmp ebx, [eax*4 + CLIP_X1]
    jnl short .y_positive
    mov ebp, 0xffffffff
.y_positive:
    movsx eax, word [esp + 0x8]
    mov ebx, [eax*4 + CLIP_Y2]
    cmp ebx, [eax*4 + CLIP_Y1]
    jng short .y_negative
    mov dword [esp + 0x4], 0xffffffff
.y_negative:
    movsx eax, word [esp + 0x8]
    mov ebx, [eax*4 + CLIP_Y2]
    cmp ebx, [eax*4 + CLIP_Y1]
    jnl short .measure_x
    mov dword [esp + 0x4], 0x1
.measure_x:
    movsx ebx, word [esp + 0x8]
    mov eax, [ebx*4 + CLIP_X2]
    sub eax, [ebx*4 + CLIP_X1]
    or eax, eax
    jns short .measure_y
    neg eax
.measure_y:
    mov esi, eax
    mov eax, [ebx*4 + CLIP_Y2]
    sub eax, [ebx*4 + CLIP_Y1]
    or eax, eax
    jns short .choose_axis
    neg eax
.choose_axis:
    cmp esi, eax
    setng al
    xor ah, ah
    mov [esp + 0xc], ax

    ; Measure the signed side of the point relative to the clip line.
    movsx eax, word [esp + 0x8]
    mov ebx, [eax*4 + CLIP_X2]
    mov esi, [eax*4 + CLIP_X1]
    sub ebx, esi
    mov esi, ebx
    mov ebx, [edx]
    mov edi, [eax*4 + CLIP_Y1]
    sub ebx, edi
    imul esi, ebx
    mov [esp], esi
    mov esi, [eax*4 + CLIP_Y2]
    sub esi, edi
    mov ebx, [ecx]
    sub ebx, [eax*4 + CLIP_X1]
    imul ebx, esi
    mov eax, [esp]
    sub eax, ebx
    mov ebx, eax
.check_side:
    test ebx, ebx
    jg near RETURN_NUDGE
    cmp word [esp + 0xc], 0x0
    jnz short .adjust_y
    mov eax, [esp + 0x4]
    add [ecx], eax
    jmp short .alternate_axis
.adjust_y:
    add [edx], ebp

    ; Alternate axes when the previous adjustment did not clear the line.
.alternate_axis:
    xor byte [esp + 0xc], 0x1
    movsx eax, word [esp + 0x8]
    mov edi, [eax*4 + CLIP_X2]
    sub edi, [eax*4 + CLIP_X1]
    mov ebx, [edx]
    mov esi, [eax*4 + CLIP_Y1]
    sub ebx, esi
    imul edi, ebx
    mov ebx, [eax*4 + CLIP_Y2]
    sub ebx, esi
    mov esi, ebx
    mov ebx, [ecx]
    sub ebx, [eax*4 + CLIP_X1]
    imul ebx, esi
    sub edi, ebx
    mov ebx, edi
    jmp short .check_side

; Return the blocking line index and write the permitted XY destination.
trace_clip_lines:
    push esi
    push edi
    push ebp
    sub esp, 0x34
    mov [esp + 0x24], eax
    mov [esp + 0x28], edx
    sar ebx, 0xe
    add eax, ebx
    mov [esp + 0x10], eax
    sar ecx, 0xe
    add edx, ecx
    mov [esp + 0x14], edx
    mov edx, [esp + 0x44]
    mov [edx], eax
    mov eax, [esp + 0x14]
    mov edx, [esp + 0x48]
    mov [edx], eax
    mov dword [esp + 0x2c], 0xffffffff
    xor ebx, ebx
    mov [esp + 0x30], ebx
    jmp near .check_line_count
.read_line:
    cwde
    mov edx, [eax*4 + CLIP_X1]
    mov [esp + 0x20], edx
    mov edx, [eax*4 + CLIP_Y1]
    mov [esp + 0x1c], edx
    mov edx, [eax*4 + CLIP_X2]
    mov [esp + 0x8], edx
    mov eax, [eax*4 + CLIP_Y2]
    mov [esp + 0xc], eax
    sub edx, [esp + 0x20]
    mov eax, [esp + 0x28]
    mov ecx, [esp + 0x1c]
    sub eax, ecx
    mov esi, edx
    imul esi, eax
    mov ebx, [esp + 0x24]
    sub ebx, [esp + 0x20]
    mov eax, [esp + 0xc]
    sub eax, ecx
    imul ebx, eax
    sub esi, ebx
    mov ebx, [esp + 0x14]
    sub ebx, ecx
    imul ebx, edx
    mov edi, [esp + 0x10]
    sub edi, [esp + 0x20]
    imul edi, eax
    sub ebx, edi

    ; The trace must cross from the permitted side of this line.
    test esi, esi
    jl near .next_line
    test ebx, ebx
    jnl near .next_line
    mov ebx, [esp + 0x10]
    sub ebx, [esp + 0x24]
    mov edi, [esp + 0x1c]
    sub edi, [esp + 0x28]
    mov ecx, ebx
    imul ecx, edi
    mov [esp + 0x4], ecx
    mov ebp, [esp + 0x20]
    sub ebp, [esp + 0x24]
    mov edi, [esp + 0x14]
    sub edi, [esp + 0x28]
    imul ebp, edi
    mov ecx, [esp + 0x4]
    sub ecx, ebp
    mov [esp], ecx
    mov ebp, [esp + 0xc]
    sub ebp, [esp + 0x28]
    imul ebp, ebx
    mov ebx, [esp + 0x8]
    mov ecx, [esp + 0x24]
    sub ebx, ecx
    imul ebx, edi
    sub ebp, ebx
    mov ebx, ebp

    ; The clip line endpoints must straddle the movement segment.
    cmp dword [esp], 0x0
    jg near .next_line
    test ebp, ebp
    jng near .next_line
    mov ebx, [esp + 0x28]
    sub ebx, [esp + 0x14]
    mov edi, edx
    imul edi, ebx
    mov ebx, ecx
    sub ebx, [esp + 0x10]
    imul eax, ebx
    sub edi, eax
    jz near .next_line
    mov ebp, 0x100

    ; Interpolate the intersection and back off until it clears the line.
.interpolate:
    mov eax, [esp + 0x10]
    sub eax, [esp + 0x24]
    mov ebx, esi
    mov ecx, edi
    imul ebx
    idiv ecx
    mov edx, [esp + 0x24]
    add edx, eax
    mov [esp + 0x18], edx
    mov eax, [esp + 0x14]
    sub eax, [esp + 0x28]
    mov ebx, esi
    mov ecx, edi
    imul ebx
    idiv ecx
    mov edx, [esp + 0x28]
    add edx, eax
    mov ebx, [esp + 0x8]
    sub ebx, [esp + 0x20]
    mov eax, edx
    mov ecx, [esp + 0x1c]
    sub eax, ecx
    imul ebx, eax
    mov [esp + 0x4], ebx
    mov ebx, [esp + 0x18]
    sub ebx, [esp + 0x20]
    mov eax, [esp + 0xc]
    sub eax, ecx
    imul eax, ebx
    mov ebx, [esp + 0x4]
    sub ebx, eax
    mov eax, ebx
    dec esi
    dec ebp
    test ebp, ebp
    jnl short .check_clearance
    mov eax, [esp + 0x24]
    mov edx, [esp + 0x44]
    mov [edx], eax
    mov eax, [esp + 0x28]
    mov edx, [esp + 0x48]
    mov [edx], eax
    movsx eax, word [esp + 0x30]
    jmp near .return
.check_clearance:
    test ebx, ebx
    jng near .interpolate

    ; Keep the nearest hit by Manhattan distance from the start.
    mov eax, [esp + 0x24]
    sub eax, [esp + 0x18]
    or eax, eax
    jns short .distance_y
    neg eax
.distance_y:
    mov ebx, eax
    mov eax, [esp + 0x28]
    sub eax, edx
    or eax, eax
    jns short .candidate_distance
    neg eax
.candidate_distance:
    lea esi, [ebx + eax]
    mov eax, [esp + 0x24]
    mov ebx, [esp + 0x44]
    sub eax, [ebx]
    or eax, eax
    jns short .best_distance_y
    neg eax
.best_distance_y:
    mov ebx, eax
    mov eax, [esp + 0x28]
    mov ecx, [esp + 0x48]
    sub eax, [ecx]
    or eax, eax
    jns short .compare_distance
    neg eax
.compare_distance:
    add eax, ebx
    cmp esi, eax
    jnl short .next_line
    mov eax, [esp + 0x18]
    mov ebx, [esp + 0x44]
    mov [ebx], eax
    mov [ecx], edx
    mov eax, [esp + 0x30]
    mov [esp + 0x2c], eax
.next_line:
    inc dword [esp + 0x30]
.check_line_count:
    mov eax, [esp + 0x30]
    cmp ax, [CLIP_COUNT]
    jl near .read_line
    movsx eax, word [esp + 0x2c]
.return:
    add esp, 0x34
    jmp near RETURN_TRACE
