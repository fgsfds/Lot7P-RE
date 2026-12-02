typedef char patch_open_model[(sizeof(int)==4 && sizeof(unsigned)==4 && sizeof(short)==2 && sizeof(void *)==4 && (short)0x8000U==(-32767-1) && (int)0x80000000U==(-2147483647-1)) ? 1 : -1];
extern unsigned lot7p_dos_open(const char *,unsigned,int *);
#pragma aux lot7p_dos_open parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
extern volatile unsigned short lot7p_patch_file_error;
int lot7p_patch_file_open(const char *name)
{
    int handle;
    unsigned short error=(unsigned short)lot7p_dos_open(name,0,&handle);
    lot7p_patch_file_error=error;
    if (error==0) return handle;
    return -(short)error;
}
