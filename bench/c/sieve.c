#include <stdio.h>
#include <stdlib.h>
int main(void) {
    long n = 20000000;
    char *c = calloc(n + 1, 1);
    if (!c) return 1;
    long count = 0;
    for (long i = 2; i <= n; i++)
        if (!c[i]) { count++; for (long j = i * i; j <= n; j += i) c[j] = 1; }
    printf("%ld\n", count);
    free(c);
    return 0;
}
