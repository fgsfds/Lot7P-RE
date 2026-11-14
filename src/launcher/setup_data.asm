; Initial setup status fields and read-only file mode.
db 0x11, 2, 8, 8, 0, 0
times 24 db 10
db 0
db "SETUP.dat", 0, "rb", 0
