/* Preserve the original stream wrapper result and call ordering. */
struct stream;
extern struct stream *lot7p_open_shared_stream(const char *, const char *, unsigned int);
struct stream *lot7p_open_stream(const char *path, const char *mode)
{
    return lot7p_open_shared_stream(path, mode, 0);
}