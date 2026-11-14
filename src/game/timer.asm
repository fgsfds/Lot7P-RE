bits 32

; Display-start offsets for the two directions of the video pan.
pan_forward_table:
    dd CODE_BASE + (pan_forward_0 - $$)
    dd CODE_BASE + (pan_forward_1 - $$)
    dd CODE_BASE + (pan_forward_2 - $$)
    dd CODE_BASE + (pan_forward_3 - $$)
    dd CODE_BASE + (pan_forward_4 - $$)
    dd CODE_BASE + (pan_forward_5 - $$)
    dd CODE_BASE + (pan_forward_6 - $$)
    dd CODE_BASE + (pan_forward_7 - $$)
pan_backward_table:
    dd CODE_BASE + (pan_backward_0 - $$)
    dd CODE_BASE + (pan_backward_1 - $$)
    dd CODE_BASE + (pan_backward_2 - $$)
    dd CODE_BASE + (pan_backward_3 - $$)
    dd CODE_BASE + (pan_backward_4 - $$)
    dd CODE_BASE + (pan_backward_5 - $$)
    dd CODE_BASE + (pan_backward_6 - $$)
    dd CODE_BASE + (pan_backward_7 - $$)

; Update video panning and the interrupt-driven game clock.
timer_interrupt:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call ENTER_INTERRUPT
    cmp dword [VIDEO_GATE], 0x100
    jng near check_timer_period
    xor byte [PAN_PHASE], 0x1
    mov eax, [PAN_PHASE]
    shl eax, byte 0x2
    mov ebx, [PAN_STEP]
    test ebx, ebx
    jng near dispatch_backward
    cmp dword [PAN_PHASE], 0x7
    ja near check_timer_period
    jmp dword near [cs:eax + CODE_BASE + (pan_forward_table - $$)]
pan_forward_0:
    xor ecx, ecx
pan_zero_y:
    xor edx, edx
    jmp short set_display_start
pan_forward_1:
    mov ecx, 0x200
    add ecx, ebx
pan_y_one:
    mov edx, 0xcc
    jmp short set_display_start
pan_forward_2:
    mov ecx, 0x180
pan_y_two:
    mov edx, 0x199
    jmp short set_display_start
pan_forward_3:
    mov ecx, 0x100
    add ecx, ebx
pan_y_three:
    mov edx, 0x266
    jmp short set_display_start
pan_forward_4:
    mov ecx, 0x80
pan_y_four:
    mov edx, 0x333
    jmp short set_display_start
pan_forward_5:
    mov ecx, ebx
pan_y_five:
    mov edx, 0x400
    jmp short set_display_start
pan_forward_6:
    mov ecx, 0x200
pan_y_six:
    mov edx, 0x4cc
    jmp short set_display_start
pan_forward_7:
    mov ecx, 0x180
    add ecx, ebx
pan_y_seven:
    mov edx, 0x599
set_display_start:
    mov eax, 0x4f07
    xor ebx, ebx
    int byte 0x10
check_timer_period:
    mov dx, [TIMER_PERIOD]
    cmp dx, 0x78
    jnz near accumulate_custom_period
    call UPDATE_INPUT_TICK
    mov eax, [TICK_COUNT]
    inc dword [TICK_COUNT]
    mov edi, [TICK_OBSERVER]
    test edi, edi
    jz short count_profile_tick
    mov ecx, [TICK_COUNT]
    mov [edi], ecx
count_profile_tick:
    mov eax, [PROFILE_INDEX]
    inc dword [eax * 4 + PROFILE_COUNTERS]
    cmp dword [TIMER_CALLBACK_OFFSET], 0x0
    jnz short accumulate_default_period
    cmp word [TIMER_CALLBACK_SEGMENT], 0x0
    jz near acknowledge_interrupt
accumulate_default_period:
    mov ax, [TIMER_INCREMENT]
    mov dx, [TIMER_ACCUMULATOR]
    add edx, eax
    mov [TIMER_ACCUMULATOR], dx
    mov eax, edx
    mov bx, [TIMER_PERIOD]
    cmp dx, bx
    jl near acknowledge_interrupt
    sub eax, ebx
    mov [TIMER_ACCUMULATOR], ax
    mov dx, [TIMER_CALLBACK_SEGMENT]
    mov eax, [TIMER_CALLBACK_OFFSET]
    jmp near call_timer_callback
dispatch_backward:
    cmp dword [PAN_PHASE], 0x7
    ja near check_timer_period
    jmp dword near [cs:eax + CODE_BASE + (pan_backward_table - $$)]
pan_backward_0:
    mov ecx, ebx
    neg ecx
    jmp near pan_zero_y
pan_backward_1:
    mov ecx, 0x200
    jmp near pan_y_one
pan_backward_2:
    mov ecx, 0x180
    sub ecx, ebx
    jmp near pan_y_two
pan_backward_3:
    mov ecx, 0x100
    jmp near pan_y_three
pan_backward_4:
    mov ecx, 0x80
    sub ecx, ebx
    jmp near pan_y_four
pan_backward_5:
    xor ecx, ecx
    jmp near pan_y_five
pan_backward_6:
    mov ecx, 0x200
    sub ecx, ebx
    jmp near pan_y_six
pan_backward_7:
    mov ecx, 0x180
    jmp near pan_y_seven
accumulate_custom_period:
    mov ax, [TIMER_INCREMENT]
    mov bx, [TIMER_ACCUMULATOR]
    add ebx, eax
    mov [TIMER_ACCUMULATOR], bx
    cmp bx, dx
    jl short check_timer_callback
    call UPDATE_INPUT_TICK
    mov eax, [TICK_COUNT]
    inc dword [TICK_COUNT]
    mov edx, [TICK_OBSERVER]
    test edx, edx
    jz short count_custom_profile_tick
    mov ecx, [TICK_COUNT]
    mov [edx], ecx
count_custom_profile_tick:
    mov eax, [PROFILE_INDEX]
    inc dword [eax * 4 + PROFILE_COUNTERS]
subtract_period:
    mov ax, [TIMER_PERIOD]
    sub [TIMER_ACCUMULATOR], ax
check_timer_callback:
    mov ecx, [TIMER_CALLBACK_OFFSET]
    test ecx, ecx
    jnz short prepare_callback
    cmp word [TIMER_CALLBACK_SEGMENT], 0x0
    jz short acknowledge_interrupt
prepare_callback:
    mov dx, [TIMER_CALLBACK_SEGMENT]
    mov eax, ecx
call_timer_callback:
    call RUN_TIMER_CALLBACK
acknowledge_interrupt:
    mov al, 0x20
    out byte 0x20, al
    jmp near LEAVE_INTERRUPT
