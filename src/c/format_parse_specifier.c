#include "fmtstate.h"
/* The pinned non-huge Watcom 9.01 va_arg(int) advances a char cursor by
   four bytes, then reads the preceding promoted int slot. */
extern const unsigned char *lot7p_format_parse_flags(const unsigned char *, struct lot7p_output_state *);
#pragma aux lot7p_format_parse_flags parm [eax] [edx] value [eax] modify exact [eax]
const unsigned char *lot7p_format_parse_specifier(const unsigned char *format, char **arguments,
                                                struct lot7p_output_state *state)
{
    const unsigned char *next;
    state->prefix[0] = 0;
    state->padding = ' ';
    format = lot7p_format_parse_flags(format, state);
    state->width = 0;
    if (*format >= '0' && *format <= '9') {
        do {
            state->width = state->width * 10 + (*format++ - '0');
        } while (*format >= '0' && *format <= '9');
    } else if (*format == '*') {
        *arguments += 4;
        state->width = *(const int *)(*arguments - 4);
        if ((long)state->width < 0) {
            state->width = 0UL - state->width;
            state->flags |= 8;
        }
        ++format;
    }
    state->precision = 0xffffffffUL;
    if (*format == '.') {
        ++format;
        state->precision = 0;
        if (*format == '*') {
            *arguments += 4;
            state->precision = *(const int *)(*arguments - 4);
            if ((long)state->precision < 0)
                state->precision = 0xffffffffUL;
            ++format;
        } else {
            while (*format >= '0' && *format <= '9')
                state->precision = state->precision * 10 + (*format++ - '0');
        }
    }
    next = format + 1;
    switch (*format) {
    case 'l': case 'w': ++format; state->flags |= 0x20; break;
    case 'h': ++format; state->flags |= 0x10; break;
    case 'F': ++format; state->flags |= 0x80; break;
    case 'L': case 'N': format = next; state->flags |= 0x40; break;
    }
    return format;
}

const unsigned char *lot7p_format_parse_flags(const unsigned char *format, struct lot7p_output_state *state)
{
    state->flags=0;
    for (;;) {
        if (*format=='-') state->flags|=8;
        else if (*format=='#') state->flags|=1;
        else if (*format=='+') { state->flags|=4; state->flags&=0xfd; }
        else if (*format==' ') { if (!(state->flags&4)) state->flags|=2; }
        else if (*format=='0') state->padding='0';
        else return format;
        ++format;
    }
}
