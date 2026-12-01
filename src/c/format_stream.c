#include "formatcb.h"

/* Stream status byte accesses preserve the observed memory update widths. */
#pragma pack(1)
struct stream {
    unsigned char reserved[8];
    void *buffer;
    unsigned long flags;
};
#pragma pack()
struct lot7p_stream_alignment {
    unsigned char prefix;
    struct stream value;
};
typedef char lot7p_stream_layout[(sizeof(struct stream) == 16 &&
    sizeof(struct lot7p_stream_alignment) == 17) ? 1 : -1];
extern void lot7p_allocate_stream_buffer(struct stream *);
extern int lot7p_flush_stream(struct stream *);
int lot7p_format_stream(struct stream *stream, const char *format, void *arguments)
{
    unsigned long saved = stream->flags & 0x30;
    int unbuffered;
    int result;
    ((unsigned char *)&stream->flags)[0] &= 0xcf;
    if (!stream->buffer) lot7p_allocate_stream_buffer(stream);
    unbuffered = 0;
    if (((unsigned char *)&stream->flags)[1] & 4) {
        ((unsigned char *)&stream->flags)[1] &= 0xfb;
        unbuffered = 1;
        ((unsigned char *)&stream->flags)[1] |= 1;
    }
    result = lot7p_format_output(stream, format, arguments, (lot7p_format_callback)lot7p_format_emit_byte);
    if (unbuffered) {
        ((unsigned char *)&stream->flags)[1] &= 0xfe;
        ((unsigned char *)&stream->flags)[1] |= 4;
        lot7p_flush_stream(stream);
    }
    if (((unsigned char *)&stream->flags)[0] & 0x20) result = -1;
    stream->flags |= saved;
    return result;
}