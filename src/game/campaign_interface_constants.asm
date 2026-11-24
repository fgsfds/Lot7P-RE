bits 32

; Campaign interface row positions and tile-number words.
campaign_interface_constants:
%if EDITION == 0
    dd 30, 63, 96, 129, 162
    dw 645, 647, 649, 651, 652, 646, 648, 650, 650, 653
%elif EDITION == 1
%elif EDITION == 2
    dd 30, 63, 96, 129, 162
    dw 645, 647, 649, 651, 652, 646, 648, 650, 650, 653
%elif EDITION == 3
%endif
