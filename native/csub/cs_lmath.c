/* 64-bit integers through the CallTable: q = a / b, r = a mod b, a = a * b */
#include "PicoCFunctions.h"
long long cs_lmath(long long *a, long long *b, long long *q, long long *r)
{
    long long x = *a, y = *b;
    *q = LDiv(x, y);
    *r = LMod(x, y);
    *a = LMul(x, y);
    return 0;
}
