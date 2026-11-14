bits 16
org 0x1a39

%define shift_long_left 0x67f
%define huge_add 0x6a0
%define compare_huge_pointers 0x8f4
%define resize_dos_block 0x25cc

heap_segment: dw 0
next_heap_segment: dw 0
free_list_head: dw 0
saved_data_segment: dw 0
resize_size_high: dw 0
resize_size_low: dw 0

; Release a DOS heap segment and repair the allocator state.
release_heap_segment:
    cmp dx, [cs:heap_segment]
    jz short reset_heap_state
    mov ds, dx
    mov ds, word [0x2]
    cmp word [0x2], byte 0x0
    jz short check_first_heap
    mov word [cs:next_heap_segment], ds
    jmp short return_to_data_segment
check_first_heap:
    mov ax, ds
    cmp ax, [cs:heap_segment]
    jz short release_first_heap
    mov ax, [0x8]
    mov [cs:next_heap_segment], ax
    push ds
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call unlink_free_block
    mov ds, word [cs:saved_data_segment]
    jmp short resize_released_segment
release_first_heap:
    mov dx, [cs:heap_segment]
reset_heap_state:
    mov word [cs:heap_segment], 0x0
    mov word [cs:next_heap_segment], 0x0
    mov word [cs:free_list_head], 0x0
return_to_data_segment:
    mov ds, word [cs:saved_data_segment]
    push dx
    db 0x33, 0xc0 ; xor ax, ax
    push ax
resize_released_segment:
    call resize_or_release
    add sp, byte 0x4
    ret

; Release a block and merge adjacent free blocks.
free_heap_block:
    mov ds, dx
    push ds
    mov es, word [0x2]
    mov word [0x2], 0x0
    mov word [0x8], es
    cmp dx, [cs:heap_segment]
    jz short insert_free_block
    cmp word [es:0x2], 0x0
    jnz short insert_free_block
    mov ax, [0x0]
    pop bx
    push es
    add [es:0x0], ax
    mov cx, es
    db 0x03, 0xd0 ; add dx, ax
    mov es, dx
    cmp word [es:0x2], 0x0
    jnz short link_allocated_successor
    mov [es:0x8], cx
    jmp short merge_next_block
link_allocated_successor:
    mov [es:0x2], cx
    jmp short merge_next_block
insert_free_block:
    call link_free_block
merge_next_block:
    pop es
    mov ax, es
    add ax, [es:0x0]
    mov ds, ax
    cmp word [0x2], byte 0x0
    jz short merge_free_successor
    ret
merge_free_successor:
    mov ax, [0x0]
    add [es:0x0], ax
    mov ax, es
    mov bx, ds
    add bx, [0x0]
    mov es, bx
    mov [es:0x2], ax
unlink_free_block:
    mov bx, ds
    cmp bx, [0x6]
    jz short clear_free_head
    mov es, word [0x6]
    mov ds, word [0x4]
    mov word [0x6], es
    mov word [es:0x4], ds
    mov word [cs:free_list_head], ds
    mov ds, bx
    ret
clear_free_head:
    mov word [cs:free_list_head], 0x0
    ret
link_free_block:
    mov ax, [cs:free_list_head]
    db 0x0b, 0xc0 ; or ax, ax
    jz short initialize_free_head
    mov bx, ss
    pushf
    cli
    mov ss, ax
    mov es, word [ss:0x6]
    mov word [ss:0x6], ds
    mov word [0x4], ss
    mov ss, bx
    popf
    mov word [es:0x4], ds
    mov word [0x6], es
    ret
initialize_free_head:
    mov word [cs:free_list_head], ds
    mov word [0x4], ds
    mov word [0x6], ds
    ret
release_memory:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    mov word [cs:saved_data_segment], ds
    mov dx, [bp + 0x8]
    db 0x0b, 0xd2 ; or dx, dx
    jz short return_release
    cmp dx, [cs:next_heap_segment]
    jnz short free_allocated_block
    call release_heap_segment
    jmp short return_release
free_allocated_block:
    call free_heap_block
return_release:
    mov ds, word [cs:saved_data_segment]
    pop di
    pop si
    pop bp
    retf
grow_heap:
    push ax
    mov ds, word [cs:saved_data_segment]
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    push ax
    call grow_dos_heap
    add sp, byte 0x4
    and ax, strict word 0xf
    jz short extend_heap
    mov dx, 0x10
    db 0x2b, 0xd0 ; sub dx, ax
    db 0x33, 0xc0 ; xor ax, ax
    mov ds, word [cs:saved_data_segment]
    push ax
    push dx
    call grow_dos_heap
    add sp, byte 0x4
extend_heap:
    pop ax
    push ax
    db 0x33, 0xdb ; xor bx, bx
    db 0x8a, 0xdc ; mov bl, ah
    mov cl, 0x4
    shr bx, cl
    shl ax, cl
    mov ds, word [cs:saved_data_segment]
    push bx
    push ax
    call grow_dos_heap
    add sp, byte 0x4
    pop bx
    cmp ax, strict word 0xffff
    jz short return_growth_failure
    mov [cs:heap_segment], dx
    mov [cs:next_heap_segment], dx
    mov ds, dx
    mov [0x0], bx
    mov [0x2], dx
    mov ax, 0x4
    ret
return_growth_failure:
    db 0x33, 0xc0 ; xor ax, ax
    cwd
    ret
grow_existing_heap:
    push ax
    db 0x33, 0xdb ; xor bx, bx
    db 0x8a, 0xdc ; mov bl, ah
    mov cl, 0x4
    shr bx, cl
    shl ax, cl
    mov ds, word [cs:saved_data_segment]
    push bx
    push ax
    call grow_dos_heap
    add sp, byte 0x4
    pop bx
    cmp ax, strict word 0xffff
    jz short return_heap_search
    and ax, strict word 0xf
    jnz short next_segment
scan_available_segments:
    mov cx, [cs:next_heap_segment]
    mov [cs:next_heap_segment], dx
    mov ds, dx
    mov [0x0], bx
    mov [0x2], cx
    mov ax, 0x4
    ret
next_segment:
    push bx
    push dx
    neg ax
    add ax, strict word 0x10
    db 0x33, 0xdb ; xor bx, bx
    push bx
    push ax
    call grow_dos_heap
    add sp, byte 0x4
    pop dx
    pop bx
    cmp ax, strict word 0xffff
    jz short return_heap_search
    inc dx
    jmp short scan_available_segments
return_heap_search:
    db 0x33, 0xc0 ; xor ax, ax
    cwd
    ret
initialize_heap_block:
    db 0x8b, 0xda ; mov bx, dx
    sub [0x0], ax
    add dx, [0x0]
    mov ds, dx
    mov [0x0], ax
    mov [0x2], bx
    db 0x8b, 0xda ; mov bx, dx
    add bx, [0x0]
    mov ds, bx
    mov [0x2], dx
    mov ax, 0x4
    ret

; Allocate a far block from the paragraph-based heap.
allocate:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    db 0x33, 0xd2 ; xor dx, dx
    mov ax, [bp + 0x6]
    jmp short prepare_allocation
allocate_long:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov dx, [bp + 0x8]
    mov ax, [bp + 0x6]
prepare_allocation:
    db 0x8b, 0xc8 ; mov cx, ax
    db 0x0b, 0xca ; or cx, dx
    push si
    push di
    mov word [cs:saved_data_segment], ds
    jz short restore_allocation_frame
    add ax, strict word 0x13
    adc dx, byte 0x0
    jc short allocation_size_error
    test dx, 0xfff0
    jnz short allocation_size_error
    mov cl, 0x4
    shr ax, cl
    shl dx, cl
    db 0x0a, 0xe2 ; or ah, dl
    mov dx, [cs:heap_segment]
    db 0x0b, 0xd2 ; or dx, dx
    jz short allocate_first_heap
    mov dx, [cs:free_list_head]
    db 0x0b, 0xd2 ; or dx, dx
    jz short expand_current_heap
    db 0x8b, 0xda ; mov bx, dx
scan_free_list:
    mov ds, dx
    cmp [0x0], ax
    jnc short check_exact_fit
    mov dx, [0x6]
    db 0x3b, 0xd3 ; cmp dx, bx
    jnz short scan_free_list
expand_current_heap:
    call grow_existing_heap
    jmp short restore_allocation_frame
allocate_first_heap:
    call grow_heap
    jmp short restore_allocation_frame
split_free_block:
    call initialize_heap_block
    jmp short restore_allocation_frame
allocation_size_error:
    db 0x33, 0xc0 ; xor ax, ax
    cwd
    jmp short restore_allocation_frame
check_exact_fit:
    ja short split_free_block
    call unlink_free_block
    mov bx, [0x8]
    mov [0x2], bx
    mov ax, 0x4
restore_allocation_frame:
    mov ds, word [cs:saved_data_segment]
    pop di
    pop si
    pop bp
    retf
allocate_replacement:
    push bx
    mov si, [cs:resize_size_high]
    push si
    mov si, [cs:resize_size_low]
    push si
    push cs
    call allocate_long
    add sp, byte 0x4
    db 0x0b, 0xd2 ; or dx, dx
    jnz short copy_allocation
    pop bx
    ret
copy_allocation:
    pop ds
    mov es, dx
    push es
    push ds
    push bx
    mov dx, [0x0]
    cld
    dec dx
    mov di, 0x4
    db 0x8b, 0xf7 ; mov si, di
    mov cx, 0x6
    rep movsw
    db 0x0b, 0xd2 ; or dx, dx
    jz short release_old_allocation
    mov ax, es
    inc ax
    mov es, ax
    mov ax, ds
    inc ax
    mov ds, ax
copy_next_chunk:
    db 0x33, 0xff ; xor di, di
    db 0x8b, 0xf7 ; mov si, di
    db 0x8b, 0xca ; mov cx, dx
    cmp cx, strict word 0x1000
    jna short copy_chunk
    mov cx, 0x1000
copy_chunk:
    shl cx, 1
    shl cx, 1
    shl cx, 1
    rep movsw
    sub dx, strict word 0x1000
    jna short release_old_allocation
    mov ax, es
    add ax, strict word 0x1000
    mov es, ax
    mov ax, ds
    add ax, strict word 0x1000
    mov ds, ax
    jmp short copy_next_chunk
release_old_allocation:
    mov ds, word [cs:saved_data_segment]
    push cs
    call release_memory
    add sp, byte 0x4
    pop dx
    mov ax, 0x4
    ret
shrink_allocation:
    cmp bx, [cs:next_heap_segment]
    jz short resize_heap_block
    db 0x8b, 0xfb ; mov di, bx
    db 0x03, 0xf8 ; add di, ax
    mov es, di
    db 0x8b, 0xf1 ; mov si, cx
    db 0x2b, 0xf0 ; sub si, ax
    mov [es:0x0], si
    mov [es:0x2], bx
    push es
    push ax
    mov es, bx
    mov [es:0x0], ax
    db 0x8b, 0xd3 ; mov dx, bx
    db 0x03, 0xd1 ; add dx, cx
    mov es, dx
    cmp word [es:0x2], 0x0
    jz short branch_1dbe
    mov [es:0x2], di
    jmp short branch_1dc3
branch_1dbe:
    mov [es:0x8], di
branch_1dc3:
    db 0x8b, 0xf3 ; mov si, bx
    push cs
    call release_memory
    add sp, byte 0x4
    db 0x8b, 0xd6 ; mov dx, si
    mov ax, 0x4
    ret
resize_heap_block:
    push bx
    mov es, bx
    mov [es:0x0], ax
    db 0x03, 0xd8 ; add bx, ax
    push bx
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call resize_or_release
    add sp, byte 0x4
    pop dx
    mov ax, 0x4
    ret
    push bp
    db 0x8b, 0xec ; mov bp, sp
    db 0x33, 0xd2 ; xor dx, dx
    jmp short branch_1df7
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov dx, [bp + 0xc]
branch_1df7:
    mov ax, [bp + 0xa]
    mov bx, [bp + 0x8]
    push si
    push di
    mov word [cs:saved_data_segment], ds
    mov [cs:resize_size_high], dx
    mov [cs:resize_size_low], ax
    db 0x0b, 0xdb ; or bx, bx
    jz short allocate_for_null
    db 0x8b, 0xc8 ; mov cx, ax
    db 0x0b, 0xca ; or cx, dx
    jz short free_for_zero_size
    add ax, strict word 0x13
    adc dx, byte 0x0
    jc short return_null
    test dx, 0xfff0
    jnz short return_null
    mov cl, 0x4
    shr ax, cl
    shl dx, cl
    db 0x0a, 0xe2 ; or ah, dl
    mov es, bx
    mov cx, [es:0x0]
    db 0x3b, 0xc8 ; cmp cx, ax
    jc short move_existing
    ja short shrink_existing
    db 0x8b, 0xd3 ; mov dx, bx
    mov ax, 0x4
    jmp short return_resize
shrink_existing:
    call shrink_allocation
    jmp short return_resize
move_existing:
    call allocate_replacement
    jmp short return_resize
allocate_for_null:
    push dx
    push ax
    push cs
    call allocate_long
    add sp, byte 0x4
    jmp short return_resize
free_for_zero_size:
    push bx
    push ax
    push cs
    call release_memory
    add sp, byte 0x4
return_null:
    db 0x33, 0xc0 ; xor ax, ax
    cwd
return_resize:
    mov ds, word [cs:saved_data_segment]
    pop di
    pop si
    pop bp
    retf

; Resize a DOS block and reconcile the result with the heap.
change_dos_block:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 0x6]
    inc si
    sub si, [0x7b]
    add si, byte 0x3f
    mov cl, 0x6
    shr si, cl
    cmp si, [0x13b2]
    jnz short resize_psp_block
store_new_break:
    mov ax, [bp + 0x6]
    mov dx, [bp + 0x4]
    mov [0x8d], ax
    mov [0x8b], dx
    mov ax, 0x1
    jmp short return_dos_block_result
resize_psp_block:
    mov cl, 0x6
    shl si, cl
    mov dx, [0x91]
    db 0x8b, 0xc6 ; mov ax, si
    add ax, [0x7b]
    db 0x3b, 0xc2 ; cmp ax, dx
    jna short call_dos_resize
    db 0x8b, 0xf2 ; mov si, dx
    sub si, [0x7b]
call_dos_resize:
    push si
    push word [0x7b]
    nop
    push cs
    call resize_dos_block
    pop cx
    pop cx
    db 0x8b, 0xd0 ; mov dx, ax
    cmp dx, byte -1
    jnz short record_available_limit
    db 0x8b, 0xc6 ; mov ax, si
    mov cl, 0x6
    shr ax, cl
    mov [0x13b2], ax
    jmp short store_new_break
record_available_limit:
    mov ax, [0x7b]
    db 0x03, 0xc2 ; add ax, dx
    mov [0x91], ax
    mov word [0x8f], 0x0
    db 0x33, 0xc0 ; xor ax, ax
return_dos_block_result:
    pop si
    pop bp
    ret word 0x4
resize_or_release:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov cx, [0x89]
    mov bx, [0x87]
    mov dx, [bp + 0x6]
    mov ax, [bp + 0x4]
    call compare_huge_pointers
    jc short invalid_program_break
    mov cx, [0x91]
    mov bx, [0x8f]
    mov dx, [bp + 0x6]
    mov ax, [bp + 0x4]
    call compare_huge_pointers
    ja short invalid_program_break
    push word [bp + 0x6]
    push word [bp + 0x4]
    call change_dos_block
    db 0x0b, 0xc0 ; or ax, ax
    jnz short program_break_success
invalid_program_break:
    mov ax, 0xffff
    jmp short return_program_break
program_break_success:
    db 0x33, 0xc0 ; xor ax, ax
return_program_break:
    pop bp
    ret
grow_dos_heap:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x8
    mov ax, [0x8d]
    db 0x33, 0xd2 ; xor dx, dx
    mov cl, 0x4
    call shift_long_left
    add ax, [0x8b]
    adc dx, byte 0x0
    add ax, [bp + 0x4]
    adc dx, [bp + 0x6]
    cmp dx, byte 0xf
    jl short compute_new_break
    jg short grow_failed
    cmp ax, strict word 0xffff
    jna short compute_new_break
grow_failed:
    mov dx, 0xffff
    mov ax, 0xffff
    jmp short return_previous_break
compute_new_break:
    mov dx, [0x8d]
    mov ax, [0x8b]
    mov cx, [bp + 0x6]
    mov bx, [bp + 0x4]
    call huge_add
    mov [bp - 0x2], dx
    mov [bp - 0x4], ax
    mov cx, [0x89]
    mov bx, [0x87]
    call compare_huge_pointers
    jc short grow_failed
    mov cx, [0x91]
    mov bx, [0x8f]
    mov dx, [bp - 0x2]
    mov ax, [bp - 0x4]
    call compare_huge_pointers
    ja short grow_failed
    mov ax, [0x8d]
    mov dx, [0x8b]
    mov [bp - 0x6], ax
    mov [bp - 0x8], dx
    push word [bp - 0x2]
    push word [bp - 0x4]
    call change_dos_block
    db 0x0b, 0xc0 ; or ax, ax
    jz short grow_failed
    mov dx, [bp - 0x6]
    mov ax, [bp - 0x8]
return_previous_break:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret
