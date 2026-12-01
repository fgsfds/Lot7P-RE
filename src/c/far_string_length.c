unsigned lot7p_far_string_length(const char __far *, unsigned);
/* Preserve ES and the original saved-register frame. The wide-string helper
 * also branches into this function's four-byte pop/pop/pop/return tail. */
#pragma aux lot7p_far_string_length modify exact [eax ebx edx]
typedef char lot7p_far_length_widths[(sizeof(char __far *) == 6 && sizeof(unsigned) == 4) ? 1 : -1];
unsigned lot7p_far_string_length(const char __far *text, unsigned limit)
{
    unsigned length = 0;
    while (*text++ && length != limit)
        ++length;
    return length;
}
