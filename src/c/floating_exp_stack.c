/* Stack doubles become native x87 arguments; conservative GP clobbers. */
extern double lot7p_exponential_native(double);
#pragma aux lot7p_exponential_native parm [8087] value [8087] modify exact [eax ebx ecx edx esi edi]
double lot7p_exponential_stack(double);
#pragma aux lot7p_exponential_stack parm routine [] value [8087] modify exact [eax ebx ecx edx esi edi]
double lot7p_exponential_stack(double number)
{
    return lot7p_exponential_native(number);
}
