#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) {
    long total = 0;
    for (int r = 0; r < 5; r++) {
        size_t len = 0, cap = 16;
        char *s = malloc(cap);
        if (!s) return 1;
        char buf[32];
        for (long i = 0; i < 1000000; i++) {
            int k = snprintf(buf, sizeof buf, "%ld,", i);
            if (len + k > cap) { while (len + k > cap) cap *= 2; char *ns = realloc(s, cap); if (!ns) return 1; s = ns; }
            memcpy(s + len, buf, k);
            len += k;
        }
        total += len;
        free(s);
    }
    printf("%ld\n", total);
    return 0;
}
