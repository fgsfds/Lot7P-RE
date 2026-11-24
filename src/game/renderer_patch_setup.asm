bits 32

; Patch renderer shift counts, lookup bases, and arithmetic operands at their original instruction fields.
renderer_patch_setup:
.branch_0:
    neg al
    add al, 0x20
    mov byte [CODE_3BC51], al
    mov byte [CODE_3BC79], al
    mov byte [CODE_3BC9A], al
    mov byte [CODE_3BCCD], al
    mov byte [CODE_3BCEC], al
    mov byte [CODE_3BD0E], al
    mov byte [CODE_3BD2D], al
    db 0x8a, 0xc3 ; mov al, bl (load-form encoding)
    mov byte [CODE_3BC55], al
    mov byte [CODE_3BC7D], al
    mov byte [CODE_3BC9E], al
    mov byte [CODE_3BCD1], al
    mov byte [CODE_3BCF0], al
    mov byte [CODE_3BD12], al
    mov byte [CODE_3BD31], al
    mov dword [CODE_3BC58], ecx
    mov dword [CODE_3BC80], ecx
    mov dword [CODE_3BCA1], ecx
    mov dword [CODE_3BCDA], ecx
    mov dword [CODE_3BCF9], ecx
    mov dword [CODE_3BD1B], ecx
    mov dword [CODE_3BD37], ecx
    ret
    neg al
    add al, 0x20
    mov byte [CODE_3BE24], al
    mov byte [CODE_3BE4C], al
    mov byte [CODE_3BE6D], al
    mov byte [CODE_3BEA0], al
    mov byte [CODE_3BEBF], al
    mov byte [CODE_3BEE1], al
    mov byte [CODE_3BF00], al
    db 0x8a, 0xc3 ; mov al, bl (load-form encoding)
    mov byte [CODE_3BE28], al
    mov byte [CODE_3BE50], al
    mov byte [CODE_3BE71], al
    mov byte [CODE_3BEA4], al
    mov byte [CODE_3BEC3], al
    mov byte [CODE_3BEE5], al
    mov byte [CODE_3BF04], al
    mov dword [CODE_3BE31], ecx
    mov dword [CODE_3BE59], ecx
    mov dword [CODE_3BE7A], ecx
    mov dword [CODE_3BEAD], ecx
    mov dword [CODE_3BECC], ecx
    mov dword [CODE_3BEEE], ecx
    mov dword [CODE_3BF07], ecx
    ret
    mov dword [CODE_3BC5E], eax
    mov dword [CODE_3BC86], eax
    mov dword [CODE_3BCA7], eax
    mov dword [CODE_3BCE6], eax
    mov dword [CODE_3BD05], eax
    mov dword [CODE_3BD27], eax
    mov dword [CODE_3BD43], eax
    mov dword [CODE_3BE3D], eax
    mov dword [CODE_3BE65], eax
    mov dword [CODE_3BE86], eax
    mov dword [CODE_3BEB9], eax
    mov dword [CODE_3BED8], eax
    mov dword [CODE_3BEFA], eax
    mov dword [CODE_3BF13], eax
    ret
