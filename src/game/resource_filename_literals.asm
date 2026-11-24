bits 32
    db "rb", 0, "LVART000.DAT", 0, "LMART000.DAT", 0
%if PROLOGUE
    db "LOSP0000.DAT", 0, "L0ART000.DAT", 0
%else
    db "LOSP0001.DAT", 0, "L1ART000.DAT", 0
%endif
