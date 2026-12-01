#include "scanctx.h"
extern const unsigned char lot7p_character_class[257];
unsigned lot7p_scan_skip_whitespace(struct lot7p_scan_state *state)
{
    unsigned count = 0;
    int value;
    for (;;) {
        value = state->read_byte(state);
        if (!(lot7p_character_class[(unsigned char)((unsigned)value + 1)] & 2))
            break;
        ++count;
    }
    if (!(state->flags & 2))
        state->unread_byte(value, state);
    return count;
}
