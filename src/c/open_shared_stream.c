struct stream;
extern struct stream *lot7p_allocate_stream_slot(struct stream *);
extern struct stream *lot7p_open_stream_handle(const char *, const char *, unsigned int, struct stream *);
struct stream *lot7p_open_shared_stream(const char *path, const char *mode, unsigned int sharing)
{
    struct stream *stream = lot7p_allocate_stream_slot(0);
    if (stream)
        stream = lot7p_open_stream_handle(path, mode, sharing, stream);
    return stream;
}
