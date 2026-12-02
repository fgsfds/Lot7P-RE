/* Native x87 result: the parser preserves EBX/ECX/ESI/EDI/EBP and returns
   one double in ST0. The caller supplies readable terminated text and a live
   eight-byte destination. Passing a NULL end-pointer suppresses its update. */
typedef char scan_float_model[(sizeof(double)==8 && sizeof(void*)==4) ? 1 : -1];
extern double lot7p_parse_floating_text(const char *,char **);
#pragma aux lot7p_parse_floating_text parm [eax] [edx] value [8087] modify exact [eax edx]
void lot7p_scan_floating_argument(const char *text,double *destination)
{
    *destination=lot7p_parse_floating_text(text,0);
}
