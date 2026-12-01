extern unsigned long lot7p_dos_error_value;
extern unsigned char lot7p_dos_major_version;
extern const signed char lot7p_dos_error_table[20];
extern int *lot7p_errno_address(void);
typedef char lot7p_error_widths[(sizeof(int) == 4 && sizeof(unsigned long) == 4 && sizeof(short) == 2) ? 1 : -1];
int lot7p_set_dos_error(unsigned long error)
{
    unsigned char code = (unsigned char)error;
    int value;
    lot7p_dos_error_value = code;
    if (error < 0x100UL) {
        if (lot7p_dos_major_version >= 3) {
            if ((unsigned char)error == 0x50)
                code = 14;
            else if ((unsigned char)error >= 0x22)
                code = 19;
            else if ((unsigned char)error >= 0x20)
                code = 5;
        }
        if (code > 19)
            code = 19;
        value = (short)lot7p_dos_error_table[code];
    } else
        value = (int)((error >> 8) & 0xffUL);
    *lot7p_errno_address() = value;
    return -1;
}
