/* Pinned Watcom stack variadic ABI: cursor immediately follows format. */
extern int lot7p_scan_string_variadic(const char *, const char *, void *);
int lot7p_scan_string(const char *source, const char *format, ...)
{
    char *arguments = (char *)&format + sizeof(format);
    return lot7p_scan_string_variadic(source, format, &arguments);
}