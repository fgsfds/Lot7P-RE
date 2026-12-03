/* Preserve native register arguments, backend errors and complete device dispatch. */
typedef char fx_model[(sizeof(int)==4) ? 1 : -1];
extern volatile int lot7p_fx_device;
extern int lot7p_probe_optional_fx(void);
#pragma aux lot7p_probe_optional_fx value [eax] modify exact [eax]
extern int lot7p_fx04_optional_backend(void);
#pragma aux lot7p_fx04_optional_backend value [eax] modify exact [eax]
extern int lot7p_fx04_standard_backend(void);
#pragma aux lot7p_fx04_standard_backend value [eax] modify exact [eax]
extern int lot7p_fx04_backend2(void);
#pragma aux lot7p_fx04_backend2 value [eax] modify exact [eax]
extern int lot7p_fx04_backend5(void);
#pragma aux lot7p_fx04_backend5 value [eax] modify exact [eax]
int lot7p_fx_operation_04(void)
{
    switch(lot7p_fx_device) {
    case 0:
        if(lot7p_probe_optional_fx())return lot7p_fx04_optional_backend();
    case 1:case 6:return lot7p_fx04_standard_backend();
    case 2:return lot7p_fx04_backend2();
    case 5:return lot7p_fx04_backend5();
    case 3:case 4:case 7:return 255;
    default:return 0;
    }
}
int lot7p_fx04_end(void){return 1;}
