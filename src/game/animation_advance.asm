bits 32

%include "animation_tables.inc"

; Advance each animated value toward its goal and remove completed entries.
advance_animations:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov esi, eax
    mov ebx, [ANIMATION_COUNT]
    jmp near .next
.advance:
    mov edx, ebx
    shl edx, 2
    mov eax, [edx + ANIMATION_POINTERS]
    mov eax, [eax]
    cmp eax, [edx + ANIMATION_GOALS]
    jge .check_above
    mov ecx, [edx + ANIMATION_SPEEDS]
    imul ecx, esi
    add eax, ecx
    mov edi, [edx + ANIMATION_GOALS]
    cmp eax, edi
    jle .check_above
    mov eax, edi
.check_above:
    mov edx, ebx
    shl edx, 2
    mov ebp, [edx + ANIMATION_GOALS]
    cmp eax, ebp
    jle .save
    mov ecx, [edx + ANIMATION_SPEEDS]
    imul ecx, esi
    sub eax, ecx
    cmp eax, ebp
    jge .save
    mov eax, ebp
.save:
    mov edx, ebx
    shl edx, 2
    mov ecx, [edx + ANIMATION_POINTERS]
    mov [ecx], eax
    cmp eax, [edx + ANIMATION_GOALS]
    jne .next
    mov ebp, [ANIMATION_COUNT]
    dec ebp
    mov [ANIMATION_COUNT], ebp
    mov ecx, [ebp*4 + ANIMATION_POINTERS]
    mov [edx + ANIMATION_POINTERS], ecx
    mov ecx, [ebp*4 + ANIMATION_GOALS]
    mov [edx + ANIMATION_GOALS], ecx
    mov eax, [ebp*4 + ANIMATION_SPEEDS]
    mov [edx + ANIMATION_SPEEDS], eax
.next:
    dec ebx
    test ebx, ebx
    jge near .advance
    jmp near 0x61f9
