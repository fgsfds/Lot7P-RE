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
    jnz near NEXT_SCENE
    cmp byte [KEY_STATE + 0x1c], 0x0
    jnz near NEXT_SCENE
    cmp dword [GAME_CLOCK], 0xe10
    jnl near NEXT_SCENE
%endif
