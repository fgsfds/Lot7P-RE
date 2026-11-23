bits 32

; Decode byte-run packets into 320-byte scanlines.
; EAX: packet data, EDX: destination, EBX: number of scanlines.
; Preserve control-byte boundaries, packet counts, and the original 320-byte row stride.
decode_fli_byte_runs:
%if !PATCHED
    push strict dword 0x28
    call CHECK_STACK
%endif
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 8
    push eax
    push edx
    push ebx
    xor esi, esi
    xor edi, edi
    mov dword [esp + 0xc], 1
    jmp near .check_line_count
.line:
    mov eax, dword [esp + 8]
    movzx eax, byte [esi + eax]
    mov dword [esp + 0x10], eax
    inc esi
    test eax, eax
    jle near .next_line
    xor ecx, ecx
    jmp short .check_packet_count
.packet:
    mov ebp, dword [esp + 8]
    movzx ebp, byte [esi + ebp]
    cmp ebp, strict dword 0x80
    jle short .check_repeat
    xor eax, eax
    inc esi
    jmp short .check_literal
.literal_byte:
    mov ebx, dword [esp + 8]
    add ebx, esi
    mov edx, dword [esp + 4]
    add edx, edi
    mov bl, byte [ebx + eax]
    mov byte [edx + eax], bl
    inc eax
.check_literal:
    mov edx, 0x100
    sub edx, ebp
    cmp eax, edx
    jl short .literal_byte
    add edi, edx
    add esi, edx
.check_repeat:
    cmp ebp, strict dword 0x80
    jge short .next_packet
    xor eax, eax
    inc esi
    jmp short .check_repeat_count
.repeat_byte:
    mov ebx, dword [esp + 8]
    mov edx, dword [esp + 4]
    add edx, edi
    mov bl, byte [esi + ebx]
    mov byte [edx + eax], bl
    inc eax
.check_repeat_count:
    cmp eax, ebp
    jl short .repeat_byte
    add edi, ebp
    inc esi
.next_packet:
    inc ecx
.check_packet_count:
    cmp ecx, dword [esp + 0x10]
    jl short .packet
.next_line:
    mov eax, dword [esp + 0xc]
    mov edi, eax
    shl edi, 2
    add edi, eax
    shl edi, 6
    inc dword [esp + 0xc]
.check_line_count:
    mov eax, dword [esp + 0xc]
    cmp eax, dword [esp]
    jle near .line
    add esp, 0x14
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
