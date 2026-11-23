bits 32

; Stop the DSP, release the DOS allocation, and restore the PIC mask and vector.
; Free the DOS allocation and restore the PIC mask low byte and interrupt 0Fh vector.
; The heap cache is not freed here.
shutdown_audio:
    push ebx
    push ecx
    push edx
    cmp byte [AUDIO_DEVICE], 0
    je short .return
    mov eax, 0xd3
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_stop_command:
    in al, dx
    test al, 0x80
    jne short .wait_stop_command
    mov al, ah
    out dx, al
    mov dx, word [AUDIO_DOS_SEGMENT]
    cmp dx, -1
    je short .restore_pic
    mov ax, 0x101
    mov dx, word [AUDIO_DOS_SELECTOR]
    int 0x31
    mov word [AUDIO_DOS_SEGMENT], 0xffff
.restore_pic:
    mov bx, word [SAVED_PIC_MASK]
    mov edx, 0x21
    xor eax, eax
    mov ax, bx
    out dx, al
    call DISABLE_INTERRUPTS
    mov cx, word [SAVED_AUDIO_VECTOR_SELECTOR]
    mov ebx, dword [SAVED_AUDIO_VECTOR_OFFSET]
    mov eax, 0xf
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
.return:
    pop edx
    pop ecx
    pop ebx
    ret
