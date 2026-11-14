bits 32

; Timer installation and keyboard interrupt.
install_timer:
    push ecx
    push esi
    mov ecx, edx
    mov edx, eax
    mov esi, ebx
    call GET_INTERRUPT_VECTOR
    mov [TIMER_CALLBACK_SEGMENT], cx
    mov [TIMER_CALLBACK_OFFSET], edx
    test edx, edx
    jnz short .install
    test cx, cx
    jz near .finish
.install:
    ; Install IRQ 0 only when the vector lookup returned a callback.
    mov eax, 0x8
    mov ecx, cs
    mov ebx, TIMER_HANDLER
    call SET_INTERRUPT_VECTOR
    cmp si, 0x78
    jg short .faster_timer
    cmp dword [VIDEO_GATE], 0x0
    jnz short .set_default_period
    ; Program PIT channel 0 for the default rate.
    mov edx, 0x43
    mov eax, 0x36
    out dx, al
    mov edx, 0x40
    mov eax, 0xd8
    out dx, al
    mov edx, 0x40
    mov eax, 0x26
    out dx, al
.set_default_period:
    mov [TIMER_INCREMENT], si
    mov word [TIMER_PERIOD], 0x78
    xor esi, esi
    mov [TIMER_ACCUMULATOR], si
    jmp short .finish
.faster_timer:
    ; Derive the PIT divisor from the requested rate.
    movsx ebx, si
    mov eax, 0x123540
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    mov ebx, eax
    cmp dword [VIDEO_GATE], 0x0
    jnz short .set_requested_period
    mov edx, 0x43
    mov eax, 0x36
    out dx, al
    mov eax, ebx
    and eax, strict dword 0xff
    mov edx, 0x40
    out dx, al
    mov eax, ebx
    sar eax, byte 0x8
    and eax, strict dword 0xff
    mov edx, 0x40
    out dx, al
.set_requested_period:
    mov word [TIMER_INCREMENT], 0x78
    mov [TIMER_PERIOD], si
    xor ebx, ebx
    mov [TIMER_ACCUMULATOR], bx
.finish:
    call END_VECTOR_UPDATE
    pop esi
    pop ecx
    ret

keyboard_interrupt:
    pusha
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call ENTER_INTERRUPT
    mov al, [CURRENT_SCAN_CODE]
    mov [PREVIOUS_SCAN_CODE], al
    ; Latch the scan code and pulse the keyboard acknowledge bit.
    in al, byte 0x60
    mov [CURRENT_SCAN_CODE], al
    in al, byte 0x61
    or al, 0x80
    out byte 0x61, al
    and al, 0x7f
    out byte 0x61, al
    ; E0 and E1 prefixes select the extended half of the key-state table.
    mov al, [CURRENT_SCAN_CODE]
    or al, 0x1
    cmp al, 0xe1
    jnz short .compare_scan_codes
    mov byte [EXTENDED_KEY_OFFSET], 0x80
    jmp near ACKNOWLEDGE_INTERRUPT
.compare_scan_codes:
    mov al, [PREVIOUS_SCAN_CODE]
    mov ah, [CURRENT_SCAN_CODE]
    cmp al, ah
    jz short .clear_extended_key
    mov al, [CURRENT_SCAN_CODE]
    and al, 0x7f
    test byte [CURRENT_SCAN_CODE], 0x80
    jnz short .key_released
    and eax, strict dword 0xff
    xor edx, edx
    mov dl, [EXTENDED_KEY_OFFSET]
    cmp byte [edx + eax + KEY_STATE], 0x0
    jnz short .clear_extended_key
    mov al, [CURRENT_SCAN_CODE]
    and al, 0x7f
    xor edx, edx
    mov dl, al
    xor eax, eax
    mov al, [EXTENDED_KEY_OFFSET]
    mov byte [edx + eax + KEY_STATE], 0x1
    jmp short .clear_extended_key
.key_released:
    xor edx, edx
    mov dl, al
    xor eax, eax
    mov al, [EXTENDED_KEY_OFFSET]
    xor bl, bl
    mov [edx + eax + KEY_STATE], bl
.clear_extended_key:
    xor ch, ch
    mov [EXTENDED_KEY_OFFSET], ch
    jmp near ACKNOWLEDGE_INTERRUPT
