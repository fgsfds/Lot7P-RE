bits 32

; Allocate through DPMI with DOS-memory fallback and linear-address conversion.
allocate_dpmi_region:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, eax
    shr eax, 0x10
    mov cx, dx
    mov bx, ax
    mov ah, 5
    mov al, 1
    int 0x31
    sbb eax, eax
    not eax
    jne short .check_dpmi_result
    mov ax, bx
    shl eax, 0x10
    mov ax, cx
.check_dpmi_result:
    test eax, eax
    jne near .done
    test word [DOS_ALLOC_LIMIT_HIGH], 0xfff0
    je short .dos_fallback
    mov dword [DOS_ALLOC_LIMIT], 0xfffff
.dos_fallback:
    cmp edx, strict dword 0x10000
    ja short .failed
    mov ebx, dword [DOS_ALLOC_LIMIT]
    shr ebx, 4
    or bl, 1
    mov ah, 0x48
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov ecx, eax
    test eax, eax
    jl short .failed
    mov ebx, edx
    shr ebx, 4
    mov ah, 0x48
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov ebx, eax
    mov edx, eax
    mov eax, ecx
    push es
    mov es, eax
    mov ah, 0x49
    int 0x21
    rcl eax, 1
    ror eax, 1
    pop es
    test ebx, ebx
    jl short .failed
    mov ah, 0
    mov al, 6
    int 0x31
    mov ax, cx
    shl eax, 0x10
    db 0x66, 0x8b, 0xc2 ; mov ax, dx (original register encoding)
    jmp short .done
.failed:
    xor eax, eax
.done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
