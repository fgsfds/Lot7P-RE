bits 32

; Read the patch header and validate signature/version fields, closing the file on every path.
validate_patch_file:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov esi, edx
    call PATCH_FILE_OPEN
    mov ecx, eax
    test eax, eax
    jge short .branch_25
    neg eax
    mov word [PATCH_FILE_ERROR], ax
    mov eax, 0x10
    jmp near .branch_de
.branch_25:
    cmp eax, -1
    jne short .branch_37
    mov eax, 0x11
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_37:
    mov ebx, 0x81
    call PATCH_FILE_READ
    cmp ax, strict word 0x81
    je short .branch_5b
    mov eax, ecx
    call PATCH_FILE_CLOSE
    mov eax, 0xe
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_5b:
    mov ebx, 8
    mov edx, PATCH_FILE_SIGNATURE
    mov eax, esi
    call COMPARE_STRING_LIMIT
    test eax, eax
    je short .branch_84
    mov eax, ecx
    call PATCH_FILE_CLOSE
    mov eax, 0xe
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_84:
    mov edx, PATCH_FILE_VERSION
    lea eax, [esi + 8]
    call COMPARE_PATCH_VERSION
    test eax, eax
    jge short .branch_a9
    mov eax, ecx
    call PATCH_FILE_CLOSE
    mov eax, 0xf
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_a9:
    mov ebx, 0x3f
    lea edx, [esi + 0x81]
    mov eax, ecx
    call PATCH_FILE_READ
    cmp ax, strict word 0x3f
    je short .branch_d5
    mov eax, ecx
    call PATCH_FILE_CLOSE
    mov eax, 0xe
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_d5:
    mov eax, ecx
    call PATCH_FILE_CLOSE
    xor eax, eax
.branch_de:
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
