bits 32

; Dispatch six chunk types through explicit relocated code-object pointers.
; EAX: framebuffer, EDX: frame header, EBX: chunk data, ECX: palette-enable flag.
; Six dwords precede the callable entry; their LE targets are checked individually.
fli_chunk_block:
    dd CODE_BASE + .palette_chunk
    dd CODE_BASE + .delta_chunk
    dd CODE_BASE + .advance_chunk
    dd CODE_BASE + .advance_chunk
    dd CODE_BASE + .byte_run_chunk
    dd CODE_BASE + .copy_chunk
%if !PATCHED
    push strict dword 0x14
    call CHECK_STACK
%endif
    push esi
    push edi
    push ebp
    sub esp, 4
    mov edi, eax
    mov ebp, edx
    mov esi, ebx
    mov dword [esp], ecx
    xor ecx, ecx
    jmp short .check_chunk_count
.next_chunk:
    mov eax, esi
    lea edx, [esi + 6]
    add esi, dword [esi]
    mov bx, word [eax + 4]
    sub ebx, 0xb
    cmp bx, 5
    ja short .advance_chunk
    movzx ebx, bx
    jmp dword cs:[ebx*4 + FLI_CHUNK_TABLE]
.palette_chunk:
    cmp dword [esp], 0
    je short .advance_chunk
    mov eax, edx
    call UPLOAD_FLI_PALETTE
    jmp short .advance_chunk
.delta_chunk:
    mov eax, edx
    mov edx, edi
    call DECODE_FLI_DELTA
    jmp short .advance_chunk
.byte_run_chunk:
    mov eax, edx
    mov edx, edi
    mov ebx, 0xc8
    call DECODE_FLI_BYTE_RUNS
    jmp short .advance_chunk
.copy_chunk:
    mov ebx, dword [eax]
    sub ebx, 4
    mov eax, edi
    call COPY_BYTES
.advance_chunk:
    inc ecx
.check_chunk_count:
    cmp cx, word [ebp + 6]
    jl short .next_chunk
    add esp, 4
    pop ebp
    pop edi
    pop esi
    ret

dispatch_fli_chunks equ fli_chunk_block + 24
