bits 32

%define TEXT_VIDEO 0xb8000

; Interrupt zero diagnostic. Restore the runtime data selector and fill
; the mode-3 screen with slash/diagnostic-digit pairs before exiting.
divide_error:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call RESTORE_DS
    mov eax, 3
    int 0x10
    xor edx, edx
.paint:
    lea edi, [edx + TEXT_VIDEO]
    mov eax, '/'
    mov [edi], al
    mov eax, [DIAGNOSTIC_DIGIT]
    add eax, '0'
    lea edi, [edx + TEXT_VIDEO + 2]
    mov [edi], al
    add edx, 4
    cmp edx, 4000
    jl .paint
    jmp near -0x4f17
