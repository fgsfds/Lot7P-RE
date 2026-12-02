extern volatile unsigned lot7p_voice_callback_words[11];
extern int lot7p_set_voice_callback_alternate(volatile unsigned *,unsigned);
#pragma aux lot7p_set_voice_callback_alternate parm [eax] [edx] value [eax] modify exact [eax]
typedef char callback_word_model[(sizeof(unsigned)==4 && sizeof(void *)==4) ? 1 : -1];
int lot7p_voice_support_35684(unsigned type,unsigned callback)
{
    if (type==1) {
        if (lot7p_set_voice_callback_alternate(&lot7p_voice_callback_words[7],callback)==0) return 0;
        return 8;
    }
    if (type==2) {
        if (lot7p_set_voice_callback_alternate(&lot7p_voice_callback_words[8],callback)==0) return 0;
        return 8;
    }
    return 13;
}
int lot7p_voice_selector_end(void) {return 0;}
