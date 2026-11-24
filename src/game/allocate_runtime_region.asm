bits 32

; Allocate a page-aligned extender region or extend the program break.
allocate_runtime_region:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    cmp byte [DOS_EXTENDER_KIND], 1
    je short .allocate_extender
    cmp byte [DOS_EXTENDER_KIND], 9
    jne near .grow_program_break
.allocate_extender:
    test eax, eax
    jle short .invalid_size
    add eax, strict dword 0xfff
    and ax, 0xf000
    cmp byte [DOS_EXTENDER_KIND], 1
    jne short .allocate_dos_extender
    mov edx, eax
    sar edx, 0x10
    mov cx, ax
    mov bx, dx
    mov ah, 5
    mov al, 1
    int 0x31
    sbb eax, eax
    not eax
    jne short .finish_dpmi
    mov ax, bx
    shl eax, 0x10
    mov ax, cx
.finish_dpmi:
    jmp short .check_result
.allocate_dos_extender:
    mov ebx, eax
    mov eax, 0x80004800
    int 0x21
    sbb ebx, ebx
    not ebx
    and eax, ebx
.check_result:
    test eax, eax
    jne short .done
    call ERRNO_ADDRESS
    mov dword [eax], 5
    jmp short .failed
.invalid_size:
    call ERRNO_ADDRESS
    mov dword [eax], 9
.failed:
    mov eax, 0xffffffff
    jmp short .done
.grow_program_break:
    add eax, dword [PROGRAM_BREAK]
    call ADJUST_PROGRAM_BREAK
.done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
