#include <stdio.h>
#include <stdlib.h>
int main(void) {
    long total = 0;
    for (int r = 0; r < 10; r++) {
        long len = 0, cap = 0, *v = NULL;
        for (long i = 0; i < 5000000; i++) {
            if (len == cap) { cap = cap ? cap * 2 : 4; long *nv = realloc(v, cap * sizeof *v); if (!nv) return 1; v = nv; }
            v[len++] = i;
        }
        total += len + v[len - 1];
        free(v);
    }
    printf("%ld\n", total);
    return 0;
}
