bits 32

; Shared early-return jump and selector-based block release with adjacent coalescing.
heap_release:
.early_return:
    jmp near .done
.release_block:
    push esi
    push edi
    push ecx
    push ds
    mov ds, edx
    db 0xb, 0xc0 ; or eax, eax (original register encoding)
    je short .early_return
    db 0x8b, 0xf0 ; mov esi, eax (original register encoding)
    sub esi, 4
    mov eax, dword [esi]
    test al, 1
    je short .early_return
    and al, 0xfe
    db 0x8b, 0xfe ; mov edi, esi (original register encoding)
    db 0x3, 0xf8 ; add edi, eax (original register encoding)
    test dword [edi], 1
    jne short .find_insertion
    cmp edi, dword [ebx + 8]
    jne short .merge_next
    mov dword [ebx + 8], esi
.merge_next:
    add eax, dword [edi]
    mov dword [esi], eax
    push ebx
    mov ebx, dword [edi + 4]
    mov edi, dword [edi + 8]
    mov dword [ebx + 8], edi
    mov dword [edi + 4], ebx
    pop ebx
    dec dword [ebx + 0x18]
    jmp short .merge_previous
.find_insertion:
    mov dword [esi], eax
    mov edi, dword [ebx + 8]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jae short .search_after_cursor
    cmp esi, dword [edi + 4]
    ja short .merge_previous
    mov edi, dword [ebx + 0x24]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jb short .merge_previous
    jmp short .choose_search_path
.search_after_cursor:
    mov edi, dword [edi + 8]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jb short .merge_previous
    lea edi, [ebx + 0x1c]
    cmp esi, dword [ebx + 0x20]
    ja short .merge_previous
.choose_search_path:
    db 0x2b, 0xd2 ; sub edx, edx (original register encoding)
    mov eax, dword [ebx + 0x14]
    mov ecx, dword [ebx + 0x18]
    inc ecx
    div ecx
    dec ecx
    db 0x3b, 0xc1 ; cmp eax, ecx (original register encoding)
    jae short .scan_free_blocks
    mov edx, dword [ebx + 0x14]
    db 0x2b, 0xd1 ; sub edx, ecx (original register encoding)
    db 0x3, 0xc0 ; add eax, eax (original register encoding)
    db 0x3b, 0xd1 ; cmp edx, ecx (original register encoding)
    ja short .scan_physical_blocks
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
.scan_physical_blocks:
    db 0x8b, 0xfe ; mov edi, esi (original register encoding)
    add edi, dword [esi]
.next_physical_block:
    mov edx, dword [edi]
    test dl, 1
    je short .merge_previous
    cmp edx, -1
    je short .scan_free_blocks
    and dl, 0xfe
    db 0x3, 0xfa ; add edi, edx (original register encoding)
    dec eax
    jne short .next_physical_block
.scan_free_blocks:
    mov edi, dword [ebx + 8]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jae short .next_free_block
    mov edi, dword [ebx + 0x24]
.next_free_block:
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jb short .merge_previous
    mov edi, dword [edi + 8]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jb short .merge_previous
    mov edi, dword [edi + 8]
    db 0x3b, 0xf7 ; cmp esi, edi (original register encoding)
    jb short .merge_previous
    mov edi, dword [edi + 8]
    jmp short .next_free_block
.merge_previous:
    mov edx, dword [edi + 4]
    mov ecx, dword [esi]
    db 0x87, 0xd7 ; xchg edi, edx (original register encoding)
    db 0x8b, 0xc7 ; mov eax, edi (original register encoding)
    add eax, dword [edi]
    db 0x3b, 0xc6 ; cmp eax, esi (original register encoding)
    jne short .insert_free_block
    add ecx, dword [edi]
    mov dword [edi], ecx
    cmp esi, dword [ebx + 8]
    jne short .use_merged_block
    mov dword [ebx + 8], edi
.use_merged_block:
    db 0x8b, 0xf7 ; mov esi, edi (original register encoding)
    jmp short .update_counts
.insert_free_block:
    inc dword [ebx + 0x18]
    mov dword [esi + 8], edx
    mov dword [esi + 4], edi
    mov dword [edi + 8], esi
    db 0x8b, 0xfa ; mov edi, edx (original register encoding)
    mov dword [edi + 4], esi
.update_counts:
    dec dword [ebx + 0x14]
    cmp esi, dword [ebx + 8]
    jae short .update_largest
    cmp ecx, dword [ebx + 0xc]
    jbe short .update_largest
    mov dword [ebx + 0xc], ecx
.update_largest:
    cmp ecx, dword [ebx + 0x10]
    jbe short .done
    mov dword [ebx + 0x10], ecx
.done:
    pop ds
    pop ecx
    pop edi
    pop esi
    ret
