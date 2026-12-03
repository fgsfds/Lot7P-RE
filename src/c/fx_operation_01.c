/* Preserve native register arguments, backend errors and complete device dispatch. */
typedef char fx_int_model[sizeof(int)==4?1:-1];
extern volatile int lot7p_fx_device,lot7p_fx_error;
extern int lot7p_fx01_backend0(void);
#pragma aux lot7p_fx01_backend0 value [eax] modify exact [eax]
extern int lot7p_fx01_backend5(int);
#pragma aux lot7p_fx01_backend5 parm [edx] value [edx] modify exact [eax edx]
extern int lot7p_fx01_backend2(int);
#pragma aux lot7p_fx01_backend2 parm [edx] value [edx] modify exact [eax edx]
extern int lot7p_fx01_backend7(int);
#pragma aux lot7p_fx01_backend7 parm [edx] value [edx] modify exact [eax edx]
int lot7p_fx01_result_dx(int);
#pragma aux lot7p_fx01_result_dx = parm [edx] value [edx] modify exact []
int lot7p_fx01_error_bx(int);
#pragma aux lot7p_fx01_error_bx = parm [ebx] value [ebx] modify exact []
int lot7p_fx01_device_ax(int);
#pragma aux lot7p_fx01_device_ax = parm [eax] value [eax] modify exact []
int lot7p_fx_operation_01(void)
{
 int device=lot7p_fx01_device_ax(lot7p_fx_device);
 int result=lot7p_fx01_result_dx(0),error;
 switch(device){
 case 0:case 1:case 6:
  result=lot7p_fx01_backend0();
  if(result){
   error=lot7p_fx01_error_bx(3);
   result=lot7p_fx01_result_dx(-1);
   lot7p_fx_error=error;
   return result;
  }
  break;
 case 5:return lot7p_fx01_backend5(result);
 case 2:return lot7p_fx01_backend2(result);
 case 7:return lot7p_fx01_backend7(result);
 default:lot7p_fx_error=2;result=-1;
 }
 return result;
}
int lot7p_fx01_end(void){return 0;}
