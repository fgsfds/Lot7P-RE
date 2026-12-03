typedef char callback_word_model[(sizeof(unsigned)==4 && sizeof(void *)==4)?1:-1];
/* Keep the saved flags on the stack only inside this balanced hardware block. */
void lot7p_store_callback_critical(volatile unsigned *,unsigned);
#pragma aux lot7p_store_callback_critical = "pushf" "cli" "mov [ebx],edx" "popf" parm [ebx] [edx] modify exact []
volatile unsigned *lot7p_callback_slot_bx(volatile unsigned *);
#pragma aux lot7p_callback_slot_bx = parm [ebx] value [ebx] modify exact []
int lot7p_set_voice_callback_alternate(volatile unsigned *,unsigned);
#pragma aux lot7p_set_voice_callback_alternate parm [eax] [edx] value [eax] modify exact [eax]
int lot7p_set_voice_callback_alternate(volatile unsigned *slot,unsigned callback)
{
 volatile unsigned *held=lot7p_callback_slot_bx(slot);
 if(*slot==0 || callback==0){
  lot7p_store_callback_critical(held,callback);
  return 0;
 }
 return 1;
}
int lot7p_callback_store_end(void){return 0;}
