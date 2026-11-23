bits 32

; Read a 128-byte AF11h animation header, position frames, and decode them.
; EAX: filename, EDX: delay override, EBX: starting frame counter.
; The patched player adds input-status checks and returns the saved frame result on early exit.
; Preserve the original invalid-header path and saved-position behavior.
play_fli:
%if PATCHED
    push ecx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    mov edi, edx
    mov dword [esp + 0x80], ebx
    mov edx, READ_BINARY
    call OPEN_FILE
    mov ebp, eax
    mov esi, eax
    test eax, eax
    jne short .branch_0
    mov eax, 0x51
    jmp near .branch_9
.branch_0:
    mov eax, esp
    mov edx, 1
    mov ebx, 0x80
    mov ecx, ebp
    call READ_ITEMS
    cmp eax, 0x80
    je short .branch_1
    mov eax, ebp
    call CLOSE_FILE
    mov eax, 0x53
    jmp near .branch_9
.branch_1:
    cmp word [esp + 4], 0xaf11
    je short .branch_2
    mov eax, 0x40
    jmp near .branch_9
.branch_2:
    mov edx, dword [FLI_FRAMEBUFFER]
    mov eax, ebp
    call READ_FLI_FRAME
    mov ecx, eax
    test ax, ax
    jl short .branch_3
    mov eax, ebp
    xor edx, edx
    mov ebx, 1
    call SEEK_FILE
    mov eax, ebp
    call TELL_FILE
    mov dword [esp + 0x84], eax
.branch_3:
    test edi, edi
    jge short .branch_4
    movsx edi, word [esp + 0x10]
.branch_4:
    mov eax, esi
    mov edx, dword [esp + 0x84]
    xor ebx, ebx
    call SEEK_FILE
    mov ebx, dword [esp + 0x80]
    jmp short .branch_8
.branch_5:
    call FUNCTION_INPUT_STATUS
    test eax, eax
    je short .branch_6
    mov eax, esi
    call CLOSE_FILE
    movsx eax, cx
    jmp short .branch_9
.branch_6:
    mov eax, edi
    call FUNCTION_DELAY
    mov edx, dword [FLI_FRAMEBUFFER]
    mov eax, esi
    call READ_FLI_FRAME
    mov edx, eax
    mov ecx, eax
    call FUNCTION_INPUT_STATUS
    test eax, eax
    je short .branch_7
    mov eax, esi
    call CLOSE_FILE
    movsx eax, dx
    jmp short .branch_9
.branch_7:
    inc ebx
.branch_8:
    cmp bx, word [esp + 6]
    jl short .branch_5
    mov eax, esi
    call CLOSE_FILE
    xor eax, eax
.branch_9:
%else
    push strict dword 0x9c
    call CHECK_STACK
    push ecx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    mov edi, edx
    mov dword [esp + 0x80], ebx
    mov edx, READ_BINARY
    call OPEN_FILE
    mov ebp, eax
    mov esi, eax
    test eax, eax
    jne short .branch_0
    mov eax, 0x51
    jmp near .branch_7
.branch_0:
    mov eax, esp
    mov edx, 1
    mov ebx, 0x80
    mov ecx, ebp
    call READ_ITEMS
    cmp eax, 0x80
    je short .branch_1
    mov eax, ebp
    call CLOSE_FILE
    mov eax, 0x53
    jmp near .branch_7
.branch_1:
    cmp word [esp + 4], 0xaf11
    je short .branch_2
    mov eax, 0x40
    jmp near .branch_7
.branch_2:
    mov edx, dword [FLI_FRAMEBUFFER]
    mov eax, ebp
    call READ_FLI_FRAME
    test ax, ax
    jl short .branch_3
    mov eax, ebp
    xor edx, edx
    mov ebx, 1
    call SEEK_FILE
    mov eax, ebp
    call TELL_FILE
    mov dword [esp + 0x84], eax
.branch_3:
    test edi, edi
    jge short .branch_4
    movsx edi, word [esp + 0x10]
.branch_4:
    mov eax, esi
    mov edx, dword [esp + 0x84]
    xor ebx, ebx
    call SEEK_FILE
    mov ebx, dword [esp + 0x80]
    jmp short .branch_6
.branch_5:
    mov eax, edi
    call FUNCTION_DELAY
    mov edx, dword [FLI_FRAMEBUFFER]
    mov eax, esi
    call READ_FLI_FRAME
    inc ebx
.branch_6:
    cmp bx, word [esp + 6]
    jl short .branch_5
    mov eax, esi
    call CLOSE_FILE
    xor eax, eax
.branch_7:
%endif
    add esp, strict dword 0x88
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
