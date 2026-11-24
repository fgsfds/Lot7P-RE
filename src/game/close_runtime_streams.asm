bits 32

; Close runtime streams through both standard-stream inclusion entries.
close_runtime_streams:
    xor eax, eax
    jmp short .branch_9
    mov eax, 5
.branch_9:
    push ebx
    push ecx
    push edx
    imul eax, eax, 0x1a
    mov ecx, STANDARD_STREAMS
    xor edx, edx
    add ecx, eax
    mov eax, dword [STREAM_LIST]
    jmp short .branch_3c
.branch_1f:
    mov ebx, dword [eax]
    mov eax, dword [eax + 4]
    test byte [eax + 0xd], 0x40
    jne short .branch_2e
    cmp eax, ecx
    jb short .branch_3a
.branch_2e:
    test byte [eax + 0xc], 3
    je short .branch_3a
    call FUNCTION_25284
    inc edx
.branch_3a:
    mov eax, ebx
.branch_3c:
    test eax, eax
    jne short .branch_1f
    mov eax, edx
    pop edx
    pop ecx
    pop ebx
    ret
