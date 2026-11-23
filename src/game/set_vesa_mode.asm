bits 32

; Query VESA mode information through DPMI and select the BIOS mode.
set_vesa_mode:
.entry:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x28
    mov esi, eax
    lea eax, [esp + 0x1c]
    xor edx, edx
    mov ebx, 0xc
    call FILL_BYTES
    mov word [esp], 0x100
    mov word [esp + 4], 0x10
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call INT386X
    mov edi, dword [esp]
    mov eax, REAL_MODE_REGISTERS
    xor edx, edx
    mov ebx, 0x32
    call FILL_BYTES
    mov dword [REAL_MODE_EAX], 0x4f01
    movsx eax, si
    mov dword [REAL_MODE_ECX], eax
    mov word [REAL_MODE_ES], di
    xor ebx, ebx
    mov dword [REAL_MODE_REGISTERS], ebx
    mov word [esp], 0x300
    mov byte [esp + 4], 0x10
    xor dl, dl
    mov byte [esp + 5], dl
    xor eax, eax
    mov word [esp + 8], ax
    mov edx, ds
    mov eax, REAL_MODE_REGISTERS
    mov word [esp + 0x1c], dx
    mov dword [esp + 0x14], REAL_MODE_REGISTERS
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call INT386X
    mov eax, dword [REAL_MODE_EAX]
    and eax, 0xffff
    cmp eax, 0x4f
    je short .mode_info_ready
.failed:
    mov eax, 0xffffffff
    jmp near RETURN_FIVE_REGISTERS_WITH_LOCALS
.mode_info_ready:
    movsx eax, di
    shl eax, 4
    add eax, 4
    movsx ebx, word [eax]
    mov eax, 0x40
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    xor dh, dh
    mov byte [VESA_BANK_SHIFT], dh
.calculate_bank_shift:
    cmp ax, strict word 1 ; preserve the original accumulator-immediate encoding
    jle short .select_mode
    sar ax, 1
    inc byte [VESA_BANK_SHIFT]
    jmp short .calculate_bank_shift
.select_mode:
    movsx ebx, si
    mov ax, 0x4f02
    int 0x10
    and eax, 0xffff
    cmp eax, 0x4f
    jne short .failed
    xor eax, eax
    jmp near RETURN_FIVE_REGISTERS_WITH_LOCALS
