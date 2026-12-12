/* the firmware's sine and atan2: s = sin(a), t = atan2(a, b) */
#include "PicoCFunctions.h"
long long cs_trig(double *a, double *b, double *s, double *t)
{
    *s = Sine(*a);
    *t = Atan2(*a, *b);
    return 0;
}
