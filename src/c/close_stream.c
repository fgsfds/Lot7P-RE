/* Preserve the original stream wrapper result and call ordering. */
struct stream;
extern int lot7p_close_stream_internal(struct stream *);
extern void lot7p_release_stream_slot(struct stream *);
int lot7p_close_stream(struct stream *stream)
{
    int result;
    if (stream) {
        result = lot7p_close_stream_internal(stream);
        lot7p_release_stream_slot(stream);
    } else {
        result = -1;
    }
    return result;
}