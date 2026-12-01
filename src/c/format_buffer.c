/* Pinned stack variadic ABI, callback binding, and final terminator. */
struct lot7p_output_buffer;
extern void lot7p_buffer_emit_byte(struct lot7p_output_buffer *, unsigned char);
extern int lot7p_format_output(char *, const char *, void *, void (*)(struct lot7p_output_buffer *, unsigned char));
int lot7p_format_buffer(char *destination, const char *format, ...)
{
    char *arguments = (char *)&format + sizeof(format);
    int result = lot7p_format_output(destination, format, &arguments, lot7p_buffer_emit_byte);
    destination[result] = 0;
    return result;
}