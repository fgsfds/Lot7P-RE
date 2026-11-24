bits 32

; Allocate command-line argument storage and publish the runtime and game argc/argv values.
build_command_arguments:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 8
    lea ebx, [ebp - 8]
    mov eax, dword [RAW_COMMAND_LINE]
    xor edx, edx
    call PARSE_COMMAND_ARGUMENTS
    inc eax
    mov ecx, dword [ebp - 8]
    mov dword [ebp - 4], eax
    sub ecx, dword [RAW_COMMAND_LINE]
    shl eax, 2
    inc ecx
    add eax, 4
    add eax, ecx
    call ALLOCATE_MEMORY
    mov edx, eax
    test eax, eax
    je short .allocation_failed
    mov esi, dword [RAW_COMMAND_LINE]
    add eax, ecx
    mov edi, edx
    mov dword [ARGUMENT_VECTOR], eax
    push es
    mov eax, ds
    mov es, eax
    push edi
    mov eax, ecx
    shr ecx, 2
    repne movsd
    db 0x8a, 0xc8 ; mov cl, al (original register encoding)
    and cl, 3
    repne movsb
    pop edi
    pop es
    mov eax, dword [ARGUMENT_VECTOR]
    mov ebx, dword [PROGRAM_NAME]
    mov dword [eax], ebx
    mov ecx, dword [ARGUMENT_VECTOR]
    lea ebx, [ebp - 8]
    add ecx, 4
    mov eax, edx
    mov edx, ecx
    call PARSE_COMMAND_ARGUMENTS
    mov eax, dword [ebp - 4]
    mov edx, dword [ARGUMENT_VECTOR]
    mov dword [edx + eax*4], 0
    jmp short .publish_arguments
.allocation_failed:
    mov dword [ARGUMENT_VECTOR], eax
.publish_arguments:
    mov dword [ARGUMENT_COUNT], eax
    mov eax, dword [ebp - 4]
    mov dword [GAME_ARGUMENT_COUNT], eax
    mov eax, dword [ARGUMENT_VECTOR]
    mov dword [GAME_ARGUMENT_VECTOR], eax
    leave
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
