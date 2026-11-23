bits 32

; Format a signed decimal value, remove leading zeroes, and draw the text.
; Preserve the original zero/sign handling and signed-division behavior.
draw_number:
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov edi, eax
    mov ebp, edx
    mov dword [esp + 0xc], ecx
    test ebx, ebx
    jne short .nonzero
    mov byte [esp], 0x30
    jmp short .digits
.nonzero:
    jge short .positive
    mov byte [esp], 0x2d
    neg ebx
    jmp short .digits
.positive:
    mov byte [esp], 0x2b
.digits:
    mov ecx, 0x3b9aca00
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    mov al, dl
    and eax, 0xff
    add eax, 0x30
    mov byte [esp + 1], al
    mov ecx, 0x5f5e100
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 2], al
    mov ecx, 0x989680
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 3], al
    mov ecx, 0xf4240
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    mov al, dl
    and eax, 0xff
    add eax, 0x30
    mov byte [esp + 4], al
    mov ecx, 0x186a0
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 5], al
    mov ecx, 0x2710
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 6], al
    mov ecx, 0x3e8
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 7], al
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    mov ecx, 0xa
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 8], al
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 9], al
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    xor eax, eax
    mov al, dl
    add eax, 0x30
    mov byte [esp + 0xa], al
    xor bl, bl
    mov byte [esp + 0xb], bl
    mov edx, 1
.skip_zeroes:
    movsx ebx, dx
    cmp byte [esp + ebx], 0x30
    jne short .compact
    inc edx
    jmp short .skip_zeroes
.compact:
    mov esi, edx
    jmp short .check_compaction
.copy_digit:
    movsx ebx, si
    movsx eax, dx
    mov ecx, ebx
    sub ecx, eax
    mov bl, byte [esp + ebx]
    mov byte [esp + ecx + 1], bl
    inc esi
.check_compaction:
    cmp si, 0xc
    jl short .copy_digit
    xor eax, eax
    mov al, byte [esp + 0x20]
    push eax
    movsx ecx, word [esp + 0x10]
    mov eax, edi
    mov edx, ebp
    lea ebx, [esp + 4]
    call DRAW_ATLAS_TEXT
    add esp, 0x10
    jmp near RESTORE_REGISTERS
