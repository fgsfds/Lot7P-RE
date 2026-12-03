/* Preserve native register arguments, backend errors and complete device dispatch. */
typedef char fx_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device,lot7p_fx_error;
extern int lot7p_fx11_backend0(int);
#pragma aux lot7p_fx11_backend0 parm [eax] value [eax] modify exact [eax ebx ecx edx esi edi]
extern int lot7p_fx11_backend5(int);
#pragma aux lot7p_fx11_backend5 parm [eax] value [eax] modify exact [eax ebx ecx edx esi edi]
extern int lot7p_fx11_backend2(int);
#pragma aux lot7p_fx11_backend2 parm [eax] value [eax] modify exact [eax ebx ecx edx esi edi]
extern int lot7p_fx11_backend7(int);
#pragma aux lot7p_fx11_backend7 parm [eax] value [eax] modify exact [eax ebx ecx edx esi edi]
int lot7p_fx11_error_di(int);
#pragma aux lot7p_fx11_error_di = parm [edi] value [edi] modify exact []
int lot7p_fx11_error_cx(int);
#pragma aux lot7p_fx11_error_cx = parm [ecx] value [ecx] modify exact []
int lot7p_fx11_error_si(int);
#pragma aux lot7p_fx11_error_si = parm [esi] value [esi] modify exact []
int lot7p_fx11_error_bx(int);
#pragma aux lot7p_fx11_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_fx11_result_ax(int);
#pragma aux lot7p_fx11_result_ax = parm [eax] value [eax] modify exact []
int lot7p_fx11_device_dx(int);
#pragma aux lot7p_fx11_device_dx = parm [edx] value [edx] modify exact []
int lot7p_fx_operation_11(int handle)
{
    int error,result;
    switch(lot7p_fx11_device_dx(lot7p_fx_device)) {
    case 0:case 1:case 6:
        if(!lot7p_fx11_backend0(handle))break;
        error=lot7p_fx11_error_di(3);
        result=lot7p_fx11_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 5:
        if(!lot7p_fx11_backend5(handle))break;
        error=lot7p_fx11_error_cx(1);
        result=lot7p_fx11_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 2:
        if(!lot7p_fx11_backend2(handle))break;
        error=lot7p_fx11_error_si(1);
        result=lot7p_fx11_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 7:
        if(!lot7p_fx11_backend7(handle))break;
        error=lot7p_fx11_error_bx(1);
        result=lot7p_fx11_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    default:lot7p_fx_error=2;
    }
    return 0;
}
int lot7p_fx11_end(void){return 0;}
