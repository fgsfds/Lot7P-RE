    dd 0
    db "Borland C++ - Copyright 1991 Borland Intl.", 0
    db "Divide error", 13, 10
    db "Abnormal program termination", 13, 10
    times 0x85 - ($ - $$) db 0
    dw 0x1514
    times 0x94 - ($ - $$) db 0
