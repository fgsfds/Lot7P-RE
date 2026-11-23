bits 32

; Restore interrupt vectors and timer state, release input/video resources and allocations.
engine_shutdown:
.entry:
    push ebx
    push ecx
    push edx
    cmp word [VIDEO_READY], 0
    jle short .stop_input
    mov ah, byte [VIDEO_DRIVER]
    cmp ah, 1
    jb short .stop_other_video
    cmp ah, 4
    ja short .stop_other_video
    call FUNCTION_1F0CD
.stop_other_video:
    cmp byte [VIDEO_DRIVER], 5
    jb short .stop_input
    call FUNCTION_1F095
.stop_input:
    cmp byte [INPUT_DEVICE], 2
    jne short .restore_vectors
    cmp word [INPUT_DEVICE_READY], 2
    jne short .restore_vectors
    call FUNCTION_22A60
; Restore IRQ 0, IRQ 9, and divide-error vectors and reset the PIT divisor.
.restore_vectors:
    mov cx, word [SAVED_TIMER_SELECTOR]
    mov ebx, dword [SAVED_TIMER_OFFSET]
    mov eax, 8
    call SET_INTERRUPT_VECTOR
    mov cx, word [SAVED_KEYBOARD_SELECTOR]
    mov ebx, dword [SAVED_KEYBOARD_OFFSET]
    mov eax, 9
    call SET_INTERRUPT_VECTOR
    mov eax, 0x417
    and byte [eax], 0xf0
    mov eax, 0x418
    and byte [eax], 0xfc
    call DISABLE_INTERRUPTS
    mov cx, word [SAVED_DIVIDE_SELECTOR]
    mov ebx, dword [SAVED_DIVIDE_OFFSET]
    xor eax, eax
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    mov edx, 0x43
    mov eax, 0x36
    out dx, al
    mov edx, 0x40
    mov eax, 0xff
    out dx, al
    mov edx, 0x40
    mov eax, 0xff
    out dx, al
    mov edx, dword [RESOURCE_HANDLE]
    cmp edx, -1
    je short .free_palette
    mov eax, edx
    call CLOSE_HANDLE
.free_palette:
    mov ebx, dword [PALETTE_ALLOCATION]
    test ebx, ebx
    je short .free_framebuffer
    mov eax, ebx
    call FREE_MEMORY
.free_framebuffer:
    mov ecx, dword [FRAMEBUFFER_ALLOCATION]
    test ecx, ecx
    je short .done
    mov eax, ecx
    call FREE_MEMORY
.done:
    pop edx
    pop ecx
    pop ebx
    ret 
