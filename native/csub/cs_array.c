/* an array: the sum of its first n elements put in total */
long long cs_array(long long *a, long long *n, long long *total)
{
    int i, t = 0;
    for (i = 0; i < (int)*n; i++) t += (int)a[i];
    *total = (long long)t;
    return 0;
}
