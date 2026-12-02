typedef char patch_close_model[(sizeof(int)==4 && sizeof(unsigned)==4 && sizeof(short)==2 && sizeof(void *)==4 && (short)0x8000U==(-32767-1) && (int)0x80000000U==(-2147483647-1)) ? 1 : -1];
extern unsigned lot7p_dos_close(int);
#pragma aux lot7p_dos_close parm [eax] value [eax] modify exact [eax]
extern volatile unsigned short lot7p_patch_file_error;
int lot7p_patch_file_close(int handle)
{
    unsigned result=lot7p_dos_close(handle);
    lot7p_patch_file_error=(unsigned short)result;
    if ((unsigned short)result) result=16;
    return (int)result;
}
