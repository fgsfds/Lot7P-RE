/* Preserve native register arguments, backend errors and complete device dispatch. */
typedef char fx_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device,lot7p_fx_error;
extern int lot7p_fx05_backend0(int,int,int,int);
#pragma aux lot7p_fx05_backend0 parm [eax] [edx] [ebx] [ecx] value [eax] modify exact [eax ebx ecx edx]
extern int lot7p_fx05_backend2(int,int);
#pragma aux lot7p_fx05_backend2 parm [eax] [edx] value [eax] modify exact [eax edx]
int lot7p_fx05_error_cx(int);
#pragma aux lot7p_fx05_error_cx = parm [ecx] value [ecx] modify exact []
int lot7p_fx05_error_bx(int);
#pragma aux lot7p_fx05_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_fx05_error_dx(int);
#pragma aux lot7p_fx05_error_dx = parm [edx] value [edx] modify exact []
int lot7p_fx05_result_ax(int);
#pragma aux lot7p_fx05_result_ax = parm [eax] value [eax] modify exact []
int lot7p_fx_operation_05(int handle,int a,int b,int c)
{
    int device=lot7p_fx_device;
    int result=0,error;
    switch(device) {
    case 0:case 1:case 6:
        result=lot7p_fx05_backend0(handle,a,b,c);
        if(result!=-1)break;
        error=lot7p_fx05_error_cx(3);
        result=lot7p_fx05_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 2:
        result=lot7p_fx05_backend2(handle,a);
        if(result!=-1)break;
        error=lot7p_fx05_error_bx(3);
        result=lot7p_fx05_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 5:case 7:break;
    default:
        error=lot7p_fx05_error_dx(2);
        result=lot7p_fx05_result_ax(-1);
        lot7p_fx_error=error;
    }
    return result;
}
int lot7p_fx05_end(void){return 0;}
