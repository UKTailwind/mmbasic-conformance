/* an MMBasic string changed in place: byte 0 is its length */
long long cs_upper(unsigned char *s)
{
    int n = s[0];
    for (int i = 1; i <= n; i++)
        if (s[i] >= 'a' && s[i] <= 'z') s[i] -= 32;
    return 0;
}
