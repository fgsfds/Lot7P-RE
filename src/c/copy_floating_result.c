#include "fmtstate.h"

/* Called after a completed conversion inside the formatter's writable scratch
   buffer, with its final byte forced to NUL and leading spaces skipped.
   Finite mantissas contain a decimal point before their fractional zeroes,
   which bounds the backward trim even for zero. Special/overflow output is
   nonempty. This helper does not establish the converter's capacity safety. */
void lot7p_copy_floating_result(char *text,struct lot7p_output_state *state)
{
    char *suffix;
    char byte;
    if (state->flags&1) return;
    while (*text && *text!='e' && *text!='E') ++text;
    suffix=text;
    --text;
    if (state->conversion=='G' || state->conversion=='g')
        while (*text=='0') --text;
    if (*text!='.') ++text;
    do {
        byte=*suffix++;
        *text++=byte;
    } while (byte);
}
