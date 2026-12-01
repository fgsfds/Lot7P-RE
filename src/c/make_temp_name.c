extern unsigned long lot7p_temp_name_seed(void);
extern unsigned long lot7p_hex_digit(long);
/* Empty EDX identity preserves the original constant-offset setup. */
unsigned long lot7p_digit_offset(unsigned long);
#pragma aux lot7p_digit_offset = parm [edx] value [edx] modify exact []
typedef char lot7p_temp_name_widths[(sizeof(void *) == 4 && sizeof(unsigned long) == 4 && sizeof(int) == 4 && (long)0xffffffffUL == -1L && ((int)0x80000000UL >> 4) == -134217728L) ? 1 : -1];
void lot7p_make_temp_name(char *destination, unsigned int suffix)
{
    unsigned long seed_result = lot7p_temp_name_seed();
    unsigned long offset = lot7p_digit_offset(4);
    unsigned long seed = seed_result;
    char *digit;
    char *start = destination;
    destination[0] = 't';
    /* Watcom flat-address round trip; destination has room for 13 bytes. */
    digit = (char *)((unsigned long)destination + offset);
    goto more_seed_digits;
seed_digit:
    *digit = (char)lot7p_hex_digit(seed & 15);
    seed >>= 4;
    --digit;
more_seed_digits:
    if (digit != start)
        goto seed_digit;
    destination[5] = '_';
    destination[6] = (char)lot7p_hex_digit(((int)suffix >> 4) & 15);
    destination[7] = (char)lot7p_hex_digit(suffix & 15);
    destination[8] = '.';
    destination[9] = 't';
    destination[10] = 'm';
    destination[11] = 'p';
    destination[12] = 0;
}
