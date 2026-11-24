bits 32

; Audio/library operation at retail campaign 0x29cd5; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_dispatch_29cd5:
; 4 symbolic dispatch code pointers
    dd CODE_BASE + .branch_c5
    dd CODE_BASE + .branch_8c
    dd CODE_BASE + .branch_98
    dd CODE_BASE + .branch_af
.branch_10:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    cmp dword [STATE_1F6C], 0
    jne short .branch_34
    mov edi, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], edi
    jmp near FUNCTION_29AA7
.branch_34:
    mov edx, dword [STATE_1F70]
    cmp edx, 1
    jb short .branch_48
    jbe short .branch_53
    cmp edx, 6
    je short .branch_5a
    jmp short .branch_64
.branch_48:
    test edx, edx
    jne short .branch_64
    call FUNCTION_26CA8
    jmp short .branch_5f
.branch_53:
    call FUNCTION_280EC
    jmp short .branch_5f
.branch_5a:
    call FUNCTION_28F68
.branch_5f:
    mov dword [STATE_1F88], eax
.branch_64:
    mov ebx, 1
    mov ecx, 0x80808080
    mov eax, dword [STATE_1F88]
    mov dword [STATE_1F80], ebx
    mov dword [STATE_1F8C], ecx
    cmp eax, 3
    ja short .branch_c5
    jmp dword cs:[eax*4 + CODE_29CD5]
.branch_8c:
    mov dword [STATE_1F80], 2
    jmp short .branch_c5
.branch_98:
    mov ebp, 2
    mov eax, 0x80008000
    mov dword [STATE_1F80], ebp
    mov dword [STATE_1F8C], eax
    jmp short .branch_c5
.branch_af:
    mov esi, 4
    mov edi, 0x80008000
    mov dword [STATE_1F80], esi
    mov dword [STATE_1F8C], edi
.branch_c5:
    mov eax, dword [STATE_1F80]
    shl eax, 8
    mov dword [STATE_1F7C], eax
    mov ebx, eax
    mov eax, 0x1000
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [STATE_1F84], eax
    jmp near FUNCTION_29AA5
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov ecx, 0x400
    mov eax, dword [STATE_1F8C]
    mov edi, dword [STATE_EC7AC]
    mov ebx, 1
    cld
    push es
    push ds
    pop es
    rep stosd
    pop es
    xor edx, edx
    mov eax, dword [STATE_1F70]
    mov dword [STATE_1FA8], edx
    mov dword [STATE_1FA4], ebx
    cmp eax, ebx
    jb short .branch_12e
    jbe short .branch_16c
    cmp eax, 6
    je short .branch_19a
    jmp near FUNCTION_29AA8
.branch_12e:
    test eax, eax
    jne near FUNCTION_29AA8
    push strict dword CODE_298A8
    mov edx, 0x1000
    mov edi, dword [STATE_1F88]
    mov ecx, dword [STATE_EEBF8]
    push edi
    mov ebx, dword [STATE_1F84]
    mov eax, dword [STATE_EC7AC]
    call FUNCTION_26FC8
    call FUNCTION_26CA0
.branch_162:
    mov dword [STATE_EEBF4], eax
    jmp near FUNCTION_29AA8
.branch_16c:
    push strict dword CODE_298A8
    mov edx, 0x1000
    mov esi, dword [STATE_1F88]
    mov ecx, dword [STATE_EEBF8]
    push esi
    mov ebx, dword [STATE_1F84]
    mov eax, dword [STATE_EC7AC]
    call FUNCTION_28360
    call FUNCTION_280E4
    jmp short .branch_162
.branch_19a:
    mov edx, 0x1000
    mov ecx, CODE_298A8
    mov ebx, dword [STATE_1F84]
    mov eax, dword [STATE_EC7AC]
    call FUNCTION_28ED8
    mov dword [STATE_EEBF4], 0x1b58
    jmp near FUNCTION_29AA8
    mov eax, dword [STATE_1F70]
    cmp eax, 1
    jb short .branch_1dd
    jbe near FUNCTION_28118
    cmp eax, 6
    je near FUNCTION_28E60
.branch_1dc:
    ret
.branch_1dd:
    test eax, eax
    jne short .branch_1dc
    jmp near FUNCTION_26D44
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
