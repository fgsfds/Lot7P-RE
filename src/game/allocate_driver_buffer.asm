bits 32

; Allocate sixteen paragraphs of conventional memory for the driver data packet.
; DPMI 0100h: BX=16 paragraphs (256 bytes). Return EAX: one on success.
; Preserve the original segment assignment before testing the carry-result field.
allocate_driver_buffer:
    push strict dword 0x44
    call CHECK_STACK
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x24
    mov dword [ebp - 4], 0x10
    mov word [ebp - 0x24], 0x100
    mov eax, dword [ebp - 4]
    mov word [ebp - 0x20], ax
    lea ebx, [ebp - 0x24]
    lea edx, [ebp - 0x24]
    mov eax, 0x31
    call INT386
    mov eax, dword [ebp - 0x24]
    mov word [DRIVER_BUFFER_SEGMENT], ax
    cmp dword [ebp - 0xc], 0
    je short .allocated
    mov eax, REAL_MEMORY_ERROR
    push eax
    call PRINT_ERROR
    add esp, 4
    mov dword [ebp - 8], 0
    jmp short .return
.allocated:
    mov dword [ebp - 8], 1
.return:
    mov eax, dword [ebp - 8]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
