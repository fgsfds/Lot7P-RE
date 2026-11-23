bits 32

; Read a text-stream byte, consume a byte after carriage return, and recognize control-Z.
; EAX: stream. The original consumes the byte following CR without testing for LF.
; Control-Z sets EOF and returns -1; byte-width reads and flag updates are preserved.
read_text_byte:
    push ebx
    push edx
    mov edx, eax
    dec dword [eax + 4]
    cmp dword [eax + 4], 0
    jge short .buffered_byte
    call READ_UNBUFFERED_BYTE
    mov ebx, eax
    jmp short .check_carriage_return
.buffered_byte:
    mov eax, dword [eax]
    inc dword [edx]
    xor ebx, ebx
    mov al, byte [eax]
    mov bl, al
.check_carriage_return:
    mov eax, ebx
    cmp ebx, 0xd
    jne short .check_control_z
    dec dword [edx + 4]
    cmp dword [edx + 4], 0
    jge short .next_buffered_byte
    mov eax, edx
    call READ_UNBUFFERED_BYTE
    jmp short .check_control_z
.next_buffered_byte:
    mov eax, dword [edx]
    inc dword [edx]
    mov al, byte [eax]
    movzx eax, al
.check_control_z:
    cmp eax, 0x1a
    jne short .return
    mov eax, 0xffffffff
    or byte [edx + 0xc], 0x10
.return:
    pop edx
    pop ebx
    ret
