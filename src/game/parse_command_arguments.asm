bits 32

; Count or split command-line words, preserving quoted text and backslash escapes.
parse_command_arguments:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0xc
    mov esi, edx
    mov dword [ebp - 0xc], ebx
    xor ecx, ecx
.skip_space:
    cmp byte [eax], 0x20
    je short .skip_separator
    cmp byte [eax], 9
    jne short .next_argument
.skip_separator:
    inc eax
    jmp short .skip_space
.next_argument:
    cmp byte [eax], 0
    je near .done
    cmp byte [eax], 0x22
    jne short .unquoted_argument
    inc eax
    mov dword [ebp - 8], eax
    mov edx, eax
.quoted_loop:
    cmp byte [eax], 0x22
    je near .terminate_argument
    cmp byte [eax], 0
    je near .terminate_argument
    cmp byte [eax], 0x5c
    jne short .copy_quoted_byte
    cmp byte [eax + 1], 0x22
    je short .skip_quoted_escape
    cmp byte [eax + 1], 0x5c
    jne short .copy_quoted_byte
.skip_quoted_escape:
    inc eax
.copy_quoted_byte:
    lea ebx, [eax + 1]
    test esi, esi
    je short .next_quoted_byte
    mov al, byte [eax]
    mov byte [edx], al
    inc edx
.next_quoted_byte:
    mov eax, ebx
    jmp short .quoted_loop
.unquoted_argument:
    mov dword [ebp - 8], eax
    mov edx, eax
.unquoted_loop:
    cmp byte [eax], 0
    je short .terminate_argument
    cmp byte [eax], 0x20
    je short .terminate_argument
    cmp byte [eax], 9
    je short .terminate_argument
    cmp byte [eax], 0x5c
    jne short .copy_unquoted_byte
    cmp byte [eax + 1], 0x22
    jne short .copy_unquoted_byte
    inc eax
.copy_unquoted_byte:
    lea ebx, [eax + 1]
    test esi, esi
    je short .next_unquoted_byte
    mov al, byte [eax]
    mov byte [edx], al
    inc edx
.next_unquoted_byte:
    mov eax, ebx
    jmp short .unquoted_loop
.terminate_argument:
    lea ebx, [eax + 1]
    mov dword [ebp - 4], ebx
    lea ebx, [ecx + 1]
    test esi, esi
    je short .count_next_argument
    mov edi, dword [ebp - 8]
    mov dword [esi + ecx*4], edi
    mov ecx, ebx
    cmp byte [eax], 0
    jne short .count_only
    mov byte [edx], 0
    jmp short .done
.count_only:
    mov eax, dword [ebp - 4]
    mov byte [edx], 0
    jmp near .skip_space
.count_next_argument:
    mov ecx, ebx
    cmp byte [eax], 0
    je short .done
    mov eax, dword [ebp - 4]
    jmp near .skip_space
.done:
    mov edx, dword [ebp - 0xc]
    mov dword [edx], eax
    mov eax, ecx
    leave
    pop edi
    pop esi
    pop ecx
    ret
