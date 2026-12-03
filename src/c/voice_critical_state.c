/* These word operations preserve all GPRs and wrap the nesting count at 16 bits. */
typedef char voice_word_model[(sizeof(unsigned short)==2 && sizeof(int)==4) ? 1 : -1];
extern volatile unsigned short lot7p_voice_state,lot7p_voice_critical_depth;
void lot7p_reset_voice_critical_state(void);
#pragma aux lot7p_reset_voice_critical_state modify exact []
void lot7p_reset_voice_critical_state(void)
{
    lot7p_voice_state=0;
    lot7p_voice_critical_depth=0;
}
void lot7p_increment_voice_critical_depth(void);
#pragma aux lot7p_increment_voice_critical_depth modify exact []
void lot7p_increment_voice_critical_depth(void)
{
    ++lot7p_voice_critical_depth;
}
