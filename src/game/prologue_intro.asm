bits 32

%ifdef INTRO_AUDIO
; Select or stop the audio resource used by the timed intro.
start_intro_audio:
    push ecx
    mov ecx, eax
    cmp word [AUDIO_ENABLED], 0x0
    jz short .done
.wait_until_ready:
    call QUERY_AUDIO
    test eax, eax
    jnz short .wait_until_ready
    call RESET_AUDIO
    mov eax, ecx
    shl eax, byte 0x2
    cmp dword [eax + INTRO_AUDIO_RESOURCES], 0x0
    jz short .apply_resource
    mov eax, [eax + INTRO_AUDIO_RESOURCES]
    call SELECT_AUDIO
.apply_resource:
    movsx eax, word [RESOURCE_INDEX]
    mov eax, [eax * 4 + RESOURCE_TABLE]
    mov edx, ebx
    call APPLY_AUDIO
.done:
    pop ecx
    ret

stop_intro_audio:
    push edx
    mov edx, eax
    cmp word [AUDIO_ENABLED], 0x0
    jz short .done
    xor eax, eax
    call APPLY_AUDIO
.done:
    pop edx
    ret

%else
; Start the timed intro and check whether the first scene should end.
run_intro:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    xor ebp, ebp
    mov [esp], ebp
    mov dword [esp + 0x4], 0x0
    xor edi, edi
    mov eax, 0xf
    mov edx, 0x1
    mov ebx, 0x3e8
    call START_INTRO_AUDIO
    mov dword [esp + 0x8], 0xf
    call PREPARE_DISPLAY
    mov [GAME_CLOCK], ebp
.check_scene_exit:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .next_scene
    cmp byte [KEY_STATE + 0x1c], 0x0
    jnz near .next_scene
    cmp dword [GAME_CLOCK], 0xe10
    jnl near .next_scene

%if !PATCHED
    cmp byte [KEY_STATE + 0x58], 0x0
    jna short .step_scene
    call INTRO_KEY_ACTION
    mov byte [KEY_STATE + 0x58], 0x0
%endif
.step_scene:
    lea eax, [edi + 0x1]
    mov ebx, [GAME_CLOCK]
    sub ebx, ebp
    cmp dword [GAME_CLOCK], 0x320
    jng near .draw_initial_scene
    cmp ebx, 0x20
    jng short .measure_scene_time
    mov edi, eax
    cmp eax, 0x140
    jl short .save_scroll_time
    xor edi, eax
.save_scroll_time:
    mov ebp, [GAME_CLOCK]
.measure_scene_time:
    mov eax, [GAME_CLOCK]
    sub eax, [esp]
    mov [SCENE_ELAPSED], eax
    cmp dword [SCENE_ELAPSED], 0x9a0
    jnl short .clamp_scroll
    mov esi, [SCENE_ELAPSED]
    sar esi, byte 0x3
    jmp short .draw_scrolling_scene
.clamp_scroll:
    mov esi, 0x134
.draw_scrolling_scene:
    push dword 0x0
    mov eax, edi
    neg eax
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0x140
    sub eax, edi
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    xor eax, eax
    mov edx, 0xa
    mov ebx, 0x44c
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0x140
    sub eax, esi
    mov edx, 0x81
    mov ebx, 0x44f
    xor ecx, ecx
    call DRAW_INTRO_TILE
    cmp dword [SCENE_ELAPSED], 0x5a0
    setg al
    movzx eax, al
    mov edx, eax
    cmp dword [SCENE_ELAPSED], 0x9a0
    setng al
    movzx eax, al
    test edx, eax
    jz short .draw_static_title
    push dword 0x451
    mov ebx, [SCENE_ELAPSED]
    sub ebx, 0x5a0
    shl ebx, byte 0x6
    mov eax, 0xa00000
    mov edx, 0xb00000
    xor ecx, ecx
    call DRAW_SCALED_TILE
    jmp short .check_final_title
.draw_static_title:
    cmp dword [SCENE_ELAPSED], 0x9a0
    jng short .check_final_title
    push dword 0x1
    mov eax, 0xa0
    mov edx, 0xb0
    mov ebx, 0x451
    xor ecx, ecx
    call DRAW_INTRO_TILE
.check_final_title:
    cmp dword [SCENE_ELAPSED], 0x7a0
    setg al
    movzx eax, al
    mov edx, eax
    cmp dword [SCENE_ELAPSED], 0x9a0
    setng al
    movzx eax, al
    test edx, eax
    jz short .draw_static_caption
    mov edx, [SCENE_ELAPSED]
    sub edx, 0x7a0
    mov ebx, [SCENE_ELAPSED]
    add ebx, 0x60
    and ebx, 0x7ff
    movsx ebx, word [nosplit ebx * 2 + SINE_TABLE]
    imul ebx, ebx, 0xb1
    sar ebx, byte 0xe
    add ebx, 0x68
    lea eax, [edx + 0x600]
    and eax, 0x7ff
    movsx eax, word [nosplit eax * 2 + SINE_TABLE]
    imul eax, eax, 0xb1
    sar eax, byte 0xe
    add eax, 0xbd
    push dword 0x453
    mov ecx, edx
    shl ecx, byte 0x2
    mov edx, eax
    shl edx, byte 0x10
    mov eax, ebx
    shl eax, byte 0x10
    mov ebx, 0x10000
    call DRAW_SCALED_TILE
    jmp near .check_fade
.draw_static_caption:
    cmp dword [SCENE_ELAPSED], 0x9a0
    jng near .check_fade
    push dword 0x0
    mov eax, 0x107
    mov edx, 0xb1
    mov ebx, 0x453
    xor ecx, ecx
    call DRAW_INTRO_TILE
    jmp short .check_fade
.draw_initial_scene:
    cmp ebx, 0x20
    jng short .draw_initial_tiles
    mov edi, eax
    cmp eax, 0x140
    jl short .save_initial_scroll
    xor edi, eax
.save_initial_scroll:
    mov ebp, [GAME_CLOCK]
.draw_initial_tiles:
    push dword 0x0
    mov eax, edi
    neg eax
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0x140
    sub eax, edi
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    xor eax, eax
    mov edx, 0xa
    mov ebx, 0x44c
    xor ecx, ecx
    call DRAW_INTRO_TILE
    mov eax, [GAME_CLOCK]
    mov [esp], eax
.check_fade:
    cmp dword [GAME_CLOCK], 0x2fa
    jnl near .present_scene
    cmp dword [GAME_CLOCK], 0x100
    jnl short .check_fade_hold
    push dword 0x262
    mov ecx, [GAME_CLOCK]
    shl ecx, byte 0x3
    mov ebx, [GAME_CLOCK]
    shl ebx, byte 0x8
    mov eax, 0xa00000
    mov edx, 0x640000
    jmp short .draw_fade
.check_fade_hold:
    cmp dword [GAME_CLOCK], 0x202
    jnl short .prepare_fade_out
    push dword 0x262
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, 0x10000
    xor ecx, ecx
    jmp short .draw_fade
.prepare_fade_out:
    push dword 0x262
    mov ecx, 0x506
    add ecx, [GAME_CLOCK]
    shl ecx, byte 0x3
    mov ebx, 0x2fa
    sub ebx, [GAME_CLOCK]
    shl ebx, byte 0x8
    mov eax, 0xa00000
    mov edx, 0x640000
.draw_fade:
    call DRAW_SCALED_TILE
.present_scene:
    call PRESENT_FRAME
    jmp near .check_scene_exit

; Fade between the intro scenes while polling Escape and Enter.
.next_scene:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .skip_intro
    mov eax, 0x3e8
    call STOP_INTRO_AUDIO
    mov byte [KEY_STATE + 1], 0x0
    mov byte [KEY_STATE + 0x1c], 0x0
    xor esi, esi
.check_transition_exit:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .after_transition
    cmp byte [KEY_STATE + 0x1c], 0x0
    jnz near .after_transition
    cmp esi, 0x40
    jg near .after_transition
    jnl near .draw_transition_end
    push dword 0x0
    mov eax, edi
    neg eax
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0x140
    sub eax, edi
    xor edx, edx
    mov ebx, 0x44e
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    xor eax, eax
    mov edx, 0xa
    mov ebx, 0x44c
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0xc
    mov edx, 0x81
    mov ebx, 0x44f
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x1
    mov eax, 0xa0
    mov edx, 0xb0
    mov ebx, 0x451
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x0
    mov eax, 0x107
    mov edx, 0xb1
    mov ebx, 0x453
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x302
    mov ecx, esi
    shl ecx, byte 0x5
    mov ebx, esi
    shl ebx, byte 0xa
    mov eax, 0xa00000
    mov edx, 0x640000
    call DRAW_SCALED_TILE
    jmp short .present_transition
.draw_transition_end:
    push dword 0x0
    xor eax, eax
    xor edx, edx
    mov ebx, 0x302
    xor ecx, ecx
    call DRAW_INTRO_TILE
.present_transition:
    call PRESENT_FRAME
    inc esi
    jmp near .check_transition_exit
.after_transition:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .skip_intro
    cmp byte [KEY_STATE + 0x1c], 0x0
    jz short .start_second_scene
    mov eax, 0x3e8
    call STOP_INTRO_AUDIO

; Start the second scene and render it until the input or time limit.
.start_second_scene:
    mov eax, 0x4
    mov edx, 0x1
    mov ebx, 0x3e8
    call START_INTRO_AUDIO
    mov dword [esp + 0x8], 0x4
    mov byte [KEY_STATE + 0x1c], 0x0
    mov byte [KEY_STATE + 1], 0x0
    call PREPARE_DISPLAY
    mov dword [GAME_CLOCK], 0x0
    mov dword [esp], 0x0
    xor ebp, ebp
.check_second_scene_exit:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .after_second_scene
    cmp byte [KEY_STATE + 0x1c], 0x0
    jnz near .after_second_scene
    cmp dword [GAME_CLOCK], SECOND_SCENE_LIMIT
    jnl near .after_second_scene
%if !PATCHED
    cmp byte [KEY_STATE + 0x58], 0x0
    jna short .step_second_scene
    call INTRO_KEY_ACTION
    mov byte [KEY_STATE + 0x58], 0x0
%endif
.step_second_scene:
    mov eax, [GAME_CLOCK]
    sub eax, ebp
    cmp eax, 0x30
    jng short .measure_second_scene
    inc dword [esp + 0x4]
    cmp word [esp + 0x4], 0x12
    jl short .save_second_scene_time
    mov dword [esp + 0x4], 0x0
.save_second_scene_time:
    mov ebp, [GAME_CLOCK]
.measure_second_scene:
    mov eax, [GAME_CLOCK]
    sub eax, [esp]
    mov [SCENE_ELAPSED], eax
    cmp dword [SCENE_ELAPSED], 0x1860
    jnl short .clamp_second_scene_scroll
    mov esi, [SCENE_ELAPSED]
    sar esi, byte 0x5
    jmp short .draw_second_scene
.clamp_second_scene_scroll:
    mov esi, 0xc3
.draw_second_scene:
    mov eax, [SCENE_ELAPSED]
    sar eax, byte 0x8
    mov edi, eax
    push dword 0x0
    movsx ebx, word [esp + 0x8]
    add ebx, 0x302
    xor eax, eax
    xor edx, edx
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x2
    movsx eax, di
    mov edx, 0xd
    sub edx, eax
    mov eax, edx
    call INTRO_FRAME_REMAINDER
    mov ecx, eax
    mov edx, 0xc7
    sub edx, esi
    mov eax, 0x14
    mov ebx, 0x314
    call DRAW_INTRO_TILE
    call PRESENT_FRAME
    jmp near .check_second_scene_exit

; Fade out both layers before returning to the caller.
.after_second_scene:
    cmp byte [KEY_STATE + 1], 0x0
    jnz near .skip_intro
    mov byte [KEY_STATE + 1], 0x0
    mov byte [KEY_STATE + 0x1c], 0x0
    xor esi, esi
.check_final_fade:
    cmp byte [KEY_STATE + 1], 0x0
    jnz short .finish_fade
    cmp byte [KEY_STATE + 0x1c], 0x0
    jnz short .finish_fade
    cmp esi, 0x100
    jnl short .finish_fade
    push dword 0x0
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call DRAW_INTRO_TILE
    push dword 0x302
    mov ecx, esi
    shl ecx, byte 0x3
    mov edi, 0x100
    sub edi, esi
    shl edi, byte 0x8
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, edi
    call DRAW_SCALED_TILE
    push dword 0x314
    mov ecx, 0x800
    sub ecx, esi
    shl ecx, byte 0x3
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, edi
    call DRAW_SCALED_TILE
    call PRESENT_FRAME
    inc esi
    jmp short .check_final_fade
.finish_fade:
    cmp byte [KEY_STATE + 1], 0x0
    jnz short .skip_intro
    xor eax, eax
    jmp near INTRO_EPILOGUE
.skip_intro:
    cmp word [esp + 0x8], 0x4
    jz short .return_skip
    mov eax, 0x3e8
    call STOP_INTRO_AUDIO
    mov eax, 0x4
    mov edx, 0x1
    mov ebx, 0x3e8
    call START_INTRO_AUDIO
.return_skip:
    mov eax, 0x1
    jmp near INTRO_EPILOGUE
%endif
