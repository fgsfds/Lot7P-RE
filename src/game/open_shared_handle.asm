bits 32

; Stack-argument DOS open/create with sharing, truncation, access, and runtime handle flags.
open_shared_handle:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0xc
    mov esi, dword [ebp + 0x1c]
.skip_spaces:
    cmp byte [esi], 0x20
    jne short .open_existing
    inc esi
    jmp short .skip_spaces
.open_existing:
    mov eax, dword [ebp + 0x20]
    and eax, 0x83
    mov dword [ebp - 8], eax
    mov al, byte [ebp - 8]
    mov edx, esi
    or al, byte [ebp + 0x24]
    mov edi, 0xffffffff
    mov ah, 0x3d
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jl short .check_existing_mode
    movzx edi, word [ebp - 0xc]
.check_existing_mode:
    test byte [ebp + 0x20], 3
    je near .create_missing
    cmp edi, -1
    je near .create_missing
    mov eax, edi
    call IS_TERMINAL
    test eax, eax
    jne near .create_missing
    mov edx, esi
    xor bx, bx
    xor eax, eax
    mov ah, 0x43
    int 0x21
    jb short .check_exclusive
    test bl, 2
    je short .check_exclusive
    test cl, 1
    je short .check_exclusive
    mov al, 0
    mov ah, 6
    stc
.check_exclusive:
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jge short .check_truncate
    mov bx, di
    mov ah, 0x3e
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov edi, 0xffffffff
    jmp short .create_missing
.check_truncate:
    test byte [ebp + 0x21], 4
    je short .finish_open
    mov bx, di
    mov ah, 0x3e
    int 0x21
    rcl eax, 1
    ror eax, 1
    call ERRNO_ADDRESS
    mov dword [eax], 7
    mov eax, 0xffffffff
    jmp near .done
.finish_open:
    test byte [ebp + 0x20], 0x40
    je short .create_missing
    lea edx, [ebp - 4]
    mov bx, di
    xor ecx, ecx
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jge short .create_missing
    mov bx, di
    mov ah, 0x3e
    int 0x21
    rcl eax, 1
    ror eax, 1
.dos_error:
    movzx eax, word [ebp - 0xc]
    call SET_DOS_ERROR
    jmp near .done
.create_missing:
    cmp edi, -1
    jne near .bind_flags
    test byte [ebp + 0x20], 0x20
    je short .dos_error
    lea eax, [ebp + 0x28]
    add eax, 4
    mov eax, dword [eax - 4]
    test eax, eax
    jne short .create_attributes
    mov eax, 0x180
.create_attributes:
    xor eax, dword [FILE_CREATE_MASK]
    xor ecx, ecx
    test al, 0x80
    jne short .create_file
    mov ecx, 1
.create_file:
    mov edx, esi
    movzx ecx, cl
    mov ah, 0x3c
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jl short .dos_error
    movzx eax, word [ebp - 0xc]
    mov bx, ax
    mov ah, 0x3e
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jl short .dos_error
    mov al, byte [ebp - 8]
    mov edx, esi
    or al, byte [ebp + 0x24]
    mov ah, 0x3d
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0xc], eax
    test eax, eax
    jl near .dos_error
    movzx edi, word [ebp - 0xc]
.bind_flags:
    mov eax, edi
    call GET_HANDLE_FLAGS
    and al, 0x3c
    mov edx, eax
    mov eax, edi
    call IS_TERMINAL
    test eax, eax
    je short .access_flags
    or dh, 0x20
.access_flags:
    and byte [ebp - 8], 0x7f
    cmp dword [ebp - 8], 2
    jne short .read_access
    or dl, 3
.read_access:
    cmp dword [ebp - 8], 0
    jne short .write_access
    or dl, 1
.write_access:
    cmp dword [ebp - 8], 1
    jne short .append_flag
    or dl, 2
.append_flag:
    test byte [ebp + 0x20], 0x10
    je short .translation_mode
    or dl, 0x80
.translation_mode:
    mov eax, edx
    or al, 0x40
    test byte [ebp + 0x21], 3
    je short .default_translation
    test byte [ebp + 0x21], 2
    je short .store_flags
    jmp short .binary_mode
.default_translation:
    cmp dword [DEFAULT_FILE_MODE], strict dword 0x200
    jne short .store_flags
.binary_mode:
    mov edx, eax
.store_flags:
    mov eax, edi
    call SET_HANDLE_FLAGS
    mov eax, edi
.done:
    leave
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
