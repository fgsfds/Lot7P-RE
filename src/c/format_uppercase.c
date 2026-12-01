extern long lot7p_ascii_uppercase(long);
#pragma aux lot7p_ascii_uppercase parm [eax] value [eax] modify exact [eax]
void lot7p_format_uppercase(unsigned char *text)
{
    while (*text) {
        *text=(unsigned char)lot7p_ascii_uppercase(*text);
        ++text;
    }
}
