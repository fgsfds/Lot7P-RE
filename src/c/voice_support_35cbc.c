extern volatile unsigned char lot7p_voice_startup_active;
extern volatile unsigned char lot7p_voice_selector_first,lot7p_voice_selector_second;
extern volatile unsigned lot7p_voice_startup_state;
extern unsigned char lot7p_voice_configure_first(unsigned);
#pragma aux lot7p_voice_configure_first parm [eax] value [al] modify exact [eax]
extern unsigned char lot7p_voice_configure_second(unsigned);
#pragma aux lot7p_voice_configure_second parm [eax] value [al] modify exact [eax]
extern int lot7p_voice_support_355dc(unsigned);
#pragma aux lot7p_voice_support_355dc parm [eax] value [eax] modify exact [eax]
extern int lot7p_voice_startup_callback(unsigned);
typedef char voice_startup_model[(sizeof(unsigned)==4 && sizeof(void *)==4) ? 1 : -1];
int lot7p_voice_support_35cbc(void)
{
    unsigned char result;
    int status;
    lot7p_voice_startup_active=1;
    result=lot7p_voice_configure_first(lot7p_voice_selector_first);
    if (result!=0) return result;
    result=lot7p_voice_configure_second(lot7p_voice_selector_second);
    if (result!=0) return result;
    status=lot7p_voice_support_355dc((unsigned)lot7p_voice_startup_callback);
    if (status!=0) return 8;
    lot7p_voice_startup_state=(unsigned)status;
    return status;
}
int lot7p_voice_startup_end(void) {return 0;}
