#include "scanctx.h"
int lot7p_scan_read_limited(struct lot7p_scan_state *state)
{
    int value;
    if (state->conversion_limit--) {
        value = state->read_byte(state);
        if (!(state->flags & 2))
            goto done;
    }
    value = -1;
done:
    return value;
}
