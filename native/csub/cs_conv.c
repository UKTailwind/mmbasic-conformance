/* conversions through the CallTable: f = i as a double; i = f * f rounded */
#include "PicoCFunctions.h"
long long cs_conv(long long *i, double *f)
{
    *f = IntToFloat(*i);
    *i = FloatToInt(FMul(FAdd(*f, *f), FDiv(*f, IntToFloat(4))));
    return 0;
}
