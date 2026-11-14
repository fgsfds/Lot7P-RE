bits 32

%define PROFILE_COUNTS (MAP_VERSION - 0xd7174)
%define FRAME_COUNT (MAP_VERSION + 0x40)
%define ELAPSED_TICKS (MAP_VERSION + 0x44)
%define RETURN_SAVED (-6)
%define TIME_FORMAT (ROW_FORMAT + 0x17)
%define FULL_BAR (ROW_FORMAT + 0x27)
%define HALF_BAR (ROW_FORMAT + 0x29)
%define NEWLINE (ROW_FORMAT + 0x2b)
%define FPS_FORMAT (ROW_FORMAT + 0x2d)

; Print each profiling category and the overall frame rate.
report_profile:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    xor edi, edi
    xor esi, esi
.sum_counts:
    movsx eax, si
    add edi, [eax*4 + PROFILE_COUNTS]
    inc esi
    cmp si, 0xa
    jl short .sum_counts
    test edi, edi
    jz near .print_frame_rate
    cmp dword [FRAME_COUNT], 0x0
    jz near .print_frame_rate
    xor esi, esi
.next_category:
    movsx ecx, si
    mov eax, [ecx*4 + PROFILE_COUNTS]
    mov edx, eax
    shl edx, 0x2
    add edx, eax
    shl edx, 0x3
    sub edx, eax
    shl edx, 0x4
    add edx, eax
    shl edx, 0x4
    mov eax, edx
    sar edx, 0x1f
    idiv edi
    mov ebx, eax
    mov eax, ecx
    shl eax, 0x2
    add eax, ecx
    shl eax, 0x2
    add eax, ENGINE_LABELS
    push eax
    mov ebp, 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ebp
    movsx eax, dx
    push eax
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ebp
    mov edx, eax
    sar edx, 0x1f
    idiv ebp
    movsx eax, dx
    push eax
    mov ebp, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ebp
    cwde
    push eax
    push ecx
    push strict dword ROW_FORMAT
    call PRINT_FORMATTED
    add esp, 0x18
    mov ecx, 0xc
    mov eax, [ELAPSED_TICKS]
    mov edx, [ELAPSED_TICKS]
    sar edx, 0x1f
    idiv ecx
    mov edx, ebx
    imul edx, eax
    mov eax, edx
    sar edx, 0x1f
    mov ecx, [FRAME_COUNT]
    idiv ecx
    mov ecx, eax
    mov ebp, 0xa
    mov edx, eax
    sar edx, 0x1f
    idiv ebp
    xor eax, eax
    mov ax, dx
    push eax
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv ebp
    mov edx, eax
    sar edx, 0x1f
    idiv ebp
    xor eax, eax
    mov ax, dx
    push eax
    mov ebp, 0x64
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv ebp
    and eax, 0xffff
    push eax
    push strict dword TIME_FORMAT
    call PRINT_FORMATTED
    add esp, 0x10
    lea edx, [ebx + 0x32]
    mov eax, edx
    sar edx, 0x1f
    idiv ebp
    mov ecx, eax
    xor ebx, ebx
    jmp short .check_bar
.print_bar:
    push strict dword FULL_BAR
    call PRINT_FORMATTED
    add esp, 0x4
    inc ebx
.check_bar:
    movsx eax, cx
    sar eax, 1
    movsx edx, bx
    cmp edx, eax
    jl short .print_bar
    xor ch, ch
    and cl, 0x1
    test cx, cx
    jng short .end_row
    push strict dword HALF_BAR
    call PRINT_FORMATTED
    add esp, 0x4
.end_row:
    push strict dword NEWLINE
    call PRINT_FORMATTED
    add esp, 0x4
    inc esi
    cmp si, 0xa
    jl near .next_category
.print_frame_rate:
    cmp dword [ELAPSED_TICKS], 0x0
    jz near RETURN_SAVED
    mov edx, [FRAME_COUNT]
    mov eax, edx
    shl eax, 0x2
    sub eax, edx
    shl eax, 0x4
    sub eax, edx
    shl eax, 0x3
    sub eax, edx
    shl eax, 0x5
    mov edx, eax
    sar edx, 0x1f
    mov edi, [ELAPSED_TICKS]
    idiv edi
    mov ebx, eax
    mov ecx, 0xa
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    movsx eax, dx
    push eax
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    movsx eax, dx
    push eax
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    cwde
    push eax
    push strict dword FPS_FORMAT
    call PRINT_FORMATTED
    add esp, 0x10
    jmp near RETURN_SAVED
