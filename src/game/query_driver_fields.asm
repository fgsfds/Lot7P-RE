bits 32

; Invoke driver function 0x24 and copy selected returned register fields to optional pointers.
; EAX/EDX/EBX/ECX: optional pointers for returned BH/BL/CH/ECX. Return returned EDX.
; High-byte fields retain the original arithmetic shift followed by an 8-bit mask.
query_driver_fields:
    push strict dword 0x80
    call CHECK_STACK
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x70
    mov dword [ebp - 0x14], eax
    mov dword [ebp - 0xc], edx
    mov dword [ebp - 8], ebx
    mov dword [ebp - 4], ecx
    mov ebx, 0x32
    xor edx, edx
    lea eax, [ebp - 0x70]
    call FILL_BYTES
    mov ebx, 0xc
    xor edx, edx
    lea eax, [ebp - 0x20]
    call FILL_BYTES
    mov ebx, 0x1c
    xor edx, edx
    lea eax, [ebp - 0x3c]
    call FILL_BYTES
    mov dword [ebp - 0x54], 0x24
    mov word [ebp - 0x3c], 0x300
    mov al, byte [DRIVER_INTERRUPT]
    mov byte [ebp - 0x38], al
    mov byte [ebp - 0x37], 0
    mov word [ebp - 0x34], 0
    mov ebx, ss
    lea edx, [ebp - 0x70]
    mov eax, ebx
    mov ebx, edx
    mov edx, eax
    mov eax, ebx
    mov word [ebp - 0x20], dx
    lea eax, [ebp - 0x70]
    mov dword [ebp - 0x28], eax
    lea ecx, [ebp - 0x20]
    lea ebx, [ebp - 0x3c]
    lea edx, [ebp - 0x3c]
    mov eax, 0x31
    call INT386X
    cmp dword [ebp - 0x14], 0
    je short .optional_bl
    mov edx, dword [ebp - 0x60]
    sar edx, 8
    mov eax, dword [ebp - 0x14]
    and edx, strict dword 0xff
    mov dword [eax], edx
.optional_bl:
    cmp dword [ebp - 0xc], 0
    je short .optional_ch
    mov eax, dword [ebp - 0x60]
    and eax, 0xff
    mov edx, dword [ebp - 0xc]
    mov dword [edx], eax
.optional_ch:
    cmp dword [ebp - 8], 0
    je short .optional_ecx
    mov edx, dword [ebp - 0x58]
    sar edx, 8
    mov eax, dword [ebp - 8]
    and edx, strict dword 0xff
    mov dword [eax], edx
.optional_ecx:
    cmp dword [ebp - 4], 0
    je short .return_edx
    mov eax, dword [ebp - 0x58]
    mov edx, dword [ebp - 4]
    mov dword [edx], eax
.return_edx:
    mov eax, dword [ebp - 0x5c]
    mov dword [ebp - 0x10], eax
    mov eax, dword [ebp - 0x10]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    ret
