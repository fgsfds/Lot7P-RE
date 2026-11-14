bits 32

%include "animation_tables.inc"

find_animation:
    push ebx
    push ecx
    push edx
    mov ebx, eax
    mov ecx, -1
    xor eax, eax
    mov edx, [ANIMATION_COUNT]
    jmp .check
.search:
    cmp ebx, [eax*4 + ANIMATION_POINTERS]
    jne .next
    mov ecx, eax
    jmp .done
.next:
    inc eax
.check:
    cmp eax, edx
    jl .search
.done:
    mov eax, ecx
    pop edx
    pop ecx
    pop ebx
    ret

; Update an existing animation or append one with the requested goal and speed.
set_animation:
    push ecx
    push esi
    push edi
    mov ecx, eax
    mov edi, edx
    mov esi, ebx
    mov edx, [ANIMATION_COUNT]
    cmp edx, strict dword 511
    jl .room
    mov eax, -1
    pop edi
    pop esi
    pop ecx
    ret
.room:
    mov ebx, edx
    xor eax, eax
    jmp .check
.search:
    cmp ecx, [eax*4 + ANIMATION_POINTERS]
    jne .next
    mov ebx, eax
    jmp .save
.next:
    inc eax
.check:
    cmp eax, [ANIMATION_COUNT]
    jl .search
.save:
    mov [ebx*4 + ANIMATION_POINTERS], ecx
    mov [ebx*4 + ANIMATION_GOALS], edi
    mov [ebx*4 + ANIMATION_SPEEDS], esi
    mov eax, [ANIMATION_COUNT]
    cmp ebx, eax
    jne .done
    lea edx, [eax + 1]
    mov [ANIMATION_COUNT], edx
.done:
    mov eax, [ANIMATION_COUNT]
    dec eax
    pop edi
    pop esi
    pop ecx
    ret
