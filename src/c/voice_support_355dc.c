/* EDX clobber is conservative: force the original reload before retry. */
extern volatile unsigned lot7p_voice_callback_words[11];
extern int lot7p_set_voice_callback(volatile unsigned *,unsigned);
#pragma aux lot7p_set_voice_callback parm [eax] [edx] value [eax] modify exact [eax edx]
unsigned voice_callback_edx(unsigned);
#pragma aux voice_callback_edx = parm [edx] value [edx] modify exact []
typedef char callback_word_model[(sizeof(unsigned)==4 && sizeof(void *)==4) ? 1 : -1];
int lot7p_voice_support_355dc(unsigned callback)
{
    int result=lot7p_set_voice_callback(&lot7p_voice_callback_words[1],voice_callback_edx(callback));
    if (result!=0) {
        result=lot7p_set_voice_callback(&lot7p_voice_callback_words[2],callback);
        if (result!=0) {result=8;goto done;}
    }
    result=0;
  done:
    return result;
}
int lot7p_voice_pair_installer_end(void) {return 0;}
