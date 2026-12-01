/* Pinned stack variadic ABI, callback binding, and final terminator. */
#include "formatcb.h"
int lot7p_format_buffer(char *destination, const char *format, ...)
{
    char *arguments = (char *)&format + sizeof(format);
    int result = lot7p_format_output(destination, format, &arguments, (lot7p_format_callback)lot7p_buffer_emit_byte);
    destination[result] = 0;
    return result;
}