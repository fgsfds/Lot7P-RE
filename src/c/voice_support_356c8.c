extern volatile unsigned lot7p_voice_callback_words[11];
extern int lot7p_set_voice_callback_alternate(volatile unsigned *,unsigned);
#pragma aux lot7p_set_voice_callback_alternate parm [eax] [edx] value [eax] modify exact [eax]
typedef char callback_word_model[(sizeof(unsigned)==4 && sizeof(void *)==4) ? 1 : -1];
int lot7p_voice_support_356c8(unsigned callback)
{
    int result=lot7p_set_voice_callback_alternate(&lot7p_voice_callback_words[10],callback);
    if (result!=0) result=8;
    return result;
}
int lot7p_voice_callback_wrapper_end(void) {return 0;}
