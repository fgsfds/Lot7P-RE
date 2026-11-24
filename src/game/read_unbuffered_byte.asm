bits 32

; Refill the stream and consume its first byte, or return EOF.
read_unbuffered_byte:
    push edx
    mov edx, eax
    call REFILL_STREAM
    test eax, eax
    jne short .consume_byte
    mov eax, 0xffffffff
    jmp short .done
.consume_byte:
    dec dword [edx + 4]
    inc dword [edx]
    mov eax, dword [edx]
    mov al, byte [eax - 1]
    movzx eax, al
.done:
    pop edx
    ret
