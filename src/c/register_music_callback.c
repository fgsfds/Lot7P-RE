/* Register the native callback with its unchanged hardware argument. */
typedef void (*lot7p_music_code_address)(void);
typedef char code_address_model[(sizeof(lot7p_music_code_address)==4 && sizeof(unsigned int)==4) ? 1 : -1];
extern void lot7p_music_callback_31f4c(void);
extern int lot7p_native_music_37184(lot7p_music_code_address,unsigned int);
#pragma aux lot7p_native_music_37184 parm [eax] [edx] value [eax] modify exact [eax edx]
unsigned int lot7p_music_argument_dx(unsigned int);
#pragma aux lot7p_music_argument_dx = parm [edx] value [edx] modify exact [eax]
int lot7p_register_music_callback(void)
{
    unsigned int argument=lot7p_music_argument_dx(187);
    return lot7p_native_music_37184(lot7p_music_callback_31f4c,argument);
}
int lot7p_music_register_end(void){return 0;}
