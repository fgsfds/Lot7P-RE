bits 32

; Read a F1FAh frame header and its chunks, dispatch them, and release the chunk buffer.
; EAX: stream, EDX: framebuffer. Read errors take the original termination path.
; The final five pops and RET also serve as the delta decoder return.
read_fli_frame:
%if !PATCHED
    push strict dword 0x2c
    call CHECK_STACK
%endif
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov edi, eax
    mov ebp, edx
    mov dword [esp + 0x10], 1
    mov eax, esp
    mov edx, 1
    mov ebx, 0x10
    mov ecx, edi
    call READ_ITEMS
    cmp eax, 0x10
    je short .check_magic
.read_failed:
    mov eax, 1
    jmp near TERMINATE_WITH_ERROR
.check_magic:
    cmp word [esp + 4], 0xf1fa
    jne short .read_failed
    sub dword [esp], 0x10
    je short .decoded
    mov eax, dword [esp]
    call ALLOCATE_MEMORY
    mov esi, eax
    test eax, eax
    je short .read_failed
    mov eax, esi
    mov edx, 1
    mov ebx, dword [esp]
    mov ecx, edi
    call READ_ITEMS
    cmp eax, dword [esp]
    jne short .read_failed
    movsx ecx, word [esp + 0x10]
    mov eax, ebp
    mov edx, esp
    mov ebx, esi
    call DISPATCH_FLI_CHUNKS
    mov eax, esi
    call FREE_MEMORY
.decoded:
    xor eax, eax
    add esp, 0x14
.restore_registers:
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

fli_frame_return equ read_fli_frame.restore_registers
