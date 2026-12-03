/* Native probe, eleven callback stores and error translation. */
#include "musiccfg.h"
extern volatile int lot7p_music_error;
extern int lot7p_probe_music_backend_2(void);
#pragma aux lot7p_probe_music_backend_2 value [eax] modify exact [eax]
extern int lot7p_install_music_configuration(struct lot7p_music_configuration *);
#pragma aux lot7p_install_music_configuration parm [eax] value [eax] modify exact [eax]
extern void lot7p_music2_slot0(void),lot7p_music2_slot1(void),lot7p_music2_slot3(void);
extern void lot7p_music2_slot4(void),lot7p_music2_slot6(void),lot7p_music2_slot9(void),lot7p_music2_slot10(void);
int lot7p_config2_error_bx(int);
#pragma aux lot7p_config2_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_config2_error_dx(int);
#pragma aux lot7p_config2_error_dx = parm [edx] value [edx] modify exact []
int lot7p_config2_result_ax(int);
#pragma aux lot7p_config2_result_ax = parm [eax] value [eax] modify exact []
int lot7p_config2_result_bx(int);
#pragma aux lot7p_config2_result_bx = parm [ebx] value [ebx] modify exact []
int lot7p_configure_music_callbacks_2(struct lot7p_music_configuration *configuration)
{
    int status,result,error;
    status=lot7p_probe_music_backend_2();
    result=0;
    if (status) {error=lot7p_config2_error_bx(1);status=lot7p_config2_result_ax(-1);lot7p_music_error=error;return status;}
    configuration->slots[0]=lot7p_music2_slot0;
    configuration->slots[1]=lot7p_music2_slot1;
    configuration->slots[3]=lot7p_music2_slot3;
    configuration->slots[4]=lot7p_music2_slot4;
    configuration->slots[6]=lot7p_music2_slot6;
    configuration->slots[9]=lot7p_music2_slot9;
    configuration->slots[10]=lot7p_music2_slot10;
    configuration->slots[2]=0;
    configuration->slots[5]=0;
    configuration->slots[7]=0;
    configuration->slots[8]=0;
    if (lot7p_install_music_configuration(configuration)) {error=lot7p_config2_error_dx(1);result=lot7p_config2_result_bx(-1);lot7p_music_error=error;}
    return result;
}
int lot7p_music_config2_end(void) {return 0;}
