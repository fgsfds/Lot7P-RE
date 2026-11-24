bits 32

; Zero alignment before the LE runtime entry.
runtime_entry_alignment:
%if EDITION == 0
    times 2 db 0
%elif EDITION == 1
    times 1 db 0
%elif EDITION == 2
    times 3 db 0
%elif EDITION == 3
    times 2 db 0
%endif
