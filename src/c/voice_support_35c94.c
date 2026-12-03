typedef char voice_index_model[(sizeof(unsigned)==4 && sizeof(unsigned char)==1) ? 1 : -1];
/* The caller zero-extends a byte selector; this is a bounded byte view of DATA. */
extern volatile unsigned char lot7p_voice_index_bytes[256];
extern void lot7p_configure_voice_channel(unsigned,unsigned);
#pragma aux lot7p_configure_voice_channel parm [eax] [edx] modify exact [eax edx]
unsigned lot7p_voice_index_late(unsigned);
#pragma aux lot7p_voice_index_late = parm [eax] value [eax] modify exact [edx]
unsigned char lot7p_voice_configure_second(unsigned);
#pragma aux lot7p_voice_configure_second parm [eax] value [al] modify exact [eax]
unsigned char lot7p_voice_configure_second(unsigned index)
{
    if(!lot7p_voice_index_bytes[index])return 3;
    lot7p_configure_voice_channel(1,lot7p_voice_index_late(index));
    return 0;
}
int lot7p_voice_configure_end(void){return 0;}
