#include "stream.h"
extern unsigned long lot7p_parse_stream_mode(const unsigned char *);
extern int lot7p_ascii_lowercase(int);
extern int lot7p_open_shared_handle(const char *, unsigned int, unsigned int, unsigned int);
/* Stack arguments, caller cleanup; the assembly callee preserves all GPRs except EAX. */
#pragma aux lot7p_open_shared_handle parm caller [] value [eax] modify exact [eax]
extern int lot7p_seek_stream(struct stream *, unsigned long, int);
extern void lot7p_release_stream_slot(struct stream *);
extern void lot7p_initialize_stream_mode(struct stream *);
struct stream *lot7p_open_stream_handle(const char *path, const char *mode, unsigned int sharing, struct stream *stream)
{
    unsigned char initial;
    unsigned int flags;
    ((unsigned char *)&stream->flags)[0] &= 0xfc;
    stream->flags |= lot7p_parse_stream_mode((const unsigned char *)mode);
    initial = (unsigned char)lot7p_ascii_lowercase((unsigned char)*mode);
    if (initial == 'r') {
        flags = 0;
        if (((unsigned char *)&stream->flags)[0] & 2)
            flags = 2;
        if (((unsigned char *)&stream->flags)[0] & 0x40)
            flags |= 0x200;
        else
            flags |= 0x100;
        stream->handle = lot7p_open_shared_handle(path, flags, sharing, 0);
    } else {
        flags = (((unsigned char *)&stream->flags)[0] & 1) != 0;
        flags += 0x21;
        if (initial == 'a')
            flags |= 0x10;
        else
            flags |= 0x40;
        if (((unsigned char *)&stream->flags)[0] & 0x40)
            flags |= 0x200;
        else
            flags |= 0x100;
        stream->handle = lot7p_open_shared_handle(path, flags, sharing, 0x180);
        if (initial == 'a' && stream->handle != -1)
            lot7p_seek_stream(stream, 0, 2);
    }
    if (stream->handle == -1) {
        lot7p_release_stream_slot(stream);
        return 0;
    }
    stream->count = 0;
    stream->buffer = 0;
    stream->capacity = 0;
    /* The legacy LINK_STREAM_SLOT destination initializes terminal mode. */
    lot7p_initialize_stream_mode(stream);
    return stream;
}
