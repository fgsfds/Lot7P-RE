/* Preserve runtime buffer policy and byte-width stream flag updates. */
#include "stream.h"
extern int lot7p_is_terminal(int handle);
void lot7p_initialize_stream_mode(struct stream *stream)
{
    if (!(((unsigned char *)&stream->flags)[1] & 0x20) && lot7p_is_terminal(stream->handle)) {
        ((unsigned char *)&stream->flags)[1] |= 0x20;
        if (!(((unsigned char *)&stream->flags)[1] & 7))
            ((unsigned char *)&stream->flags)[1] |= 2;
    }
}