/* Native selector; C forwards the callback record without invoking its slots. */
/* Native configuration helpers write eleven code-address/null slots. */
typedef void (*lot7p_music_callback_address)(void);
struct lot7p_music_configuration {lot7p_music_callback_address slots[11];};
typedef char configuration_model[(sizeof(lot7p_music_callback_address)==4 && sizeof(struct lot7p_music_configuration)==44) ? 1 : -1];
extern struct lot7p_music_configuration lot7p_music_configuration;
extern volatile int lot7p_music_device,lot7p_music_error;
extern int lot7p_configure_music_callbacks_0(int,struct lot7p_music_configuration *,int);
#pragma aux lot7p_configure_music_callbacks_0 parm [eax] [edx] [ebx] value [eax] modify exact [eax edx ebx]
extern int lot7p_configure_music_callbacks_1(int,struct lot7p_music_configuration *,int);
#pragma aux lot7p_configure_music_callbacks_1 parm [eax] [edx] [ebx] value [eax] modify exact [eax edx ebx]
extern int lot7p_configure_music_callbacks_2(struct lot7p_music_configuration *);
#pragma aux lot7p_configure_music_callbacks_2 parm [eax] value [eax] modify exact [eax]
int lot7p_select_error_dx(int);
#pragma aux lot7p_select_error_dx = parm [edx] value [edx] modify exact []
int lot7p_select_result_ax(int);
#pragma aux lot7p_select_result_ax = parm [eax] value [eax] modify exact []
int lot7p_select_music_device(int,int);
#pragma aux lot7p_select_music_device parm [eax] [edx] value [eax] modify exact [eax edx]
int lot7p_select_music_device(int device,int port)
{
    int result,error;
    lot7p_music_device=device;
    switch (device) {
    case 0: case 1: case 2:
        result=lot7p_configure_music_callbacks_0(device,&lot7p_music_configuration,port);
        break;
    case 3: case 4:
        result=lot7p_configure_music_callbacks_1(device,&lot7p_music_configuration,port);
        break;
    case 5:
        result=lot7p_configure_music_callbacks_2(&lot7p_music_configuration);
        break;
    case 6: case 7: default:
        error=lot7p_select_error_dx(2);
        result=lot7p_select_result_ax(-1);
        lot7p_music_error=error;
        break;
    }
    return result;
}
int lot7p_select_music_end(void) {return 0;}
