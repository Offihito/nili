#include <stdio.h>
#include <stdlib.h>
static int cmp(const void *a, const void *b) { long x = *(const long *)a, y = *(const long *)b; return (x > y) - (x < y); }
int main(void) {
    long n = 2000000, x = 1;
    long *v = malloc(n * sizeof *v);
    if (!v) return 1;
    for (long i = 0; i < n; i++) { x = (x * 1103515245 + 12345) % 2147483648L; v[i] = x; }
    qsort(v, n, sizeof *v, cmp);
    long check = 0;
    for (long i = 0; i < 1000; i++) check += v[i * 1000] % 1000;
    printf("%ld %s\n", check, v[0] <= v[n - 1] ? "true" : "false");
    free(v);
    return 0;
}
