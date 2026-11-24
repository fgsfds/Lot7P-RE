bits 32

; Typed initialized-data declarations; selected at assembly time.
game_resource_literals:
%if EDITION == 0
.text_2a8:
    db "SETUP.dat", 0
.text_2b2:
    db "LFART000.DAT", 0
.text_2bf:
    db "LGART000.DAT", 0
.text_2cc:
    db "LCART000.DAT", 0
.text_2d9:
    db "                              LMART000.DAT not found !", 0
.text_310:
    db "                               GAME DATA SAVE ERROR !", 0
.text_346:
    db "                              LVART000.DAT not found !", 0
.text_37d:
    db "                                SAVEGAME not found !", 0
.text_3b2:
    db "            Out of memory for Initial ! You must have 1.7 M Extended memory.", 0
.text_3ff:
    db "                    Memory allocation error ! Try to clean boot.", 0
.text_440:
    db 10, " ================================ M E S S A G E ===============================", 0
.text_491:
    db 10, "                         * Legend of Seven Paladins 3D *                       ", 10, 0
.text_4e3:
    db 10, "%s", 0
.text_4e7:
    db 10, 10, " ***************************** A c c e n d   I n c. ***************************", 0
.text_539:
    db 10, "       ", 0
.text_542:
    db "warp.wav", 0
.text_54b:
    db "ouch.wav", 0
.text_554:
    db "water.wav", 0
.text_55e:
    db "savegam1.dat", 0
.text_56b:
    db "savegam2.dat", 0
.text_578:
    db "savegam3.dat", 0
.text_585:
    db "savegam4.dat", 0
.text_592:
    db "savegam5.dat", 0
.text_59f:
    db "savegam6.dat", 0
.text_5ac:
    db "savegam7.dat", 0
.text_5b9:
    db "savegam8.dat", 0
.text_5c6:
    db "savegam9.dat", 0
.text_5d3:
    db "w+b", 0
.text_5d7:
    db "setup.dat", 0
.text_5e1:
    db "rt", 0
.text_5e4:
    db "75.CFG", 0
.text_5eb:
    db 10, "Please run SETUP first. Thank you!", 0
; Trailing zero alignment
    times 1 db 0
%elif EDITION == 1
.text_2d4:
    db "SETUP.dat", 0
.text_2de:
    db "LCART000.DAT", 0
.text_2eb:
    db "w+b", 0
.text_2ef:
    db "setup.dat", 0
.text_2f9:
    db "                              LMART000.DAT not found !", 0
.text_330:
    db "                               GAME DATA SAVE ERROR !", 0
.text_366:
    db "                              LVART000.DAT not found !", 0
.text_39d:
    db "                                SAVEGAME not found !", 0
.text_3d2:
    db "            Out of memory for Initial ! You must have 1.7 M Extended memory.", 0
.text_41f:
    db "                    Memory allocation error ! Try to clean boot.", 0
.text_460:
    db 10, " ================================ M E S S A G E ===============================", 0
.text_4b1:
    db 10, "                         * Legend of Seven Paladins 3D *                       ", 10, 0
.text_503:
    db 10, "%s", 0
.text_507:
    db 10, 10, " ***************************** A c c e n d   I n c. ***************************", 0
.text_559:
    db 10, "       ", 0
.text_562:
    db "warp.wav", 0
%elif EDITION == 2
.text_1d0:
    db "SETUP.dat", 0
.text_1da:
    db "LFART000.DAT", 0
.text_1e7:
    db "LGART000.DAT", 0
.text_1f4:
    db "LCART000.DAT", 0
.text_201:
    db 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 0
.text_217:
    db "                        ! PASSWORD CHECK ERROR !                       ", 0
.text_25f:
    db "                          SAVEGAME not found !                                  ", 0
.text_2b0:
    db "                      Please Run Setup.exe FIRST !                              ", 0
.text_301:
    db "warp.wav", 0
.text_30a:
    db "ouch.wav", 0
.text_313:
    db "water.wav", 0
.text_31d:
    db "savegam1.dat", 0
.text_32a:
    db "savegam2.dat", 0
.text_337:
    db "savegam3.dat", 0
.text_344:
    db "savegam4.dat", 0
.text_351:
    db "savegam5.dat", 0
.text_35e:
    db "savegam6.dat", 0
.text_36b:
    db "savegam7.dat", 0
.text_378:
    db "savegam8.dat", 0
.text_385:
    db "savegam9.dat", 0
.text_392:
    db "w+b", 0
.text_396:
    db "setup.dat", 0
.text_3a0:
    db "rt", 0
.text_3a3:
    db "75.CFG", 0
.text_3aa:
    db 10, "Please run SETUP first. Thank you!", 0
; Trailing zero alignment
    times 2 db 0
%elif EDITION == 3
.text_1fc:
    db "SETUP.dat", 0
.text_206:
    db "LCART000.DAT", 0
.text_213:
    db "w+b", 0
.text_217:
    db "setup.dat", 0
.text_221:
    db "                        LMART000.DAT not found !                                ", 0
.text_272:
    db "                         GAME DATA SAVE ERROR !                                 ", 0
.text_2c3:
    db "                        LVART000.DAT not found !                                ", 0
.text_314:
    db "                          SAVEGAME not found !                                  ", 0
.text_365:
    db "                      Please Run Setup.exe FIRST !                              ", 0
.text_3b6:
    db "    Out of memory for Initial ! You must have 1.7 M Extended memory.            ", 0
.text_407:
    db "              Memory allocation error ! Try to clean boot.                      ", 0
.text_458:
    db 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 0
.text_46e:
    db "warp.wav", 0
%endif
