bits 32
    db "AFILE=", 0, ".art", 0
%if CAMPAIGN
    db "MFILE=", 0
%endif
    db ".map", 0, "PSW=", 0
; The two-byte fallback password is stored in the original character encoding.
%if CAMPAIGN
    db 0xeb, 0x9f, 0
%else
    db 0xb2, 0xfa, 0
%endif
