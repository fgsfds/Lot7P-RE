/* Native port initialization and optional callback installation. */
#include "musiccfg.h"
extern volatile int lot7p_music_error;
extern int lot7p_probe_music_backend_1(int);
#pragma aux lot7p_probe_music_backend_1 parm [eax] value [eax] modify exact [eax]
extern int lot7p_probe_optional_music(void);
#pragma aux lot7p_probe_optional_music value [eax] modify exact [eax]
extern void lot7p_initialize_optional_music(void);
#pragma aux lot7p_initialize_optional_music modify exact [eax]
extern int lot7p_install_music_configuration(struct lot7p_music_configuration *);
#pragma aux lot7p_install_music_configuration parm [eax] value [eax] modify exact [eax]
extern void lot7p_music1_slot0(void),lot7p_music1_slot1(void),lot7p_music1_slot2(void);
extern void lot7p_music1_slot3(void),lot7p_music1_slot4(void),lot7p_music1_slot5(void),lot7p_music1_slot6(void);
extern void lot7p_music_optional_slot9(void),lot7p_music_optional_slot10(void);
int lot7p_config1_error_bx(int);
#pragma aux lot7p_config1_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_config1_error_dx(int);
#pragma aux lot7p_config1_error_dx = parm [edx] value [edx] modify exact []
int lot7p_config1_result_ax(int);
#pragma aux lot7p_config1_result_ax = parm [eax] value [eax] modify exact []
int lot7p_config1_result_bx(int);
#pragma aux lot7p_config1_result_bx = parm [ebx] value [ebx] modify exact []
int lot7p_configure_music_callbacks_1(int,struct lot7p_music_configuration *,int);
#pragma aux lot7p_configure_music_callbacks_1 parm [eax] [edx] [ebx] value [eax] modify exact [eax edx ebx]
int lot7p_configure_music_callbacks_1(int device,struct lot7p_music_configuration *configuration,int port)
{
    int status,result,error;
    status=lot7p_probe_music_backend_1(port);
    result=0;
    if(status){error=lot7p_config1_error_bx(1);status=lot7p_config1_result_ax(-1);lot7p_music_error=error;return lot7p_config1_result_ax(status);}
    configuration->slots[0]=lot7p_music1_slot0;
    configuration->slots[1]=lot7p_music1_slot1;
    configuration->slots[2]=lot7p_music1_slot2;
    configuration->slots[3]=lot7p_music1_slot3;
    configuration->slots[4]=lot7p_music1_slot4;
    configuration->slots[5]=lot7p_music1_slot5;
    configuration->slots[6]=lot7p_music1_slot6;
    configuration->slots[7]=0;
    configuration->slots[8]=0;
    configuration->slots[9]=0;
    configuration->slots[10]=0;
    if(device==4 && lot7p_probe_optional_music()) {
        lot7p_initialize_optional_music();
        configuration->slots[9]=lot7p_music_optional_slot9;
        configuration->slots[10]=lot7p_music_optional_slot10;
    }
    if(lot7p_install_music_configuration(configuration)){error=lot7p_config1_error_dx(1);result=lot7p_config1_result_bx(-1);lot7p_music_error=error;}
    return result;
}
int lot7p_music_config1_end(void){return 0;}
