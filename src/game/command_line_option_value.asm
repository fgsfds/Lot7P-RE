bits 32

; Return the argument following a matching slash- or dash-prefixed option.
command_line_option_value:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov esi, eax
    mov ebx, 1
    mov edx, dword [ARGUMENT_COUNT]
    xor edi, edi
    cmp edx, ebx
    jle short .done
    mov ecx, 4
.next_argument:
    mov eax, dword [ARGUMENT_VECTOR]
    mov edx, dword [ecx + eax]
    mov ah, byte [edx]
    cmp ah, 0x2d
    je short .compare_option
    cmp ah, 0x2f
    jne short .advance_argument
.compare_option:
    inc edx
    mov eax, esi
    call COMPARE_STRING_IGNORE_CASE
    test eax, eax
    jne short .advance_argument
    mov eax, dword [ARGUMENT_VECTOR]
    inc ebx
    mov edi, dword [eax + ebx*4]
    jmp short .done
.advance_argument:
    mov ebp, dword [ARGUMENT_COUNT]
    inc ebx
    add ecx, 4
    cmp ebx, ebp
    jl short .next_argument
.done:
    mov eax, edi
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
