bits 32

; Decode line-delta packets with skip bytes and literal or repeated pixels.
; EAX: packet data, EDX: destination. Preserve partial AX/DX writes and 32-bit arithmetic.
; FRAME_RETURN is the five-pop/RET tail of read_fli_frame, not a separate callee.
decode_fli_delta:
%if !PATCHED
    push strict dword 0x34
    call CHECK_STACK
%endif
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    mov ebp, eax
    mov dword [esp], edx
    movzx edi, byte [eax + 1]
    shl edi, 8
    movzx eax, byte [eax]
    add eax, edi
    mov edi, eax
    shl edi, 2
    add edi, eax
    shl edi, 6
    mov dword [esp + 4], edi
    movzx ax, byte [ebp + 3]
    shl eax, 8
    movzx dx, byte [ebp + 2]
    add eax, edx
    mov dword [esp + 8], eax
    mov dword [esp + 0x10], 0
    mov esi, 4
    jmp near .check_line_count
.line:
    movzx ax, byte [esi + ebp]
    mov dword [esp + 0x18], eax
    inc esi
    test ax, ax
    jle near .next_line
    mov dword [esp + 0xc], 0
    jmp near .check_packet_count
.packet:
    movzx eax, byte [esi + ebp]
    add edi, eax
    inc esi
    movzx ax, byte [esi + ebp]
    mov dword [esp + 0x14], eax
    cmp ax, strict word 0x80
    jge short .check_repeat
    xor ebx, ebx
    inc esi
    jmp short .check_literal
.literal_byte:
    lea edx, [esi + ebp]
    movsx eax, bx
    add edx, eax
    mov ecx, dword [esp]
    add ecx, edi
    add eax, ecx
    mov dl, byte [edx]
    mov byte [eax], dl
    inc ebx
.check_literal:
    cmp bx, word [esp + 0x14]
    jl short .literal_byte
    movsx eax, word [esp + 0x14]
    add edi, eax
    add esi, eax
.check_repeat:
    cmp word [esp + 0x14], 0x80
    jle short .next_packet
    xor ebx, ebx
    inc esi
    jmp short .check_repeat_count
.repeat_byte:
    mov ecx, dword [esp]
    add ecx, edi
    add eax, ecx
    mov dl, byte [esi + ebp]
    mov byte [eax], dl
    inc ebx
.check_repeat_count:
    movsx edx, word [esp + 0x14]
    mov eax, 0x100
    sub eax, edx
    mov edx, eax
    movsx eax, bx
    cmp eax, edx
    jl short .repeat_byte
    add edi, edx
    inc esi
.next_packet:
    inc dword [esp + 0xc]
.check_packet_count:
    mov eax, dword [esp + 0xc]
    cmp ax, word [esp + 0x18]
    jl near .packet
.next_line:
    add dword [esp + 4], strict dword 0x140
    mov edi, dword [esp + 4]
    inc dword [esp + 0x10]
.check_line_count:
    mov eax, dword [esp + 0x10]
    cmp ax, word [esp + 8]
    jl near .line
    add esp, 0x1c
    jmp near FRAME_RETURN
