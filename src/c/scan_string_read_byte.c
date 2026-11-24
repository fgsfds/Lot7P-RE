#include "scanctx.h"

int lot7p_scan_string_read_byte(struct lot7p_scan_state *state)
{
    int result = *state->cursor;
    if (result) {
        ++state->cursor;
    } else {
        state->flags |= 2;
        result = -1;
    }
    return result;
}
