#include <stdio.h>
#include <stdlib.h>
int main(void) {
    int n = 300;
    double *a = malloc(n * n * sizeof *a), *b = malloc(n * n * sizeof *b), *c = calloc(n * n, sizeof *c);
    if (!a || !b || !c) return 1;
    for (int i = 0; i < n * n; i++) { a[i] = (i % 7) * 0.5; b[i] = (i % 11) * 0.25; }
    for (int r = 0; r < 5; r++)
        for (int i = 0; i < n; i++)
            for (int k = 0; k < n; k++) {
                double aik = a[i * n + k];
                for (int j = 0; j < n; j++) c[i * n + j] += aik * b[k * n + j];
            }
    double t = 0;
    for (int i = 0; i < n * n; i++) t += c[i];
    printf("%.1f\n", t);
    free(a); free(b); free(c);
    return 0;
}
