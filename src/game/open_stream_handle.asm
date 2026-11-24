bits 32

; Open stream handle.
; EAX: path, EDX: mode string, EBX: sharing mode, ECX: stream slot.
; Preserve access/translation bits, append seek, and slot cleanup/linking on the original paths.
open_stream_handle:
    push esi
    mov esi, eax
    mov eax, edx
    and byte [ecx + 0xc], 0xfc
    call PARSE_STREAM_MODE
    or dword [ecx + 0xc], eax
    xor eax, eax
    mov al, byte [edx]
    call LOWERCASE_BYTE
    mov dl, al
    cmp al, 0x72
    jne short .branch_4d
    xor eax, eax
    test byte [ecx + 0xc], 2
    je short .branch_2d
    mov eax, 2
.branch_2d:
    test byte [ecx + 0xc], 0x40
    je short .branch_38
    or ah, 2
    jmp short .branch_3b
.branch_38:
    or ah, 1
.branch_3b:
    push 0
    push ebx
    push eax
    push esi
    call OPEN_SHARED_HANDLE
    add esp, 0x10
    mov dword [ecx + 0x10], eax
    jmp short .branch_9e
.branch_4d:
    test byte [ecx + 0xc], 1
    setne al
    movzx eax, al
    add eax, 0x21
    cmp dl, 0x61
    jne short .branch_63
    or al, 0x10
    jmp short .branch_65
.branch_63:
    or al, 0x40
.branch_65:
    test byte [ecx + 0xc], 0x40
    je short .branch_70
    or ah, 2
    jmp short .branch_73
.branch_70:
    or ah, 1
.branch_73:
    push strict dword 0x180
    push ebx
    push eax
    push esi
    call OPEN_SHARED_HANDLE
    add esp, 0x10
    mov dword [ecx + 0x10], eax
    cmp dl, 0x61
    jne short .branch_9e
    cmp eax, -1
    je short .branch_9e
    mov ebx, 2
    mov eax, ecx
    xor edx, edx
    call SEEK_STREAM
.branch_9e:
    cmp dword [ecx + 0x10], -1
    jne short .branch_af
    mov eax, ecx
    call RELEASE_STREAM_SLOT
    xor eax, eax
    jmp short .branch_c3
.branch_af:
    xor eax, eax
    mov dword [ecx + 4], eax
    mov dword [ecx + 8], eax
    mov dword [ecx + 0x14], eax
    mov eax, ecx
    call LINK_STREAM_SLOT
    mov eax, ecx
.branch_c3:
    pop esi
    ret
