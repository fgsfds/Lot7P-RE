bits 32

%define CLIP_X1 (SECTOR_QUEUE - 0x2000)
%define CLIP_X2 (SECTOR_QUEUE - 0x1800)
%define CLIP_Y1 (SECTOR_QUEUE - 0x1000)
%define CLIP_Y2 (SECTOR_QUEUE - 0x800)
%define CLIP_OBJECT (SECTOR_QUEUE - 0x2400)
%define HIT_LINES (SECTOR_QUEUE + 0xe68)
%define SQRT_TABLE (SECTOR_QUEUE + 0x51bf0)
%define QUEUE_COUNT (SECTOR_COUNT - 0x2c)

; Relative code-object addresses, measured from this routine.
%define BUILD_CLIP_LINES 0x349
%define TRACE_CLIP_LINES 0xd8a
%define NUDGE_FROM_CLIP_LINE 0xc2b
%define POINT_IN_SECTOR (-0x4cc3)
%define RETURN_POP_28 (-0x323)

; Trace a fixed-point XY movement through the clip lines, sliding along
; a hit line and keeping the first collision object for the caller.
clip_move:
    push esi
    push edi
    push ebp
    sub esp, 0x28
    push eax
    push edx
    push ecx
    xor edx, edx
    mov [esp + 0x24], edx
    mov eax, [esp + 0x44]
    mov ecx, [esp + 0x48]
    or eax, ecx
    jz near .return
    mov esi, [esp + 0x44]
    mov edi, ecx
    mov eax, esi
    sar eax, 0xe
    mov edx, [esp + 0x8]
    mov edx, [edx]
    add edx, eax
    mov [esp + 0x1c], edx
    mov eax, ecx
    sar eax, 0xe
    mov edx, [esp + 0x4]
    mov edx, [edx]
    add edx, eax
    mov [esp + 0x18], edx
    xor eax, eax
    mov al, [esp + 0x58]
    push eax
    mov ebp, [esp + 0x58]
    push ebp
    mov eax, [esp + 0x58]
    push eax
    mov edx, [esp + 0x58]
    push edx
    mov eax, [esp + 0x10]
    movsx eax, word [eax]
    push eax
    mov ecx, [esp + 0x2c]
    push ecx
    mov ebx, [ebx]
    mov edx, [esp + 0x1c]
    mov edx, [edx]
    mov eax, [esp + 0x20]
    mov eax, [eax]
    mov ecx, [esp + 0x34]
    call BUILD_CLIP_LINES
    xor edx, edx
    mov [esp + 0x2c], edx
    mov dword [esp + 0x30], 0x3

    ; Allow up to three slide attempts.
.slide:
    mov eax, [esp + 0x44]
    mov ebp, [esp + 0x48]
    or eax, ebp
    jz near .resolve_sector
    cmp word [esp + 0x2c], 0x0
    jl near .resolve_sector
    cmp word [esp + 0x30], 0x0
    jng near .resolve_sector
    lea eax, [esp + 0x10]
    push eax
    lea eax, [esp + 0x18]
    push eax
    mov edx, [esp + 0xc]
    mov edx, [edx]
    mov eax, [esp + 0x10]
    mov eax, [eax]
    mov ebx, [esp + 0x4c]
    mov ecx, ebp
    call TRACE_CLIP_LINES
    mov [esp + 0x2c], eax
    test ax, ax
    jl near .apply_step

    ; Compute the hit line direction and its integer length.
    cwde
    mov ebp, [eax*4 + CLIP_X2]
    sub ebp, [eax*4 + CLIP_X1]
    mov edx, [eax*4 + CLIP_Y2]
    mov ebx, [eax*4 + CLIP_Y1]
    sub edx, ebx
    mov [esp + 0xc], edx
    mov edx, ebp
    imul edx, ebp
    mov eax, [esp + 0xc]
    imul eax, eax
    add eax, edx
    or eax, eax
    jz short .normalize_wall
    jns short .distance_bits
    neg eax
.distance_bits:
    bsr ecx, eax
    cmp ecx, 0xb
    jnl short .scale_distance
    mov eax, [eax*4 + SQRT_TABLE]
    shr eax, 0xa
    jmp near .normalize_wall
.scale_distance:
    sub cl, 0x9
    and cl, 0xfe
    shr eax, cl
    mov eax, [eax*4 + SQRT_TABLE]
    shr cl, 1
    shl eax, cl
    shr eax, 0xa

    ; Project the remaining movement onto the hit line.
.normalize_wall:
    mov ecx, eax
    mov edx, ebp
    shl edx, 0xe
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov ebx, eax
    mov edx, [esp + 0xc]
    shl edx, 0xe
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov edx, [esp + 0x1c]
    sub edx, [esp + 0x14]
    imul edx, ebx
    mov [esp + 0x20], edx
    mov edx, [esp + 0x18]
    sub edx, [esp + 0x10]
    imul edx, eax
    add edx, [esp + 0x20]
    sar edx, 0x7
    imul ebx, edx
    sar ebx, 0x7
    mov [esp + 0x44], ebx
    imul eax, edx
    sar eax, 0x7
    mov [esp + 0x48], eax
    mov eax, esi
    sar eax, 0x6
    imul ebp, eax
    mov eax, edi
    sar eax, 0x6
    imul eax, [esp + 0xc]
    add ebp, eax
    mov [esp + 0x28], ebp

    ; Stop if this slide would reverse across an earlier hit line.
    movsx edx, word [esp + 0x30]
    jmp short .next_previous_wall
.compare_previous_wall:
    db 0x0F, 0xBF, 0x04, 0x55  ; movsx eax, word [edx*2 + HIT_LINES]
    dd HIT_LINES
    mov ebx, [eax*4 + CLIP_X2]
    mov ecx, [eax*4 + CLIP_X1]
    sub ebx, ecx
    mov ecx, ebx
    mov ebx, esi
    sar ebx, 0x6
    imul ecx, ebx
    mov ebx, [eax*4 + CLIP_Y2]
    sub ebx, [eax*4 + CLIP_Y1]
    mov eax, edi
    sar eax, 0x6
    imul eax, ebx
    add ecx, eax
    cmp dword [esp + 0x28], 0x0
    setl al
    and eax, 0xff
    mov ebx, eax
    test ecx, ecx
    setl al
    and eax, 0xff
    cmp ebx, eax
    jnz near .collision_result
.next_previous_wall:
    inc edx
    cmp edx, 0x3
    jng short .compare_previous_wall
    mov eax, [esp + 0x44]
    sar eax, 0xe
    mov edx, [esp + 0x14]
    add edx, eax
    mov [esp + 0x1c], edx
    mov eax, [esp + 0x48]
    sar eax, 0xe
    mov edx, [esp + 0x10]
    add edx, eax
    mov [esp + 0x18], edx
    movsx ecx, word [esp + 0x2c]
    lea eax, [esp + 0x1c]
    lea edx, [esp + 0x18]
    mov ebx, ecx
    call NUDGE_FROM_CLIP_LINE
    mov eax, [esp + 0x1c]
    sub eax, [esp + 0x14]
    shl eax, 0xe
    mov [esp + 0x44], eax
    mov eax, [esp + 0x18]
    sub eax, [esp + 0x10]
    shl eax, 0xe
    mov [esp + 0x48], eax
    cmp word [esp + 0x30], 0x3
    jnz short .record_wall
    db 0x0F, 0xBF, 0x04, 0x4D  ; movsx eax, word [ecx*2 + CLIP_OBJECT]
    dd CLIP_OBJECT
    mov [esp + 0x24], eax
.record_wall:
    movsx eax, word [esp + 0x30]
    mov edx, [esp + 0x2c]
    db 0x66, 0x89, 0x14, 0x45  ; mov [eax*2 + HIT_LINES], dx
    dd HIT_LINES
.apply_step:
    mov eax, [esp + 0x14]
    mov edx, [esp + 0x8]
    mov [edx], eax
    mov eax, [esp + 0x10]
    mov edx, [esp + 0x4]
    mov [edx], eax
    dec dword [esp + 0x30]
    jmp near .slide

    ; Try queued sectors first, then search the whole map.
.resolve_sector:
    mov edi, 0x1
    xor ecx, ecx
    jmp short .check_queue
.test_queued_sector:
    lea esi, [ecx + ecx]
    movsx ebx, word [esi + SECTOR_QUEUE]
    mov edx, [esp + 0x4]
    mov edx, [edx]
    mov eax, [esp + 0x8]
    mov eax, [eax]
    call POINT_IN_SECTOR
    cmp eax, 0x1
    jnz short .next_queued_sector
    mov ax, [esi + SECTOR_QUEUE]
    mov edx, [esp]
    mov [edx], ax
    jmp short .collision_result
.next_queued_sector:
    inc ecx
.check_queue:
    movsx eax, word [QUEUE_COUNT]
    cmp ecx, eax
    jl short .test_queued_sector
    cmp di, 0x1
    jnz short .sector_missing
    xor ecx, ecx
    jmp short .check_map_sectors
.test_map_sector:
    movsx ebx, cx
    mov edx, [esp + 0x4]
    mov edx, [edx]
    mov eax, [esp + 0x8]
    mov eax, [eax]
    call POINT_IN_SECTOR
    cmp eax, 0x1
    jnz short .next_map_sector
    mov eax, [esp]
    mov [eax], cx
    jmp short .collision_result
.next_map_sector:
    inc ecx
.check_map_sectors:
    movsx eax, word [SECTOR_COUNT]
    cmp ecx, eax
    jl short .test_map_sector
.sector_missing:
    cmp di, 0x1
    jnz short .collision_result
    mov eax, [esp]
    mov word [eax], 0xffff
.collision_result:
    mov eax, [esp + 0x24]
.return:
    add esp, 0x34
    jmp near RETURN_POP_28
