bits 32

; Eighty spaces and a NUL, omitted from the patched campaign.
interface_text_scratch:
%if EDITION == 0
    times 80 db ' '
    db 0
%elif EDITION == 1
    times 80 db ' '
    db 0
%elif EDITION == 2
%elif EDITION == 3
    times 80 db ' '
    db 0
%endif
