extern volatile unsigned lot7p_voice_callback_words[11];
extern volatile unsigned lot7p_voice_io_state;
extern volatile unsigned lot7p_voice_interrupt_depth;
typedef char voice_init_model[(sizeof(unsigned)==4 && sizeof(void *)==4) ? 1 : -1];
/* Register-only identity; no handwritten instructions. */
unsigned voice_zero_edx(unsigned);
#pragma aux voice_zero_edx = parm [edx] value [edx] modify exact []
void lot7p_initialize_voice_callbacks(void)
{
    unsigned zero=voice_zero_edx(0);
    lot7p_voice_callback_words[0]=zero;
    lot7p_voice_callback_words[1]=zero;
    lot7p_voice_callback_words[2]=zero;
    lot7p_voice_callback_words[3]=zero;
    lot7p_voice_callback_words[4]=zero;
    lot7p_voice_callback_words[5]=zero;
    lot7p_voice_callback_words[6]=zero;
    lot7p_voice_callback_words[7]=zero;
    lot7p_voice_callback_words[8]=zero;
    lot7p_voice_callback_words[9]=zero;
    lot7p_voice_callback_words[10]=zero;
    lot7p_voice_io_state=zero;
    lot7p_voice_interrupt_depth=zero;
}
int lot7p_voice_init_end(void) {return 0;}
