/* constant data carried in the blob and reached wherever the blob lands */
const char text[] = "from the blob";
long long cs_rodata(unsigned char *s)
{
    int i;
    for (i = 0; text[i]; i++) s[i + 1] = (unsigned char)text[i];
    s[0] = (unsigned char)i;
    return 0;
}
