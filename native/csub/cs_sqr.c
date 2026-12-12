/* an integer squared: no firmware call */
long long cs_sqr(long long *a)
{
    int v = (int)(*a);
    *a = (long long)(v * v);
    return 0;
}
