#include "formatcb.h"
#include "fmtstate.h"

/* Forward the complete EDX argument to the existing stream writer. */
struct stream;
extern int lot7p_write_text_byte(int value, struct stream *stream);
void lot7p_format_emit_byte(struct lot7p_output_state *state, int value)
{
    lot7p_write_text_byte(value, state->stream);
    ++state->count;
}