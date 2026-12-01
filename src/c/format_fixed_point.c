#include "fmtstate.h"
/* Signed 16.16 bit pattern. The caller supplies scratch capacity for the
   chosen nonnegative precision (or default sentinel), sign, point and carry.
   This union follows the pinned little-endian Watcom word representation. */
union fixed_word {
    unsigned long bits;
    struct { unsigned short low,high; } words;
};
typedef char fixed_model[(sizeof(union fixed_word)==4 && sizeof(unsigned short)==2 &&
    (long)0x80000000UL==(-2147483647L-1L)) ? 1 : -1];
extern char *lot7p_signed_integer_to_string(unsigned long,char *,unsigned);
#pragma aux lot7p_signed_integer_to_string parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
/* Empty register contracts order cursor capture before state placement. */
char *fixed_cursor(char *);
#pragma aux fixed_cursor = parm [ecx] value [ecx] modify exact [esi]
struct lot7p_output_state *fixed_state(struct lot7p_output_state *);
#pragma aux fixed_state = parm [esi] value [esi] modify exact []
void lot7p_format_fixed_point(char *buffer,unsigned long value,struct lot7p_output_state *state_argument)
{
    union fixed_word fraction;
    char *cursor=fixed_cursor(buffer),*start;
    struct lot7p_output_state *state=fixed_state(state_argument);
    int digit;
    fraction.bits=value;
    if ((long)fraction.bits<0) {
        fraction.bits=0UL-fraction.bits;
        *cursor++='-';
    }
    if (state->precision==0xffffffffUL)
        state->precision=4;
    lot7p_signed_integer_to_string(fraction.words.high,cursor,10);
    start=cursor;
    while (*cursor)
        ++cursor;
    if (state->precision) {
        *cursor++='.';
        for (digit=0;digit<(long)state->precision;++digit) {
            fraction.words.high=0;
            fraction.bits*=10;
            *cursor++=(char)(((const unsigned char *)&fraction)[2]+'0');
        }
        *cursor=0;
    }
    if (((const unsigned char *)&fraction)[1]&0x80) {
carry_digit:
        if (cursor==start) {
            *cursor++='1';
            while (*cursor=='0')
                ++cursor;
            if (*cursor=='.') {
                *cursor++='0';
                *cursor++='.';
                while (*cursor=='0')
                    ++cursor;
            }
            *cursor++='0';
            *cursor=0;
            goto done;
        }
        --cursor;
        if (*cursor=='.')
            --cursor;
        if (*cursor!='9') {
            ++*cursor;
            goto done;
        }
        *cursor='0';
        goto carry_digit;
    }
done:;
}
