bits 32

; Build the integer square-root table and load table and setup files once.
; The root table has 800h entries; file blocks retain their original lengths and offsets.
initialize_engine_tables:
    push ebx
    push ecx
    push edx
    cmp byte [TABLES_READY], 0
    jne near .return
    xor edx, edx
.root_entry:
    mov eax, edx
    shl eax, 0x14
    call INTEGER_SQUARE_ROOT
    mov dword [edx*4 + SQUARE_ROOT_TABLE], eax
    inc edx
    cmp edx, strict dword 0x800
    jl short .root_entry
    push strict dword 0x100
    push strict dword 0x202
    push strict dword TABLES_FILE
    call OPEN_HANDLE
    mov ecx, eax
    add esp, 0xc
    cmp eax, -1
    je short .load_setup
    mov edx, SINE_TABLE
    mov ebx, 0x1000
    call READ_HANDLE
    mov eax, ecx
    mov edx, TABLE_BLOCK_1
    mov ebx, 0x1000
    call READ_HANDLE
    mov eax, ecx
    mov edx, TABLE_BLOCK_2
    mov ebx, 0x280
    call READ_HANDLE
    mov eax, ecx
    mov edx, TABLE_BLOCK_3
    mov ebx, 0x400
    call READ_HANDLE
    mov eax, ecx
    mov edx, TABLE_BLOCK_4
    mov ebx, 0x400
    call READ_HANDLE
    mov eax, ecx
    call CLOSE_HANDLE
.load_setup:
    push strict dword 0x100
    push strict dword 0x202
    push strict dword SETUP_FILE
    call OPEN_HANDLE
    mov ecx, eax
    add esp, 0xc
    cmp eax, -1
    je short .initialize_view_table
    mov edx, SETUP_BYTES
    mov ebx, 6
    call READ_HANDLE
    mov eax, ecx
    mov edx, SETUP_EXTRA_BYTES
    mov ebx, 0x11
    call READ_HANDLE
    mov eax, ecx
    call CLOSE_HANDLE
.initialize_view_table:
    mov eax, dword [SETUP_PARAMETER]
    call INITIALIZE_VIEW_TABLE
    mov byte [TABLES_READY], 1
.return:
    pop edx
    pop ecx
    pop ebx
    ret
