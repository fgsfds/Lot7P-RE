/* Complete signed decimal exponent field. The original formatter supplies
   requested=3 and capacity=39 minus prior mantissa length. It provides live
   writable scratch for that allowance and owns the terminating NUL. Finite
   conversion bounds |exponent_argument| to 330; inf/NaN bypass this helper. */
typedef char lot7p_exponent_widths[(sizeof(int)==4 && sizeof(char *)==4) ? 1 : -1];
/* Empty same-width register identities; no handwritten instructions. */
int lot7p_exponent_count(int);
#pragma aux lot7p_exponent_count = parm [ecx] value [ecx] modify exact []
int lot7p_exponent_divisor(int);
#pragma aux lot7p_exponent_divisor = parm [ebx] value [ebx] modify exact []
char *lot7p_exponent_cursor(char *);
#pragma aux lot7p_exponent_cursor = parm [esi] value [esi] modify exact []
int lot7p_exponent_value(int);
#pragma aux lot7p_exponent_value = parm [edi] value [edi] modify exact []
int lot7p_exponent_digits(int);
#pragma aux lot7p_exponent_digits = parm [eax] value [eax] modify exact [ecx]
/* Traced caller: finite decimal exponent |e| <= 330, three requested digits.
   Remaining capacity may be nonpositive; the driver owns termination. */
int lot7p_format_exponent(char *buffer_argument,int exponent_argument,int requested_argument,int capacity)
{
    int exponent;
    char *buffer;
    int requested;
    int divisor,digits,length;
    char sign;
    volatile int available;
    exponent=lot7p_exponent_value(exponent_argument);
    available=capacity;
    buffer=lot7p_exponent_cursor(buffer_argument);
    requested=lot7p_exponent_digits(requested_argument);
    if (exponent_argument<0) {
        sign='-';
        exponent=-exponent;
    } else sign='+';
    divisor=lot7p_exponent_divisor(100);
    digits=lot7p_exponent_count(3);
    if (exponent<divisor) {
        divisor=10;
        digits=2;
        if (exponent<divisor) {
            digits=1;
            divisor=digits;
        }
    }
    if (requested==0) {
        requested=2;
        if (digits==3)
            requested=digits;
    }
    length=requested+1;
    if (length<=available) {
        if (digits<=requested) {
            *buffer=sign;
            for (;;) {
                ++buffer;
                if (requested<=digits)
                    break;
                --requested;
                *buffer='0';
            }
            do {
                *buffer=(char)(exponent/divisor+'0');
                exponent%=divisor;
                divisor/=10;
                ++buffer;
            } while (divisor);
        } else length=digits+1;
    }
    return length;
}
