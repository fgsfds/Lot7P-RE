/* Query the native device backend for an opaque sound-effect handle. */
typedef char fx_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device;
extern int lot7p_fx10_backend0(int);
#pragma aux lot7p_fx10_backend0 parm [eax] value [eax] modify exact [eax]
extern int lot7p_fx10_backend5(int);
#pragma aux lot7p_fx10_backend5 parm [eax] value [eax] modify exact [eax]
extern int lot7p_fx10_backend2(int);
#pragma aux lot7p_fx10_backend2 parm [eax] value [eax] modify exact [eax]
extern int lot7p_fx10_backend7(int);
#pragma aux lot7p_fx10_backend7 parm [eax] value [eax] modify exact [eax]
int lot7p_fx_operation_10(int handle)
{
    switch(lot7p_fx_device) {
    case 0:case 1:case 6:return lot7p_fx10_backend0(handle);
    case 5:return lot7p_fx10_backend5(handle);
    case 2:return lot7p_fx10_backend2(handle);
    case 7:return lot7p_fx10_backend7(handle);
    default:return 0;
    }
}
int lot7p_fx10_end(void){return 0;}
