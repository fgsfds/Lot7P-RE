/* Callers require base 2..36 and room for the resulting text plus NUL. */
typedef char lot7p_unsigned_text_widths[
    (sizeof(unsigned long) == 4 && sizeof(unsigned int) == 4 && sizeof(char *) == 4) ? 1 : -1];
extern const char __based(__segname("_CODE")) lot7p_integer_digits[];
char *lot7p_unsigned_integer_to_string(unsigned long value, char *destination, unsigned int base)
{
    char reversed[36];
    unsigned int count;
    char *output = destination;
    char digit;
    reversed[0] = 0;
    count = 1;
    do {
        reversed[count] = lot7p_integer_digits[value % base];
        value /= base;
        ++count;
    } while (value);
    do {
        digit = reversed[--count];
        *output++ = digit;
    } while (digit);
    return destination;
}
