/* Map a negative DOS seek result to patch-library error 16; otherwise zero. */
extern unsigned long lot7p_seek_handle(int,unsigned long,int);
#pragma aux lot7p_seek_handle parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
typedef char patch_seek_model[(sizeof(long)==4 && sizeof(int)==4 && (long)0x80000000UL==(-2147483647L-1)) ? 1 : -1];
int lot7p_patch_file_seek(int handle,long displacement,int origin)
{
    if ((long)lot7p_seek_handle(handle,(unsigned long)displacement,origin)<0)
        return 16;
    return 0;
}
/* The unplaced companion supplies the original one-byte alignment. */
int lot7p_patch_seek_end(void) { return 0; }
