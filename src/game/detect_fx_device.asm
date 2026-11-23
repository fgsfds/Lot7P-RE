bits 32

; Dispatch device detection and write sound-effect device parameters or error state.
; EAX: device selector, EDX: parameter record. Preserve per-device calls and error codes.
detect_fx_device_block:
    dd CODE_BASE + .branch_4a
    dd CODE_BASE + .branch_bf
    dd CODE_BASE + .branch_fd
    dd CODE_BASE + .branch_110
    dd CODE_BASE + .branch_110
    dd CODE_BASE + .branch_12f
    dd CODE_BASE + .branch_16a
    dd CODE_BASE + .branch_fd
.branch_20:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    mov dword [FX_DEVICE], eax
    xor ebx, ebx
    cmp eax, 7
    ja near .branch_1b1
    lea edi, [edx + 4]
    lea ebp, [edx + 8]
    mov dword [esp + 0x18], edi
    jmp dword cs:[eax*4 + FX_DETECTION_TABLE]
.branch_4a:
    mov eax, esp
    call FUNCTION_275D8
    test eax, eax
    je short .branch_6a
    mov ebp, 1
    mov ebx, 0xffffffff
    mov dword [FX_ERROR], ebp
    jmp near .branch_1c1
.branch_6a:
    mov ecx, 6
    sub esp, 0x18
    lea esi, [esp + 0x18]
    mov edi, esp
    rep movsd
    call FUNCTION_277D0
    call FUNCTION_278D4
    test eax, eax
    je short .branch_a3
    mov edi, 1
    mov ebx, 0xffffffff
    mov dword [FX_ERROR], edi
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_a3:
    mov eax, dword [esp + 0x18]
    mov dword [edx], 8
    mov edx, ebp
    call FUNCTION_27860
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_bf:
    call FUNCTION_28654
    test eax, eax
    je short .branch_e3
    mov esi, 1
    mov ebx, 0xffffffff
    mov dword [FX_ERROR], esi
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_e3:
    mov eax, edi
    mov dword [edx], 8
    mov edx, ebp
    call FUNCTION_28468
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_fd:
    mov dword [edx], ebx
    mov dword [edx + 4], ebx
    mov dword [edx + 8], ebx
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_110:
    mov dword [edx], 0
    mov dword [edx + 4], 0
    mov dword [edx + 8], 0
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_12f:
    call FUNCTION_2B14C
    test eax, eax
    je short .branch_153
    mov ecx, 1
    mov ebx, 0xffffffff
    mov dword [FX_ERROR], ecx
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_153:
    mov dword [edx], 8
    mov dword [edx + 4], ebx
    mov dword [edx + 8], ebx
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_16a:
    mov eax, 0x378
    call FUNCTION_28F6C
    test eax, eax
    je short .branch_192
    mov dword [FX_ERROR], 1
    mov ebx, 0xffffffff
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_192:
    mov dword [edx], 8
    mov dword [edx + 4], 8
    mov dword [edx + 8], 1
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_1b1:
    mov edx, 2
    mov ebx, 0xffffffff
    mov dword [FX_ERROR], edx
.branch_1c1:
    mov eax, ebx
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

detect_fx_device equ detect_fx_device_block + 32
