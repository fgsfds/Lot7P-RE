/* Empty ABI identities constrain only the result registers; they emit no instructions. */
int result_eax(int);
#pragma aux result_eax = parm [eax] value [eax] modify exact []
int result_edx(int);
#pragma aux result_edx = parm [edx] value [edx] modify exact []

int lot7p_compare_strings_ignore_case(const unsigned char *left, const unsigned char *right)
{
    unsigned char b, a;
    for (;;) {
        a = *left;
        b = *right;
        if (a >= 65 && a <= 90) a += 32;
        if (b >= 65 && b <= 90) b += 32;
        if (a != b || a == 0) break;
        ++right;
        ++left;
    }
    return result_eax((int)a) - result_edx((int)b);
}
