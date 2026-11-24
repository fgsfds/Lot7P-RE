bits 32

; Shared runtime/library entry at retail campaign 0x2dbe0; retain register, stack, callback, and shared-exit contracts.
shared_library_2dbe0:
.branch_0:
    push esi
    mov esi, dword [esp + 8]
    mov dword [esi + eax], 0
    lea esi, [eax + ecx]
    mov ecx, dword [edx]
    mov dword [esi], ecx
    test ecx, ecx
    je short .branch_1e
    mov esi, dword [esp + 8]
    lea ebx, [ecx + esi]
.branch_1e:
    mov dword [ebx], eax
    mov dword [edx], eax
    pop esi
    ret 4
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
