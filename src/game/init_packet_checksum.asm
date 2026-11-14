bits 32

%define CHECKSUM_TABLE (MAP_VERSION - 0xe234c)
%define RETURN_SAVED_REGISTERS 0x194

; Generate the 256 entries for the 16-bit polynomial 0x1021.
initialize_checksum_table:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    xor edi, edi
    mov esi, 0x1021
.next_entry:
    mov edx, edi
    shl edx, 8
    xor eax, eax
    mov ebx, 8
.next_bit:
    mov ecx, edx
    xor ecx, eax
    and ecx, 0x8000
    add eax, eax
    and eax, 0xffff
    test ecx, ecx
    jle .shift_input
    xor eax, esi
.shift_input:
    add edx, edx
    and edx, 0xffff
    dec ebx
    cmp ebx, 1
    jge .next_bit
    xor edx, edx
    mov dx, ax
    mov [edi*4 + CHECKSUM_TABLE], edx
    inc edi
    cmp edi, 256
    jl .next_entry
    jmp near RETURN_SAVED_REGISTERS
