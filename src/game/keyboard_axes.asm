bits 32

; Apply the configured direction keys and decay the three input axes.
update_keyboard_axes:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    xor eax, eax
    mov al, [STRAFE_MODIFIER_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jnz short .strafe_keys
    xor eax, eax
    mov al, [LEFT_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna short .check_turn_right
    mov eax, [TURN_AXIS]
    sub eax, 0x10
    mov [TURN_AXIS], eax
    cmp eax, -128
    jnl short .check_turn_right
    mov dword [TURN_AXIS], 0xffffff80
.check_turn_right:
    xor eax, eax
    mov al, [RIGHT_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna near .check_forward
    mov ecx, [TURN_AXIS]
    add ecx, 0x10
    mov [TURN_AXIS], ecx
    cmp ecx, 0x7f
    jng short .check_forward
    mov dword [TURN_AXIS], 0x7f
    jmp short .check_forward
.strafe_keys:
    xor eax, eax
    mov al, [LEFT_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna short .check_strafe_right
    mov edx, [STRAFE_AXIS]
    add edx, 0x8
    mov [STRAFE_AXIS], edx
    cmp edx, 0x7f
    jng short .check_strafe_right
    mov dword [STRAFE_AXIS], 0x7f
.check_strafe_right:
    xor eax, eax
    mov al, [RIGHT_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna short .check_forward
    mov esi, [STRAFE_AXIS]
    sub esi, 0x8
    mov [STRAFE_AXIS], esi
    cmp esi, -128
    jnl short .check_forward
    mov dword [STRAFE_AXIS], 0xffffff80
.check_forward:
    xor eax, eax
    mov al, [FORWARD_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna short .check_backward
    mov ebp, [FORWARD_AXIS]
    add ebp, 0x8
    mov [FORWARD_AXIS], ebp
    cmp ebp, 0x7f
    jng short .check_backward
    mov dword [FORWARD_AXIS], 0x7f
.check_backward:
    xor eax, eax
    mov al, [BACKWARD_KEY]
    cmp byte [eax + KEY_STATE], 0x0
    jna short .decay_turn
    mov ebx, [FORWARD_AXIS]
    sub ebx, 0x8
    mov [FORWARD_AXIS], ebx
    cmp ebx, -128
    jnl short .decay_turn
    mov dword [FORWARD_AXIS], 0xffffff80
.decay_turn:
    mov edi, [TURN_AXIS]
    test edi, edi
    jnl short .decay_positive_turn
    lea ebp, [edi + 0xc]
    mov [TURN_AXIS], ebp
    test ebp, ebp
    jng short .decay_positive_turn
    xor edi, edi
    mov [TURN_AXIS], edi
    jmp short .decay_strafe
.decay_positive_turn:
    mov edx, [TURN_AXIS]
    test edx, edx
    jng short .decay_strafe
    lea ebx, [edx - 0xc]
    mov [TURN_AXIS], ebx
    test ebx, ebx
    jnl short .decay_strafe
    xor esi, esi
    mov [TURN_AXIS], esi
.decay_strafe:
    mov ebp, [STRAFE_AXIS]
    test ebp, ebp
    jnl short .decay_positive_strafe
    lea eax, [ebp + 0x2]
    mov [STRAFE_AXIS], eax
    test eax, eax
    jng short .decay_positive_strafe
    xor ebp, ebp
    mov [STRAFE_AXIS], ebp
    jmp short .decay_forward
.decay_positive_strafe:
    mov ebx, [STRAFE_AXIS]
    test ebx, ebx
    jng short .decay_forward
    lea ecx, [ebx - 0x2]
    mov [STRAFE_AXIS], ecx
    test ecx, ecx
    jnl short .decay_forward
    xor edi, edi
    mov [STRAFE_AXIS], edi
.decay_forward:
    mov eax, [FORWARD_AXIS]
    test eax, eax
    jnl short .decay_positive_forward
    lea edx, [eax + 0x2]
    mov [FORWARD_AXIS], edx
    test edx, edx
    jng short .decay_positive_forward
    xor eax, eax
    mov [FORWARD_AXIS], eax
    jmp near INPUT_TICK_EPILOGUE
.decay_positive_forward:
    mov ecx, [FORWARD_AXIS]
    test ecx, ecx
    jng near INPUT_TICK_EPILOGUE
    lea esi, [ecx - 0x2]
    mov [FORWARD_AXIS], esi
    test esi, esi
    jnl near INPUT_TICK_EPILOGUE
    xor ebp, ebp
    mov [FORWARD_AXIS], ebp
    jmp near INPUT_TICK_EPILOGUE
