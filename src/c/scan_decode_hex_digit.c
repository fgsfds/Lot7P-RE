extern int lot7p_ascii_lowercase(int);
typedef char lot7p_scanner_integer_width[sizeof(int) == 4 ? 1 : -1];
int lot7p_scan_decode_hex_digit(int value)
{
    if (value >= '0' && value <= '9')
        return value - '0';
    value = lot7p_ascii_lowercase(value);
    if (value >= 'a' && value <= 'f')
        return value - 0x57;
    return 16;
}
