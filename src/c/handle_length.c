/* Seek to the end and restore the original position, even if the end seek fails. */
extern unsigned long lot7p_seek_handle(int,unsigned long,int);
#pragma aux lot7p_seek_handle parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
typedef char handle_length_model[(sizeof(long)==4 && sizeof(int)==4 &&
    (long)0x80000000UL==(-2147483647L-1)) ? 1 : -1];
long lot7p_handle_length(int handle)
{
    unsigned long position=lot7p_seek_handle(handle,0,1);
    unsigned long end;
    if (position==0xffffffffUL)
        return -1L;
    end=lot7p_seek_handle(handle,0,2);
    lot7p_seek_handle(handle,position,0);
    return (long)end;
}
