bits 32

; Initialize engine state, interrupt vectors, input, and display-mode dispatch.
; The two tables select mode-specific setup and reset handlers.
engine_display_init:
    lea eax, [byte eax + 0]
    dd CODE_BASE + .mode_setup_0
    dd CODE_BASE + .mode_setup_1
    dd CODE_BASE + .mode_setup_2
    dd CODE_BASE + .mode_setup_3
    dd CODE_BASE + .mode_setup_4
    dd CODE_BASE + .mode_setup_5
    dd CODE_BASE + .mode_reset_0
    dd CODE_BASE + .mode_reset_1
    dd CODE_BASE + .mode_reset_2
    dd CODE_BASE + .mode_reset_3
    dd CODE_BASE + .mode_reset_4
    dd CODE_BASE + .mode_reset_6
    dd CODE_BASE + .mode_reset_6
; Reset viewport, pick state, caches, visibility, and input defaults.
.initialize_engine:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    xor edx, edx
    mov dword [VIEW_LEFT], edx
    mov dword [VIEW_TOP], edx
    mov dword [VIEW_RIGHT], 0x13f
    mov dword [VIEW_BOTTOM], 0xc7
    mov dword [VIEW_WIDTH], 0x140
    mov ebp, 0x10000
    mov dword [VIEW_SCALE], ebp
    mov dword [VIEW_HEIGHT], ebp
    mov dword [VIEW_SCALE_REMAINDER], edx
    mov dword [FRAMEBUFFER_X_OFFSET], edx
    mov byte [STATE_EC5E4], 2
    xor ecx, ecx
    mov dword [STATE_EB4F8], edx
    xor dl, dl
    mov byte [STATE_EC5DC], dl
    mov dword [PICK_X], 0xa0
    mov dword [PICK_Y], 0x64
    xor dh, dh
    mov word [PICK_ACTIVE], dx
    mov word [PICK_TYPE], 0xffff
    xor ebp, ebp
    mov dword [ANIMATION_COUNT], ebp
    mov dword [CACHE_SIZE], 0x4000
    call FUNCTION_14D6A
.branch_da:
    xor edx, edx
    mov dword [ecx*4 + PALETTE_TABLES], edx
    inc ecx
    cmp ecx, 0x10
    jl short .branch_da
    mov edi, TILE_CACHE
    mov ecx, 0x1000
    mov eax, 0xffffffff
    rep stosd 
    mov edi, SPRITE_VISIBILITY
    mov ecx, 0x80
    xor eax, eax
    rep stosd 
    mov edi, WALL_VISIBILITY
    mov ecx, 0x80
    xor eax, eax
    rep stosd 
    xor dh, dh
    mov byte [MARK_SPRITES], dh
    cmp word [STATE_19D4], 1
    jne short .branch_147
    cmp byte [STATE_EC562], 0
    jbe short .branch_137
    mov byte [STATE_EC562], dh
.branch_137:
    cmp byte [INPUT_DEVICE], 0
    jne short .branch_147
    mov byte [INPUT_DEVICE], 1
.branch_147:
    mov esi, 0xffffffff
    mov word [STATE_EC5A2], si
    mov word [STATE_EC5A0], si
    xor eax, eax
    mov word [STATE_EC59E], ax
    mov word [INPUT_DEVICE_READY], ax
    mov al, byte [INPUT_DEVICE]
    test al, al
    jbe short .branch_1ae
    cmp al, 1
    jb short .branch_1ae
    jbe short .branch_17d
    cmp al, 2
    je short .branch_197
    jmp short .branch_1ae
.branch_17d:
    mov ax, 0
    int 0x33
    and eax, 0xffff
    test eax, eax
    je short .branch_1ae
    mov word [INPUT_DEVICE_READY], 1
    jmp short .branch_1ae
.branch_197:
    call FUNCTION_22973
    test eax, eax
    je short .branch_1ae
    call FUNCTION_22A35
    mov word [INPUT_DEVICE_READY], 2
.branch_1ae:
    xor ecx, ecx
    mov esi, 0xc8
.branch_1b5:
    xor ebx, ebx
    mov dword [ecx*4 + VIEW_UPPER_CLIP], ebx
    mov dword [ecx*4 + VIEW_LOWER_CLIP], esi
    inc ecx
    cmp ecx, 0x140
    jl short .branch_1b5
    xor ecx, ecx
    mov edi, 0xffffffff
.branch_1d5:
    mov dword [ecx*4 + SPAN_START_X], edi
    inc ecx
    cmp ecx, 0xc9
    jle short .branch_1d5
    xor eax, eax
; Save and replace the protected-mode interrupt vector.
    call GET_INTERRUPT_VECTOR
    mov word [STATE_EB522], dx
    mov dword [STATE_EB51E], eax
    call DISABLE_INTERRUPTS
    xor eax, eax
    mov ecx, cs
    mov ebx, CODE_1ABE6
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    mov eax, 9
    call GET_INTERRUPT_VECTOR
    mov word [STATE_EB528], dx
    mov dword [STATE_EB524], eax
    call DISABLE_INTERRUPTS
    mov eax, 9
    mov ecx, cs
    mov ebx, CODE_101B0
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    xor ebp, ebp
    mov dword [STATE_EAE94], ebp
    mov eax, 8
    call GET_INTERRUPT_VECTOR
    mov word [STATE_EB52E], dx
    mov dword [STATE_EB52A], eax
    mov eax, 8
    mov ecx, cs
    mov ebx, CODE_F460
    call SET_INTERRUPT_VECTOR
    mov edx, 0x43
    mov eax, 0x36
    out dx, al
    mov edx, 0x40
    mov eax, 0xd6
    out dx, al
    mov edx, 0x40
    mov eax, 0x26
    out dx, al
    cmp word [STATE_19D4], 0
    jne near .branch_3f9
    xor edi, edi
    mov word [STATE_EC5B8], di
    call FUNCTION_200B0
    mov eax, dword [STATE_EAE48]
    mov byte [eax], 0
    mov dword [STATE_EAE84], ebp
    mov word [STATE_EC5BA], 0xffff
    xor ecx, ecx
    mov edx, 0xffffffff
.branch_2cb:
    mov word [nosplit ecx*2 + STATE_82ADC], dx
    inc ecx
    cmp ecx, 0x10
    jl short .branch_2cb
    xor ecx, ecx
    mov ebx, 0xffffffff
.branch_2e0:
    mov word [nosplit ecx*2 + STATE_825F4], bx
    inc ecx
    cmp ecx, 0x64
    jl short .branch_2e0
    mov ah, byte [STATE_EC562]
    test ah, ah
    jne short .branch_32c
    xor edi, edi
    mov word [STATE_EC5BC], di
    xor al, al
    mov word [STATE_EC5B6], ax
    xor edx, edx
    mov word [STATE_825F4], dx
    mov word [STATE_EC5BA], dx
    mov word [STATE_82ADC], dx
    mov word [STATE_826BC], bx
    jmp near .branch_3f9
.branch_32c:
    cmp ah, 1
    jb near .branch_444
    cmp ah, 4
    ja near .branch_444
    xor eax, eax
    mov al, byte [STATE_EC562]
    mov dword [STATE_EAE7C], eax
    mov bh, byte [STATE_EC563]
    cmp bh, 5
    ja short .branch_3a7
    xor eax, eax
    mov al, bh
    jmp dword cs:[eax*4 + MODE_SETUP_TABLE]
; Mode-specific hardware display setup.
.mode_setup_0:
    mov dword [STATE_EAE3C], 0x960
    jmp short .branch_3a7
.mode_setup_1:
    mov dword [STATE_EAE3C], 0x12c0
    jmp short .branch_3a7
.mode_setup_2:
    mov dword [STATE_EAE3C], 0x2580
    jmp short .branch_3a7
.mode_setup_3:
    mov dword [STATE_EAE3C], 0x3840
    jmp short .branch_3a7
.mode_setup_4:
    mov dword [STATE_EAE3C], 0x4b00
    jmp short .branch_3a7
.mode_setup_5:
    mov dword [STATE_EAE3C], 0x7080
.branch_3a7:
    call FUNCTION_1EE8A
    xor ecx, ecx
    mov word [STATE_825F4], cx
    mov esi, 1
    mov word [STATE_825F6], si
    mov word [STATE_EC5BA], cx
    mov word [STATE_82ADC], cx
    mov word [STATE_826BC], si
    mov word [STATE_82ADE], si
    mov word [STATE_826BE], 0xffff
    xor eax, eax
    mov dword [STATE_EAE78], eax
    mov dword [STATE_EAE90], eax
    mov word [STATE_EC5B8], si
.branch_3f9:
    call FUNCTION_16A02
    mov byte [SHADE_SHIFT], 0xd
    xor edi, edi
    mov word [STATE_EC598], di
    mov edi, STATE_9ACFC
    mov ecx, 0x40
    xor eax, eax
    rep stosd 
    xor ebx, ebx
    mov dword [DISPLAY_BANK], ebx
    call FUNCTION_14E68
    mov ch, byte [DRAW_MODE]
    cmp ch, 6
    ja near RESTORE_REGISTERS
    xor eax, eax
    mov al, ch
    jmp dword cs:[eax*4 + MODE_RESET_TABLE]
.branch_444:
    cmp byte [STATE_EC562], 5
    jb short .branch_3f9
    call FUNCTION_1EAC2
    mov edx, eax
    mov ecx, eax
    test eax, eax
    je short .branch_3f9
    cmp eax, -1
    jne short .branch_46c
    push STATE_631
    call FUNCTION_239BE
    add esp, 4
.branch_46c:
    cmp ecx, -2
    jne short .branch_47e
    push STATE_647
    call FUNCTION_239BE
    add esp, 4
.branch_47e:
    xor eax, eax
    jmp near FUNCTION_239E3
; Restore or reset framebuffer/bank state for the selected mode.
.mode_reset_0:
    mov dword [FRAMEBUFFER], 0xa0000
    call FUNCTION_3BF63
    mov dword [DISPLAY_BANK], ebx
    jmp near RESTORE_REGISTERS
.mode_reset_1:
    mov ebp, STATE_177F4
    mov dword [FRAMEBUFFER], ebp
    mov edi, ebp
    mov ecx, 0x3e80
    xor eax, eax
    rep stosd 
    jmp near RESTORE_REGISTERS
.mode_reset_2:
    mov dword [FRAMEBUFFER], 0xa0000
    mov dword [DISPLAY_BANK], ebx
    mov edx, 0x3cd
    xor eax, eax
.branch_4d1:
    out dx, al
    jmp near RESTORE_REGISTERS
.mode_reset_3:
    mov dword [FRAMEBUFFER], 0xa0000
    xor ecx, ecx
    mov dword [DISPLAY_BANK], ecx
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 4
    mov edx, 0x3cf
    jmp short .branch_4d1
.mode_reset_4:
    mov dword [FRAMEBUFFER], 0xa0000
    mov dword [DISPLAY_BANK], ebx
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    mov edx, 0x3d5
    jmp short .branch_4d1
.mode_reset_6:
    mov dword [FRAMEBUFFER], STATE_177F4
    xor eax, eax
    mov al, byte [DRAW_MODE]
    mov dword [STATE_EAF3C], eax
    mov byte [DRAW_MODE], 1
    mov dword [STATE_1916], 1
    mov dword [STATE_EAF38], 0x10000
    mov dword [STATE_EAF34], 0x10
    jmp near RESTORE_REGISTERS
