/* Preserve the complete native dispatch, EDX state flow and error translation. */
extern volatile int lot7p_music_device;
extern volatile int lot7p_music_error;
/* Native stop boundary passes the observable EDX state to the next call.
   Its return is EDX, including any native change; preservation is not assumed. */
extern int lot7p_backend_stop_loop_state(int);
#pragma aux lot7p_backend_stop_loop_state parm [edx] value [edx] modify exact [eax edx]
extern int lot7p_backend_music_operation_04(const unsigned char *,int);
#pragma aux lot7p_backend_music_operation_04 parm [eax] [edx] value [eax] modify exact [eax edx]
int lot7p_music_error_bx(int);
#pragma aux lot7p_music_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_music_error_dx(int);
#pragma aux lot7p_music_error_dx = parm [edx] value [edx] modify exact []
int lot7p_music_result_ax(int);
#pragma aux lot7p_music_result_ax = parm [eax] value [eax] modify exact []
int lot7p_music_operation_04(const unsigned char *,int);
#pragma aux lot7p_music_operation_04 parm [eax] [edx] value [eax] modify exact [eax edx]
int lot7p_music_operation_04(const unsigned char *value,int loop)
{
    int result, error;
    switch (lot7p_music_device) {
    case 0: case 1: case 2: case 3: case 4: case 5:
        loop=lot7p_backend_stop_loop_state(loop);
        result=lot7p_backend_music_operation_04(value,loop);
        if (result!=0) {
            error=lot7p_music_error_bx(3);
            result=lot7p_music_result_ax(-2);
            lot7p_music_error=error;
        }
        break;
    case 6: case 7: default:
        error=lot7p_music_error_dx(2);
        result=lot7p_music_result_ax(-2);
        lot7p_music_error=error;
        break;
    }
    return result;
}
int lot7p_music_dispatch_end(void) {return 0;}
