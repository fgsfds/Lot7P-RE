bits 32

; Seed the player axes and apply the selected input device.
read_prologue_input:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov esi, eax
    movsx ecx, ax
    mov al, [BASE_FORWARD]
    mov [ecx + FORWARD_INPUT], al
    mov al, [BASE_STRAFE]
    mov [ecx + STRAFE_INPUT], al
    mov al, [BASE_TURN]
    mov [ecx + TURN_INPUT], al
    mov ax, [INPUT_DEVICE]
    cmp ax, strict word 0x1
    jc short .check_default
    jna short .read_mouse
    cmp ax, strict word 0x2
    jz near .read_controller
    jmp near .after_device_input
.check_default:
    test ax, ax
    jnz near .after_device_input
    mov [esp + 0x8], eax
    jmp near .after_device_input
.read_mouse:
    mov eax, esp
    lea edx, [esp + 0x4]
    lea ebx, [esp + 0x8]
    call READ_MOUSE
    movsx ecx, byte [ecx + TURN_INPUT]
    movsx eax, word [esp]
    shl eax, byte 0x3
    add ecx, eax
    cmp ecx, -128
    jnl short .limit_turn_high
    mov ecx, 0xffffff80
    jmp short .save_turn
.limit_turn_high:
    cmp ecx, 0x7f
    jng short .save_turn
    mov ecx, 0x7f
.save_turn:
    movsx eax, si
    mov [eax + TURN_INPUT], cl
    movsx ecx, byte [eax + FORWARD_INPUT]
    movsx eax, word [esp + 0x4]
    shl eax, byte 0x3
    sub ecx, eax
    cmp ecx, -128
    jnl short .limit_forward_high
    mov ecx, 0xffffff80
    jmp short .save_forward
.limit_forward_high:
    cmp ecx, 0x7f
    jng short .save_forward
    mov ecx, 0x7f
.save_forward:
    movsx eax, si
    mov [eax + FORWARD_INPUT], cl
    jmp near .after_device_input
.read_controller:
    mov eax, 0xb
    mov edx, DEVICE_SAMPLE
    call READ_CONTROLLER
    cmp dword [DEVICE_SAMPLE + 4], 0x0
    jnz short .copy_previous_sample
    mov eax, DEVICE_SAMPLE
    mov edx, PREVIOUS_SAMPLE
    jmp short .copy_sample
.copy_previous_sample:
    mov eax, PREVIOUS_SAMPLE
    mov edx, DEVICE_SAMPLE
.copy_sample:
    mov ebx, 0x1c
    call COPY_BYTES
    mov ax, [DEVICE_SAMPLE + 8]
    mov [esp + 0x8], eax
    movsx eax, word [DEVICE_SAMPLE + 16]
    call ABS_VALUE
    cmp eax, 0x1000
    jng near .apply_all_axes
    xor ecx, ecx
    movsx ebx, word [DEVICE_SAMPLE + 18]
    mov eax, ebx
    call ABS_VALUE
    mov edi, eax
    movsx edx, word [DEVICE_SAMPLE + 14]
    mov eax, edx
    call ABS_VALUE
    mov ebp, eax
    mov eax, ebx
    call ABS_VALUE
    cmp ebp, eax
    jng short .compare_strafe
    mov ecx, 0x1
    mov eax, edx
    call ABS_VALUE
    mov edi, eax
.compare_strafe:
    movsx eax, word [DEVICE_SAMPLE + 10]
    call ABS_VALUE
    cmp eax, edi
    jg short .apply_strafe_axis
    cmp ecx, 0x1
    jc short .apply_turn_axis
    jna short .apply_forward_axis
    cmp ecx, 0x2
    jz short .apply_strafe_axis
    jmp near .after_device_input
.apply_turn_axis:
    test ecx, ecx
    jnz near .after_device_input
    movsx eax, word [DEVICE_SAMPLE + 18]
    sar eax, byte 0x6
    neg eax
    mov dl, al
    movsx eax, si
    mov [eax + TURN_INPUT], dl
    jmp short .after_device_input
.apply_forward_axis:
    movsx eax, word [DEVICE_SAMPLE + 14]
    sar eax, byte 0x4
    neg eax
    mov dl, al
    movsx eax, si
    mov [eax + FORWARD_INPUT], dl
    jmp short .after_device_input
.apply_strafe_axis:
    movsx eax, word [DEVICE_SAMPLE + 10]
    sar eax, byte 0x4
    neg eax
    mov dl, al
    movsx eax, si
    mov [eax + STRAFE_INPUT], dl
    jmp short .after_device_input
.apply_all_axes:
    movsx eax, word [DEVICE_SAMPLE + 18]
    sar eax, byte 0x6
    neg eax
    movsx ecx, si
    mov [ecx + TURN_INPUT], al
    movsx eax, word [DEVICE_SAMPLE + 14]
    sar eax, byte 0x4
    neg eax
    mov [ecx + FORWARD_INPUT], al
    movsx eax, word [DEVICE_SAMPLE + 10]
    sar eax, byte 0x4
    neg eax
    mov [ecx + STRAFE_INPUT], al
.after_device_input:
