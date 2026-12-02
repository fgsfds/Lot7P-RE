/* Stack doubles become native x87 arguments; conservative GP clobbers. */
extern double lot7p_power_native(double,double);
#pragma aux lot7p_power_native parm [8087] [8087] value [8087] modify exact [eax ebx ecx edx esi edi]
double lot7p_power_stack(double,double);
#pragma aux lot7p_power_stack parm routine [] value [8087] modify exact [eax ebx ecx edx esi edi]
double lot7p_power_stack(double base,double exponent)
{
    return lot7p_power_native(base,exponent);
}
