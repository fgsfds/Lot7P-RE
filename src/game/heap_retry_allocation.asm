bits 32

; Grow the runtime heap through extender allocation or the program break and link the new region.
heap_retry_allocation:
    push ebx
    push ecx
    push edx
    push esi
    mov edx, eax
    cmp dword [PROGRAM_BREAK], -2
    jne short .align_request
.failed:
    xor eax, eax
    jmp near .done
.align_request:
    lea edx, [eax + 3]
    and dl, 0xfc
    test edx, edx
    je short .failed
    cmp byte [DOS_EXTENDER_KIND], 1
    je short .extender_overhead
    cmp byte [DOS_EXTENDER_KIND], 9
    jne short .subtract_tail
.extender_overhead:
    add edx, 8
    jmp short .add_region_header
.subtract_tail:
    call HEAP_TAIL_SIZE
    sub edx, eax
.add_region_header:
    lea eax, [edx + 0x20]
    cmp eax, edx
    jb short .failed
    mov edx, eax
    cmp eax, dword [HEAP_GROW_SIZE]
    jae short .select_extender
    mov edx, dword [HEAP_GROW_SIZE]
    and dl, 0xfe
.select_extender:
    cmp byte [DOS_EXTENDER_KIND], 1
    je short .page_align
    cmp byte [DOS_EXTENDER_KIND], 9
    jne short .grow_program_break
.page_align:
    add edx, strict dword 0xfff
    and dh, 0xf0
    xor dl, dl
    cmp byte [DOS_EXTENDER_KIND], 1
    jne short .dos_extender_allocate
    mov eax, edx
    call ALLOCATE_DPMI_REGION
    jmp short .initialize_region
.dos_extender_allocate:
    mov ebx, edx
    mov eax, 0x80004800
    int 0x21
    sbb ebx, ebx
    not ebx
    and eax, ebx
.initialize_region:
    test eax, eax
    je near .done
    lea ecx, [eax + 8]
    mov dword [eax], 0
    sub edx, 8
    mov dword [eax + 4], 1
    jmp short .check_region_size
.grow_program_break:
    add edx, dword [PROGRAM_BREAK]
    cmp edx, dword [PROGRAM_BREAK]
    jae short .set_program_break
    mov edx, 0xfffffffe
.set_program_break:
    mov eax, edx
    call ADJUST_PROGRAM_BREAK
    cmp eax, -1
    je near .failed
    mov ecx, eax
    cmp eax, -8
    ja near .failed
    cmp edx, eax
    jbe near .failed
    sub edx, eax
.check_region_size:
    lea eax, [edx - 8]
    cmp eax, edx
    ja near .failed
    mov ebx, eax
    cmp dword [HEAP_BLOCK_HEAD], 0
    je short .link_new_region
    mov edx, dword [HEAP_BLOCK_HEAD]
    mov esi, edx
    add esi, dword [edx]
    lea edx, [ecx - 8]
    cmp edx, esi
    jne short .link_new_region
    mov ecx, dword [HEAP_BLOCK_HEAD]
    lea ebx, [eax + 8]
    xor esi, esi
    add dword [ecx], ebx
    jmp near .initialize_sentinel
.link_new_region:
    cmp ebx, 0x18
    jb near .failed
    mov dword [ecx], ebx
    mov edx, ecx
    mov eax, dword [HEAP_BLOCK_HEAD]
    jmp short .find_region_position
.next_region:
    cmp eax, edx
    jb short .insert_region
    mov eax, dword [eax + 8]
.find_region_position:
    test eax, eax
    jne short .next_region
.insert_region:
    test eax, eax
    jne short .insert_before_region
    mov dword [edx + 8], eax
    mov eax, dword [HEAP_BLOCK_TAIL]
    mov dword [edx + 4], eax
    test eax, eax
    je short .first_region
    mov dword [eax + 8], edx
    mov esi, dword [HEAP_BLOCK_TAIL]
    add esi, 0xc
    jmp short .update_tail
.first_region:
    mov dword [HEAP_BLOCK_HEAD], edx
    xor esi, esi
.update_tail:
    mov dword [HEAP_BLOCK_TAIL], edx
    jmp short .update_heap_state
.insert_before_region:
    mov ecx, dword [eax + 4]
    test ecx, ecx
    je short .replace_head
    lea esi, [ecx + 0xc]
    mov dword [ecx + 8], edx
    jmp short .link_neighbors
.replace_head:
    mov dword [HEAP_BLOCK_HEAD], edx
    xor esi, esi
.link_neighbors:
    mov dword [edx + 4], ecx
    mov dword [eax + 4], edx
    mov dword [edx + 8], eax
    add eax, dword [eax]
    lea ecx, [edx + 0xc]
    mov dword [eax + 4], ecx
.update_heap_state:
    add edx, 0xc
    sub ebx, 0xc
    cmp edx, dword [HEAP_STATE_10]
    ja short .initialize_sentinel
    cmp ebx, dword [HEAP_STATE_14]
    jbe short .initialize_sentinel
    mov dword [HEAP_STATE_14], ebx
.initialize_sentinel:
    lea eax, [edx + ebx]
    mov dword [eax], 0xffffffff
    or bl, 1
    mov dword [eax + 4], esi
    mov dword [edx], ebx
    lea eax, [edx + 4]
    mov dword [HEAP_STATE_18], 0xffffffff
    inc dword [HEAP_REGION_COUNT]
    call RELEASE_MEMORY
    mov eax, 1
.done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
