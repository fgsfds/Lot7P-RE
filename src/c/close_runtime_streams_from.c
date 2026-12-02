#include "strglob.h"
extern struct stream lot7p_standard_streams[20];
extern int lot7p_close_stream(struct stream *);
#pragma aux lot7p_close_stream parm [eax] value [eax] modify exact [eax]
/* The two assembly entry thunks supply first=0 or first=5. */
int lot7p_close_runtime_streams_from(unsigned int first)
{
    struct stream *threshold=lot7p_standard_streams+first;
    struct lot7p_stream_link *link=lot7p_stream_list.head;
    struct lot7p_stream_link *next;
    struct stream *stream;
    unsigned long count=0;
    goto more_streams;
visit_stream:
    next=link->next;
    stream=link->stream;
    if ((((unsigned char *)&stream->flags)[1]&0x40) ||
        (unsigned long)stream>=(unsigned long)threshold) {
        if (((unsigned char *)&stream->flags)[0]&3) {
            lot7p_close_stream(stream);
            ++count;
        }
    }
    link=next;
more_streams:
    if (link) goto visit_stream;
    return (int)count;
}
