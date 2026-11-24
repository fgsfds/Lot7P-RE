/* Preserve the original common zero-result and return blocks. */
int result_eax(int);
#pragma aux result_eax = parm [eax] value [eax] modify exact []
int result_edx(int);
#pragma aux result_edx = parm [edx] value [edx] modify exact []

int lot7p_compare_string_prefix_ignore_case(const unsigned char *left, const unsigned char *right, unsigned long count)
{
    unsigned char a, b;
    int result;
check_count:
    if (count != 0) goto compare;
zero_result:
    result = 0;
    goto done;
compare:
    a = *left;
    b = *right;
    if (a >= 65 && a <= 90) a += 32;
    if (b >= 65 && b <= 90) b += 32;
    if (a == b) goto equal;
    result = result_eax((int)a) - result_edx((int)b);
    goto done;
equal:
    if (a == 0) goto zero_result;
    ++left;
    ++right;
    --count;
    goto check_count;
done:
    return result;
}
