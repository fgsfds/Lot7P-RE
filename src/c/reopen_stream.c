/* A registered slot remains linked while close releases its handle/buffer.
   Keep the supplied mode pointer live across that EAX-only helper, preserve
   flag 0x4000, and reopen the same packed slot with sharing mode zero. */
#include "strglob.h"
extern int *lot7p_errno_address(void);
#pragma aux lot7p_errno_address value [eax] modify exact [eax]
#pragma aux lot7p_close_stream_internal parm [eax] value [eax] modify exact [eax]
extern struct stream *lot7p_open_stream_handle(const char *,const char *,unsigned int,struct stream *);
struct stream *lot7p_reopen_stream(const char *path,const char *mode,struct stream *stream)
{
    struct lot7p_stream_link *link=lot7p_stream_list.head;
find_stream:
    if (link) goto compare_stream;
    *lot7p_errno_address()=4;
    return 0;
compare_stream:
    if (link->stream!=stream) {
        link=link->next;
        goto find_stream;
    }
    if (((unsigned char *)&stream->flags)[0]&3)
        lot7p_close_stream_internal(stream);
    stream->flags&=0x4000UL;
    return lot7p_open_stream_handle(path,mode,0,stream);
}
