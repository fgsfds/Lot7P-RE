typedef char voice_byte_model[(sizeof(unsigned char)==1 && sizeof(unsigned)==4) ? 1 : -1];
extern volatile unsigned char lot7p_voice_runtime_flag_1;
void lot7p_set_voice_runtime_flag_1(unsigned);
#pragma aux lot7p_set_voice_runtime_flag_1 parm [eax] modify exact [al]
void lot7p_set_voice_runtime_flag_1(unsigned value)
{
    lot7p_voice_runtime_flag_1=(unsigned char)value & 0x18;
}
int lot7p_voice_flag_end(void){return 0;}
