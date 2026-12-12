/* doubles through the CallTable: out = a * b + sqrt(a) */
#include "PicoCFunctions.h"
long long cs_fmath(double *a, double *b, double *out)
{
    *out = FAdd(FMul(*a, *b), Sqrt(*a));
    return 0;
}
