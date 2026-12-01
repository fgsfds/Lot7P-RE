#include "formatcb.h"

/* Formatter buffer fields observed in the callback and its assembly callers. */
struct lot7p_output_buffer {
    unsigned char *cursor;
    unsigned char reserved[12];
    unsigned long count;
};

typedef char lot7p_output_buffer_widths[
    (sizeof(void *) == 4 && sizeof(unsigned long) == 4 &&
     sizeof(struct lot7p_output_buffer) == 20) ? 1 : -1];

void lot7p_buffer_emit_byte(struct lot7p_output_buffer *state, unsigned char value)
{
    *state->cursor++ = value;
    ++state->count;
}
