bits 32

%define CHECKSUM_TABLE (MAP_VERSION - 0xe234c)

; Accumulate the 16-bit packet checksum using the byte lookup table.
packet_checksum:
    push ebx
    push ecx
    push esi
    push edi
    mov esi, eax
    mov edi, edx
    xor edx, edx
    xor eax, eax
    jmp .check_length
.next_byte:
    xor ecx, ecx
    mov cl, [esi + eax]
    mov ebx, edx
    sar ebx, 8
    and ebx, 0xffff
    xor ebx, ecx
    shl edx, 8
    and edx, 0xffff
    xor edx, [ebx*4 + CHECKSUM_TABLE]
    inc eax
.check_length:
    movsx ebx, di
    cmp eax, ebx
    jl .next_byte
    mov eax, edx
    and eax, 0xffff
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
