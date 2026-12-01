/* Standard-output storage and stack variadic forwarding use the pinned ABI. */
struct stream;
extern unsigned char lot7p_printf_stream[];
extern int lot7p_format_stream(struct stream *, const char *, void *);
int lot7p_print_formatted(const char *format, ...)
{
    char *arguments = (char *)&format + sizeof(format);
    return lot7p_format_stream((struct stream *)lot7p_printf_stream, format, &arguments);
}