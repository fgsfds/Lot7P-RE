#include "scanctx.h"

/* The caller supplies a cursor after an already consumed byte. */
void lot7p_scan_string_unread_byte(int character, struct lot7p_scan_state *state)
{
    (void)character;
    --state->cursor;
}
