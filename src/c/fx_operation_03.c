/* Preserve the device dispatch, conditional probe and native volume calls. */
typedef char fx_int_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device;
extern int lot7p_probe_optional_fx(void);
#pragma aux lot7p_probe_optional_fx value [eax] modify exact [eax]
extern void lot7p_fx03_backend0(int);
#pragma aux lot7p_fx03_backend0 parm [eax] modify exact [eax]
extern void lot7p_fx03_backend1(int);
#pragma aux lot7p_fx03_backend1 parm [eax] modify exact [eax]
extern void lot7p_fx03_backend2(int);
#pragma aux lot7p_fx03_backend2 parm [eax] modify exact [eax]
extern void lot7p_fx03_backend5(int);
#pragma aux lot7p_fx03_backend5 parm [eax] modify exact [eax]
void lot7p_fx_operation_03(int state)
{
    switch(lot7p_fx_device) {
    case 0:
        if(!lot7p_probe_optional_fx())goto standard_backend;
        lot7p_fx03_backend0(state);
        return;
    case 1:case 6:
standard_backend:
        lot7p_fx03_backend1(state);
        return;
    case 2:
        lot7p_fx03_backend2(state);
        return;
    case 5:
        lot7p_fx03_backend5(state);
    case 3:case 4:case 7:default:
        return;
    }
}
int lot7p_fx03_end(void){return 0;}
