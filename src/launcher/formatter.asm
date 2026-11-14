bits 16
org 0xdfb

%define format_integer 0x75c
%define write_hex_word 0xde3
%define convert_float_argument 0x2273
%define format_classes 0x1305
%define null_string 0x12fe

%define flags 0x2
%define output_cursor 0x4
%define conversion 0x5
%define signed_integer 0x6
%define field_width 0x8
%define precision 0xa
%define sign_character 0xb
%define zero_padding 0xe
%define conversion_start 0x10
%define flushed_count 0x12
%define buffer_remaining 0x14
%define write_failed 0x16
%define output_buffer 0x96

; Format text into an 80-byte buffer and send chunks to a callback.
format_output:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x96
    push si
    push di
    mov word [bp - flushed_count], 0x0
    mov word [bp - buffer_remaining], 0x50
    mov word [bp - write_failed], 0x0
    jmp short start_format

; Count characters at ES:DI without consuming the source pointer.
string_length:
    push di
    mov cx, 0xffff
    db 0x32, 0xc0 ; xor al, al
    repne scasb
    not cx
    dec cx
    pop di
    ret

; Emit AL, flushing when the buffer fills.
emit_byte:
    mov [ss:di], al
    inc di
    dec byte [bp - buffer_remaining]
    jnz short emit_done
flush_buffer:
    push bx
    push cx
    push dx
    push es
    lea ax, [bp - output_buffer]
    db 0x2b, 0xf8 ; sub di, ax
    push ss
    lea ax, [bp - output_buffer]
    push ax
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    call word near [bp + 0xe]
    db 0x0b, 0xc0 ; or ax, ax
    jnz short reset_buffer
    mov word [bp - write_failed], 0x1
reset_buffer:
    mov word [bp - buffer_remaining], 0x50
    add [bp - flushed_count], di
    lea di, [bp - output_buffer]
    pop es
    pop dx
    pop cx
    pop bx
emit_done:
    ret

; Scan literal text and dispatch modifiers by character class.
start_format:
    push es
    cld
    lea di, [bp - output_buffer]
    mov [bp - output_cursor], di
resume_format:
    mov di, [bp - output_cursor]
load_format_pointer:
    les si, word [bp + 0x6]
next_character:
    es lodsb
    db 0x0a, 0xc0 ; or al, al
    jz short end_of_format
    cmp al, 0x25
    jz short parse_conversion
write_literal:
    mov [ss:di], al
    inc di
    dec byte [bp - buffer_remaining]
    jg short next_character
    call flush_buffer
    jmp short next_character
end_of_format:
    jmp near finish_output
parse_conversion:
    mov [bp - conversion_start], si
    es lodsb
    cmp al, 0x25
    jz short write_literal
    mov [bp - output_cursor], di
    db 0x33, 0xc9 ; xor cx, cx
    mov [bp - zero_padding], cx
    mov word [bp - flags], 0x20
    mov [bp - sign_character], cl
    mov word [bp - field_width], 0xffff
    mov word [bp - precision], 0xffff
    jmp short dispatch_modifier
next_modifier:
    es lodsb
dispatch_modifier:
    db 0x32, 0xe4 ; xor ah, ah
    db 0x8b, 0xd0 ; mov dx, ax
    db 0x8b, 0xd8 ; mov bx, ax
    sub bl, 0x20
    cmp bl, 0x60
    jnc short invalid_modifier
    mov bl, [bx + format_classes]
    cmp bx, 0x17
    jna short lookup_conversion
    jmp near invalid_conversion
lookup_conversion:
    shl bx, 1
    jmp word near [cs:bx + conversion_table]
invalid_modifier:
    jmp near invalid_conversion

; Parse flags, width, precision, and argument size.
alternate_form:
    cmp ch, 0x0
    ja short invalid_modifier
    or word [bp - flags], 0x1
    jmp short next_modifier
left_align:
    cmp ch, 0x0
    ja short invalid_modifier
    or word [bp - flags], 0x2
    jmp short next_modifier
sign_flag:
    cmp ch, 0x0
    ja short invalid_modifier
    cmp byte [bp - sign_character], 0x2b
    jz short sign_flag_done
    mov [bp - sign_character], dl
sign_flag_done:
    jmp short next_modifier
near_pointer_modifier:
    and word [bp - flags], -33
    jmp short finish_modifier
far_pointer_modifier:
    or word [bp - flags], 0x20
finish_modifier:
    mov ch, 0x5
    jmp short next_modifier
zero_flag_or_digit:
    cmp ch, 0x0
    ja short decimal_digit
    test word [bp - flags], 0x2
    jnz short width_done
    or word [bp - flags], 0x8
    mov ch, 0x1
    jmp short next_modifier
invalid_width:
    jmp near invalid_conversion
star_argument:
    mov di, [bp + 0x4]
    mov ax, [ss:di]
    add word [bp + 0x4], 0x2
    cmp ch, 0x2
    jnc short star_precision
    db 0x0b, 0xc0 ; or ax, ax
    jns short save_width
    neg ax
    or word [bp - flags], 0x2
save_width:
    mov [bp - field_width], ax
    mov ch, 0x3
width_done:
    jmp near next_modifier
star_precision:
    cmp ch, 0x4
    jnz short invalid_width
    mov [bp - precision], ax
    inc ch
    jmp near next_modifier
precision_start:
    cmp ch, 0x4
    jnc short invalid_width
    mov ch, 0x4
    inc word [bp - precision]
    jmp near next_modifier
decimal_digit:
    xchg ax, dx
    sub al, 0x30
    cbw
    cmp ch, 0x2
    ja short precision_digit
    mov ch, 0x2
    xchg ax, [bp - field_width]
    db 0x0b, 0xc0 ; or ax, ax
    jl short width_done
    shl ax, 1
    db 0x8b, 0xd0 ; mov dx, ax
    shl ax, 1
    shl ax, 1
    db 0x03, 0xc2 ; add ax, dx
    add [bp - field_width], ax
    jmp near next_modifier
precision_digit:
    cmp ch, 0x4
    jnz short invalid_width
    xchg ax, [bp - precision]
    db 0x0b, 0xc0 ; or ax, ax
    jz short width_done
    shl ax, 1
    db 0x8b, 0xd0 ; mov dx, ax
    shl ax, 1
    shl ax, 1
    db 0x03, 0xc2 ; add ax, dx
    add [bp - precision], ax
    jmp near next_modifier
long_modifier:
    or word [bp - flags], 0x10
    jmp near finish_modifier
extended_float_modifier:
    or word [bp - flags], 0x100
clear_long_modifier:
    and word [bp - flags], -17
    jmp near finish_modifier

; Fetch integer arguments and convert them to text.
format_octal:
    mov bh, 0x8
    jmp short clear_sign
format_unsigned:
    mov bh, 0xa
    jmp short unsigned_argument
format_hex:
    mov bh, 0x10
    mov bl, 0xe9
    db 0x02, 0xda ; add bl, dl
clear_sign:
    mov byte [bp - sign_character], 0x0
unsigned_argument:
    mov [bp - conversion], dl
    db 0x33, 0xd2 ; xor dx, dx
    mov [bp - signed_integer], dl
    mov di, [bp + 0x4]
    mov ax, [ss:di]
    jmp short consume_integer
signed_argument:
    mov bh, 0xa
    mov byte [bp - signed_integer], 0x1
    mov [bp - conversion], dl
    mov di, [bp + 0x4]
    mov ax, [ss:di]
    cwd
consume_integer:
    inc di
    inc di
    mov [bp + 0x6], si
    test word [bp - flags], 0x10
    jz short save_argument_cursor
    mov dx, [ss:di]
    inc di
    inc di
save_argument_cursor:
    mov [bp + 0x4], di
    lea di, [bp - 0x45]
    db 0x0b, 0xc0 ; or ax, ax
    jnz short mark_nonzero
    db 0x0b, 0xd2 ; or dx, dx
    jnz short mark_nonzero
    cmp word [bp - precision], 0x0
    jnz short convert_integer
    mov byte [ss:di], 0x0
    db 0x8b, 0xc7 ; mov ax, di
    jmp short integer_precision
mark_nonzero:
    or word [bp - flags], 0x4
convert_integer:
    push dx
    push ax
    push ss
    push di
    db 0x8a, 0xc7 ; mov al, bh
    cbw
    push ax
    mov al, [bp - signed_integer]
    push ax
    push bx
    call format_integer
integer_precision:
    push ss
    pop es
    mov dx, [bp - precision]
    db 0x0b, 0xd2 ; or dx, dx
    jnl short measure_integer
    jmp near compute_zero_padding
measure_integer:
    jmp near measure_for_padding

; Format a near or far pointer as hexadecimal.
format_pointer:
    mov [bp - conversion], dl
    mov [bp + 0x6], si
    lea di, [bp - 0x46]
    mov bx, [bp + 0x4]
    push word [ss:bx]
    inc bx
    inc bx
    mov [bp + 0x4], bx
    test word [bp - flags], 0x20
    jz short pointer_offset
    mov dx, [ss:bx]
    inc bx
    inc bx
    mov [bp + 0x4], bx
    push ss
    pop es
    call write_hex_word
    mov al, 0x3a
    stosb
pointer_offset:
    push ss
    pop es
    pop dx
    call write_hex_word
    mov byte [ss:di], 0x0
    mov byte [bp - signed_integer], 0x0
    and word [bp - flags], -5
    lea cx, [bp - 0x46]
    db 0x2b, 0xf9 ; sub di, cx
    xchg cx, di
    mov dx, [bp - precision]
    db 0x3b, 0xd1 ; cmp dx, cx
    jg short pointer_padding
    db 0x8b, 0xd1 ; mov dx, cx
pointer_padding:
    jmp near compute_zero_padding

; Handle character, string, and floating-point arguments.
format_character:
    mov [bp + 0x6], si
    mov [bp - conversion], dl
    mov di, [bp + 0x4]
    mov ax, [ss:di]
    add word [bp + 0x4], 0x2
    push ss
    pop es
    lea di, [bp - 0x45]
    db 0x32, 0xe4 ; xor ah, ah
    mov [ss:di], ax
    mov cx, 0x1
    jmp near apply_field_width
format_string:
    mov [bp + 0x6], si
    mov [bp - conversion], dl
    mov di, [bp + 0x4]
    test word [bp - flags], 0x20
    jnz short read_far_string
    mov di, [ss:di]
    add word [bp + 0x4], 0x2
    push ds
    pop es
    db 0x0b, 0xff ; or di, di
    jmp short check_null_string
read_far_string:
    les di, word [ss:di]
    add word [bp + 0x4], 0x4
    mov ax, es
    db 0x0b, 0xc7 ; or ax, di
check_null_string:
    jnz short measure_string
    push ds
    pop es
    mov di, null_string
measure_string:
    call string_length
    cmp cx, [bp - precision]
    jna short string_ready
    mov cx, [bp - precision]
string_ready:
    jmp near apply_field_width
format_float:
    mov [bp + 0x6], si
    mov [bp - conversion], dl
    mov di, [bp + 0x4]
    mov cx, [bp - precision]
    db 0x0b, 0xc9 ; or cx, cx
    jnl short float_precision_ready
    mov cx, 0x6
float_precision_ready:
    push ss
    push di
    push cx
    push ss
    lea bx, [bp - 0x45]
    push bx
    push dx
    mov ax, 0x1
    and ax, [bp - flags]
    push ax
    mov ax, [bp - flags]
    test ax, 0x100
    jz short consume_double
    mov ax, 0x8
    add word [bp + 0x4], 0xa
    jmp short convert_float
consume_double:
    add word [bp + 0x4], 0x8
    mov ax, 0x6
convert_float:
    push ax
    call convert_float_argument
    push ss
    pop es
    lea di, [bp - 0x45]

; Apply signs, base prefixes, and field padding.
compute_zero_padding:
    test word [bp - flags], 0x8
    jz short check_sign
    mov dx, [bp - field_width]
    db 0x0b, 0xd2 ; or dx, dx
    jng short check_sign
measure_for_padding:
    call string_length
    cmp byte [es:di], 0x2d
    jnz short subtract_digits
    dec cx
subtract_digits:
    db 0x2b, 0xd1 ; sub dx, cx
    jng short check_sign
    mov [bp - zero_padding], dx
check_sign:
    cmp byte [es:di], 0x2d
    jz short adjust_sign_padding
    mov al, [bp - sign_character]
    db 0x0a, 0xc0 ; or al, al
    jz short measure_output
    dec di
    mov [es:di], al
adjust_sign_padding:
    cmp word [bp - zero_padding], 0x0
    jng short measure_output
    mov cx, [bp - precision]
    db 0x0b, 0xc9 ; or cx, cx
    jnl short measure_output
    dec word [bp - zero_padding]
measure_output:
    call string_length
apply_field_width:
    db 0x8b, 0xf7 ; mov si, di
    mov di, [bp - output_cursor]
    mov bx, [bp - field_width]
    mov ax, 0x5
    and ax, [bp - flags]
    cmp ax, strict word 5
    jnz short field_width_ready
    mov ah, [bp - conversion]
    cmp ah, 0x6f
    jnz short check_hex_prefix
    cmp word [bp - zero_padding], 0x0
    jg short field_width_ready
    mov word [bp - zero_padding], 0x1
field_width_ready:
    jmp short pad_field
check_hex_prefix:
    cmp ah, 0x78
    jz short add_hex_prefix
    cmp ah, 0x58
    jnz short pad_field
add_hex_prefix:
    or word [bp - flags], 0x40
    dec bx
    dec bx
    sub word [bp - zero_padding], 0x2
    jnl short pad_field
    mov word [bp - zero_padding], 0x0
pad_field:
    add cx, [bp - zero_padding]
    test word [bp - flags], 0x2
    jnz short emit_prefix
    jmp short check_leading_space
emit_leading_space:
    mov al, 0x20
    call emit_byte
    dec bx
check_leading_space:
    db 0x3b, 0xd9 ; cmp bx, cx
    jg short emit_leading_space
emit_prefix:
    test word [bp - flags], 0x40
    jz short emit_numeric_padding
    mov al, 0x30
    call emit_byte
    mov al, [bp - conversion]
    call emit_byte
emit_numeric_padding:
    mov dx, [bp - zero_padding]
    db 0x0b, 0xd2 ; or dx, dx
    jng short emit_conversion
    db 0x2b, 0xca ; sub cx, dx
    db 0x2b, 0xda ; sub bx, dx
    mov al, [es:si]
    cmp al, 0x2d
    jz short emit_sign
    cmp al, 0x20
    jz short emit_sign
    cmp al, 0x2b
    jnz short start_zero_padding
emit_sign:
    es lodsb
    call emit_byte
    dec cx
    dec bx
start_zero_padding:
    xchg cx, dx
    jcxz restore_character_count
emit_zero:
    mov al, 0x30
    call emit_byte
    loop emit_zero
restore_character_count:
    xchg cx, dx
emit_conversion:
    jcxz check_trailing_space
    db 0x2b, 0xd9 ; sub bx, cx
emit_next_character:
    es lodsb
    mov [ss:di], al
    inc di
    dec byte [bp - buffer_remaining]
    jg short continue_conversion
    call flush_buffer
continue_conversion:
    loop emit_next_character
check_trailing_space:
    db 0x0b, 0xdb ; or bx, bx
    jng short resume_literal_scan
    db 0x8b, 0xcb ; mov cx, bx
emit_trailing_space:
    mov al, 0x20
    call emit_byte
    loop emit_trailing_space
resume_literal_scan:
    jmp near load_format_pointer

; Store the total character count for the count conversion.
store_count:
    mov [bp + 0x6], si
    mov di, [bp + 0x4]
    test word [bp - flags], 0x20
    jnz short read_far_count_pointer
    mov di, [ss:di]
    add word [bp + 0x4], 0x2
    push ds
    pop es
    jmp short compute_count
read_far_count_pointer:
    les di, word [ss:di]
    add word [bp + 0x4], 0x4
compute_count:
    mov ax, 0x50
    sub al, [bp - buffer_remaining]
    add ax, [bp - flushed_count]
    mov [es:di], ax
    test word [bp - flags], 0x10
    jz short resume_after_count
    inc di
    inc di
    mov word [es:di], 0x0
resume_after_count:
    jmp near resume_format

; Emit the unrecognized conversion literally and finish.
invalid_conversion:
    mov si, [bp - conversion_start]
    mov es, word [bp + 0x8]
    mov di, [bp - output_cursor]
    mov al, 0x25
emit_invalid_text:
    call emit_byte
    es lodsb
    db 0x0a, 0xc0 ; or al, al
    jnz short emit_invalid_text
finish_output:
    cmp byte [bp - buffer_remaining], 0x50
    jnl short return_result
    call flush_buffer
return_result:
    pop es
    cmp word [bp - write_failed], 0x0
    jz short return_count
    mov ax, 0xffff
    jmp short restore_registers
return_count:
    mov ax, [bp - flushed_count]
restore_registers:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xc

conversion_table:
    dw sign_flag, alternate_form, star_argument, left_align
    dw precision_start, decimal_digit, long_modifier, extended_float_modifier
    dw clear_long_modifier, zero_flag_or_digit, signed_argument, format_octal
    dw format_unsigned, format_hex, format_pointer, format_float
    dw format_character, format_string, store_count, invalid_conversion
    dw invalid_conversion, invalid_conversion, near_pointer_modifier, far_pointer_modifier
