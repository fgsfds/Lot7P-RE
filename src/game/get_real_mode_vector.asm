bits 32

; Obtain a real-mode interrupt vector through DPMI and return its flat address.
; EAX: interrupt number. Return DX:EAX = DS:linear address from CX:DX; upper EDX is unspecified.
; The selector is written as a word and returned through a dword, as in the original.
get_real_mode_vector:
    push strict dword 0x48
    call CHECK_STACK
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x30
    mov dword [ebp - 4], eax
    mov dword [ebp - 0x30], 0x200
    mov al, byte [ebp - 4]
    mov byte [ebp - 0x2c], al
    lea ebx, [ebp - 0x30]
    lea edx, [ebp - 0x30]
    mov eax, 0x31
    call INT386
    xor eax, eax
    mov ax, word [ebp - 0x28]
    shl eax, 4
    mov edx, eax
    xor eax, eax
    mov ax, word [ebp - 0x24]
    add eax, edx
    mov word [ebp - 0x10], ds
    mov dword [ebp - 0x14], eax
    mov eax, dword [ebp - 0x10]
    mov word [ebp - 8], ax
    mov eax, dword [ebp - 0x14]
    mov dword [ebp - 0xc], eax
    mov edx, dword [ebp - 8]
    mov eax, dword [ebp - 0xc]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
