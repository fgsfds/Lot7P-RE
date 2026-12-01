#include "strglob.h"
extern int lot7p_flush_stream(struct stream *);
int lot7p_flush_streams_with_flags(unsigned long mask)
{
    struct lot7p_stream_link *link = lot7p_stream_list.head;
    unsigned long count = 0;
    goto more_streams;
visit_stream:
    {
        struct stream *stream = link->stream;
        if (stream->flags & mask) {
            ++count;
            if (((unsigned char *)&stream->flags)[1] & 0x10)
                lot7p_flush_stream(stream);
        }
        link = link->next;
    }
more_streams:
    if (link)
        goto visit_stream;
    return (int)count;
}
