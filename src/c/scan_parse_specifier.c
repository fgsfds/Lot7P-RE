#include "scanctx.h"
extern const unsigned char lot7p_character_class[257];
const unsigned char *lot7p_scan_parse_specifier(const unsigned char *format,
                                               struct lot7p_scan_state *state)
{
    unsigned current, width;
    state->flags |= 1;
    state->flags &= ~4;
    state->flags &= ~8;
    state->flags &= ~16;
    state->flags &= ~32;
    state->flags &= ~64;
    state->flags &= ~128;
    state->conversion_limit = ~0UL;
    if (*format == '*') {
        ++format;
        state->flags &= ~1;
    }
    current = *format;
    if (lot7p_character_class[(unsigned char)(current + 1)] & 0x20) {
        width = 0;
        do {
            width *= 10;
            width += current - '0';
            current = *++format;
        } while (lot7p_character_class[(unsigned char)(current + 1)] & 0x20);
        state->conversion_limit = width;
    }
    if (*format == 'N') {
        ++format;
        state->flags |= 8;
    } else if (*format == 'F') {
        ++format;
        state->flags |= 4;
    }
    switch (*format) {
    case 'h':
        ++format;
        state->flags |= 16;
        break;
    case 'l': case 'w':
        ++format;
        state->flags |= 32;
        break;
    case 'L':
        ++format;
        state->flags |= 64;
        break;
    }
    return format;
}
