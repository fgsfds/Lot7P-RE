/* Preserve backend shutdown results, error mapping and the default zero return. */
typedef char fx_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device,lot7p_fx_error;
extern int lot7p_fx12_backend0(void);
#pragma aux lot7p_fx12_backend0 value [eax] modify exact [eax]
extern int lot7p_fx12_backend5(void);
#pragma aux lot7p_fx12_backend5 value [eax] modify exact [eax]
int lot7p_fx12_error_cx(int);
#pragma aux lot7p_fx12_error_cx = parm [ecx] value [ecx] modify exact []
int lot7p_fx12_error_bx(int);
#pragma aux lot7p_fx12_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_fx12_result_ax(int);
#pragma aux lot7p_fx12_result_ax = parm [eax] value [eax] modify exact []
int lot7p_fx_operation_12(void)
{
    int error,result;
    switch(lot7p_fx_device) {
    case 0:case 1:case 6:
        if(!lot7p_fx12_backend0())break;
        error=lot7p_fx12_error_cx(3);
        result=lot7p_fx12_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 5:
        if(!lot7p_fx12_backend5())break;
        error=lot7p_fx12_error_bx(1);
        result=lot7p_fx12_result_ax(-2);
        lot7p_fx_error=error;
        return result;
    case 2:case 7:break;
    default:lot7p_fx_error=2;
    }
    return 0;
}
int lot7p_fx12_end(void){return 0;}
