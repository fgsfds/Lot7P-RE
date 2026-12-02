#include "strglob.h"
extern struct stream lot7p_standard_streams[20];
extern unsigned char lot7p_stderr_buffer_flags;
extern void *lot7p_allocate_memory(unsigned long);
#pragma aux lot7p_allocate_memory parm [eax] value [eax] modify exact [eax]
/* Original startup requires each eight-byte node allocation to succeed. */
void lot7p_initialize_standard_streams(void)
{
    struct stream *stream=lot7p_standard_streams;
    struct lot7p_stream_link *link;
    goto more_streams;
visit_stream:
    link=lot7p_allocate_memory(sizeof(*link));
    link->stream=stream;
    link->next=lot7p_stream_list.head;
    ++stream;
    lot7p_stream_list.head=link;
more_streams:
    if (stream->flags) goto visit_stream;
    lot7p_stderr_buffer_flags&=0xf8;
    lot7p_stderr_buffer_flags|=4;
}
