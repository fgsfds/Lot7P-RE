bits 32

; Allocate an aligned block from the selector-based free list, splitting or unlinking it.
heap_allocate:
    push esi
    push edi
    push ecx
    push ds
    mov ds, edx
    db 0xb, 0xc0 ; or eax, eax (original register encoding)
    je short .failed
    add eax, strict dword 7
    jb short .failed
    and al, 0xfc
    mov edx, 0xc
    db 0x2b, 0xc2 ; sub eax, edx (original register encoding)
    cmc
    db 0x1b, 0xc9 ; sbb ecx, ecx (original register encoding)
    db 0x23, 0xc1 ; and eax, ecx (original register encoding)
    db 0x3, 0xc2 ; add eax, edx (original register encoding)
    cmp eax, dword [ebx + 0x10]
    ja short .failed
    mov esi, dword [ebx + 8]
    mov edi, dword [ebx + 0xc]
    db 0x3b, 0xc7 ; cmp eax, edi (original register encoding)
    ja short .scan_free_list
    mov esi, dword [ebx + 0x24]
    db 0x2b, 0xff ; sub edi, edi (original register encoding)
.scan_free_list:
    mov edx, dword [esi]
    db 0x3b, 0xc2 ; cmp eax, edx (original register encoding)
    jbe near .allocate_found
    db 0x2b, 0xfa ; sub edi, edx (original register encoding)
    cmc
    db 0x1b, 0xc9 ; sbb ecx, ecx (original register encoding)
    db 0x23, 0xf9 ; and edi, ecx (original register encoding)
    db 0x3, 0xfa ; add edi, edx (original register encoding)
    lea edx, [ebx + 0x1c]
    mov esi, dword [esi + 8]
    db 0x3b, 0xf2 ; cmp esi, edx (original register encoding)
    jne short .scan_free_list
    mov dword [ebx + 0x10], edi
.failed:
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    jmp short .done
.allocate_found:
    db 0x2b, 0xd0 ; sub edx, eax (original register encoding)
    mov dword [ebx + 0xc], edi
    inc dword [ebx + 0x14]
    mov ecx, dword [esi + 8]
    cmp edx, 0xc
    jb short .unlink_whole_block
    db 0x8b, 0xfe ; mov edi, esi (original register encoding)
    db 0x3, 0xf8 ; add edi, eax (original register encoding)
    mov dword [ebx + 8], edi
    mov dword [edi], edx
    mov dword [esi], eax
    mov ebx, dword [esi + 4]
    mov dword [edi + 4], ebx
    mov dword [edi + 8], ecx
    mov dword [ebx + 8], edi
    db 0x8b, 0xd9 ; mov ebx, ecx (original register encoding)
    mov dword [ebx + 4], edi
    jmp short .mark_allocated
.unlink_whole_block:
    dec dword [ebx + 0x18]
    db 0x8b, 0xc6 ; mov eax, esi (original register encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (original register encoding)
    mov esi, dword [esi + 4]
    mov dword [esi + 8], edi
    mov dword [edi + 4], esi
    mov dword [ebx + 8], esi
    db 0x8b, 0xf0 ; mov esi, eax (original register encoding)
.mark_allocated:
    or dword [esi], 1
    db 0x8b, 0xc6 ; mov eax, esi (original register encoding)
    add eax, strict dword 4
.done:
    pop ds
    pop ecx
    pop edi
    pop esi
    ret
