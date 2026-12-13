#include <stdio.h>
#include <stdlib.h>
int main(void) {
    long n = 10000000;
    long *v = malloc(n * sizeof *v);
    if (!v) return 1;
    for (long i = 0; i < n; i++) v[i] = i % 1000;
    long total = 0;
    for (int r = 0; r < 20; r++)
        for (long i = 0; i < n; i++) total += v[i];
    printf("%ld\n", total);
    free(v);
    return 0;
}
