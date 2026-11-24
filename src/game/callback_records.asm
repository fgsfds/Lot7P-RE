bits 32
; Packed six-byte callback records. The final high pointer byte lives in
; the LE loader's zero-filled page tail and is omitted from the stored file.
%macro callback 2
    db 0, %1
    dd %2
%endmacro
    callback 32, CALLBACK_0
    callback 32, CALLBACK_1
    callback 32, CALLBACK_2
    callback 32, CALLBACK_3
    callback 32, CALLBACK_4
    callback 1, CALLBACK_5
    callback 2, CALLBACK_6
    callback 32, CALLBACK_7
    callback 32, CALLBACK_8
    callback 1, CALLBACK_9
    callback 1, CALLBACK_10
    callback 0, CALLBACK_11
    callback 2, CALLBACK_12
    callback 0, CALLBACK_13
    callback 0, CALLBACK_14
    callback 0, CALLBACK_15
