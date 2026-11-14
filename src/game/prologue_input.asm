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

; Combine device buttons and keyboard state into player input flags.
    movsx eax, si
    mov word [nosplit eax * 2 + INPUT_FLAGS], 0x0
    mov edx, [esp + 0x8]
    xor dh, dh
    and dl, 0x6
    movsx ebx, dx
    mov dx, [PREVIOUS_BUTTONS]
    xor dh, dh
    and dl, 0x6
    movsx edx, dx
    lea ecx, [nosplit eax * 2 + INPUT_FLAGS]
    cmp ebx, edx
    setg al
    movzx ax, al
    mov edx, eax
    cmp byte [KEY_STATE + 0x39], 0x1
    setz al
    movzx ax, al
    or eax, edx
    shl eax, byte 0xa
    add [ecx], ax
    mov eax, [esp + 0x8]
    mov [PREVIOUS_BUTTONS], ax
    movsx edx, si
    mov ax, [nosplit edx * 2 + INPUT_FLAGS]
    xor al, al
    and ah, 0x8
    test ax, ax
    jng short .check_player
    cmp dword [edx * 4 + PLAYER_CONTROL_STATE], 0x1
    jnz short .check_player
    mov eax, [esp + 0x8]
    and al, 0xfe
    mov [PREVIOUS_BUTTONS], ax
.check_player:
    cmp si, 0x2
    jnl short .check_panel_previous
    mov ecx, [GAME_CLOCK]
    sub ecx, [ANIMATION_CLOCK]
    cmp ecx, 0xff
    jng short .save_tick_step
    mov ecx, 0xff
.save_tick_step:
    mov [TICK_STEP], cl

; Adjust the two resource selectors and update their wall tiles.
.check_panel_previous:
    cmp byte [KEY_STATE + 0x1a], 0x0
    jna short .check_panel_next
    dec word [PANEL_RESOURCE_INDEX]
    cmp word [PANEL_RESOURCE_INDEX], 0x0
    jnl short .apply_panel_previous
    mov word [PANEL_RESOURCE_INDEX], 0x0
.apply_panel_previous:
    mov edx, 0x32a
    add dx, [PANEL_RESOURCE_INDEX]
    mov eax, [PANEL_WALL]
    shl eax, byte 0x5
    mov [eax + WALL_PIC], dx
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call APPLY_PANEL_RESOURCE
    mov byte [KEY_STATE + 0x1a], 0x0
.check_panel_next:
    cmp byte [KEY_STATE + 0x1b], 0x0
    jna short .check_selector_previous
    inc word [PANEL_RESOURCE_INDEX]
    cmp word [PANEL_RESOURCE_INDEX], 0x9
    jng short .apply_panel_next
    mov word [PANEL_RESOURCE_INDEX], 0x9
.apply_panel_next:
    mov edx, 0x32a
    add dx, [PANEL_RESOURCE_INDEX]
    mov eax, [PANEL_WALL]
    shl eax, byte 0x5
    mov [eax + WALL_PIC], dx
    movsx eax, word [PANEL_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call APPLY_PANEL_RESOURCE
    mov byte [KEY_STATE + 0x1b], 0x0
.check_selector_previous:
    cmp byte [KEY_STATE + 0x33], 0x0
    jna short .check_selector_next
    dec word [SELECTOR_RESOURCE_INDEX]
    cmp word [SELECTOR_RESOURCE_INDEX], 0x0
    jnl short .apply_selector_previous
    mov word [SELECTOR_RESOURCE_INDEX], 0x0
.apply_selector_previous:
    mov edx, 0x334
    add dx, [SELECTOR_RESOURCE_INDEX]
    mov eax, [SELECTOR_WALL]
    shl eax, byte 0x5
    mov [eax + WALL_PIC], dx
    movsx eax, word [SELECTOR_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call APPLY_SELECTOR_RESOURCE
    mov byte [KEY_STATE + 0x33], 0x0
.check_selector_next:
    cmp byte [KEY_STATE + 0x34], 0x0
    jna short .pack_resource_indices
    inc word [SELECTOR_RESOURCE_INDEX]
    cmp word [SELECTOR_RESOURCE_INDEX], 0x9
    jng short .apply_selector_next
    mov word [SELECTOR_RESOURCE_INDEX], 0x9
.apply_selector_next:
    mov edx, 0x334
    add dx, [SELECTOR_RESOURCE_INDEX]
    mov eax, [SELECTOR_WALL]
    shl eax, byte 0x5
    mov [eax + WALL_PIC], dx
    movsx eax, word [SELECTOR_RESOURCE_INDEX]
    mov eax, [eax * 4 + PANEL_RESOURCES]
    call APPLY_SELECTOR_RESOURCE
    mov byte [KEY_STATE + 0x34], 0x0

; Store the resource indices and handle menu and view-cycle keys.
.pack_resource_indices:
    mov al, [SELECTOR_RESOURCE_INDEX]
    shl al, byte 0x4
    mov ah, [PANEL_RESOURCE_INDEX]
    add al, ah
    mov [PACKED_RESOURCE_INDICES], al
    cmp byte [KEY_STATE + 0x1], 0x0
    jna short .check_view_key
    mov eax, [GAME_CLOCK]
    mov [SAVED_CLOCK], eax
    mov word [INTERFACE_STATE], 0x1
    mov byte [KEY_STATE + 0x1], 0x0
.check_view_key:
    cmp byte [KEY_STATE + 0x19], 0x0
    jna near INPUT_EPILOGUE
    mov byte [KEY_STATE + 0x19], 0x0
    inc byte [VIEW_CYCLE]
    cmp byte [VIEW_CYCLE], 0x2
    jna near INPUT_EPILOGUE
    mov byte [VIEW_CYCLE], 0x0
    jmp near INPUT_EPILOGUE
