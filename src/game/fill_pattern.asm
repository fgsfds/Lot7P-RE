bits 32

; Fill bytes from a rotating dword pattern using aligned dword stores.
; EAX: destination, EDX: pattern, ECX: byte count. Retain the original byte probes,
; rotations, alignment stores, dword helper entry, and residual-byte handling.
fill_pattern:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je short .return_bytes
    cmp byte [eax], dl
.align_byte:
    test al, 3
    je short .fill_aligned
    mov byte [eax], dl
    inc eax
    ror edx, 8
    dec ecx
    jne short .align_byte
.fill_aligned:
    push ecx
    shr ecx, 2
    call .fill_dwords
    pop ecx
    and ecx, 3
    je short .return_bytes
    mov byte [eax], dl
    dec ecx
    je short .return_bytes
    mov byte [eax + 1], dh
    dec ecx
    je short .return_bytes
    mov byte [eax + 2], dl
.return_bytes:
    ret
.fill_dwords:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je short .return_dwords
.align_dword:
    test al, 0x1f
    je short .aligned_run
    mov dword [eax], edx
    lea eax, [eax + 4]
    dec ecx
    jne short .align_dword
.aligned_run:
    push ecx
    shr ecx, 2
    je short .remaining_dwords
.store_block:
    mov dword [eax], edx
    mov dword [eax + 4], edx
    dec ecx
    mov dword [eax + 8], edx
    mov dword [eax + 0xc], edx
    je short .advance_half_block
    cmp byte [eax + 0x20], dl
    mov dword [eax + 0x10], edx
    mov dword [eax + 0x14], edx
    dec ecx
    mov dword [eax + 0x18], edx
    mov dword [eax + 0x1c], edx
    lea eax, [eax + 0x20]
    jne short .store_block
    lea eax, [eax - 0x10]
.advance_half_block:
    lea eax, [eax + 0x10]
.remaining_dwords:
    pop ecx
    and ecx, 3
    je short .return_dwords
    mov dword [eax], edx
    lea eax, [eax + 4]
    dec ecx
    je short .return_dwords
    mov dword [eax], edx
    lea eax, [eax + 4]
    dec ecx
    je short .return_dwords
    mov dword [eax], edx
    lea eax, [eax + 4]
.return_dwords:
    ret

fill_pattern_dwords equ fill_pattern.fill_dwords
