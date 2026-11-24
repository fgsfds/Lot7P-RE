bits 32

; Back up the scanner input cursor.
scan_string_unread_byte:
    dec dword [edx + 8]
    ret
