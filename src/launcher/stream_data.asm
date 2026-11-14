org 0x10ba

; Exit-hook pointers default to a far return.
dw 0
times 3 dw 0x05ec, 0

%assign stream 0x10c8
%macro standard_stream 2
    dw 0, %1
    db %2, 0
    times 12 db 0
    dw stream
    %assign stream stream + 20
%endmacro

standard_stream 0x209, 0
standard_stream 0x20a, 1
standard_stream 0x202, 2
standard_stream 0x243, 3
standard_stream 0x242, 4
times 15 * 20 db 0

dw 20
dw 0x6001, 0x6002, 0x6002, 0xa004, 0xa002
times 15 dw 0
db 0, 0x40, 0xff, 0xff, 0, 0

; DOS error number to C errno translation.
db 0, 19, 2, 2, 4, 5, 6, 8, 8, 8, 20, 21, 5, 19, 14, 22
db 5, 17, 2, 30, 41, 44, 40, 40, 40, 40, 40, 41, 44, 40, 40, 40
db 5, 5, 41, 23, 23
times 13 db 14
db 15, 44, 35, 2, 44, 15, 42, 40, 40, 40, 19, 27, 28, 2, 2, 5
db 15, 2, 23, 40, 42, 19, 42
times 7 db 14
db 35, 14, 28, 40, 23, 35, 37, 19, 40, 0
