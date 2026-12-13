#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
/* open addressing, linear probing, power of two */
typedef struct { long key, val; char used; } Slot;
static Slot *t; static size_t cap, count;
static size_t hash(long k) { uint64_t x = (uint64_t)k; x ^= x >> 33; x *= 0xff51afd7ed558ccdULL; x ^= x >> 33; return x; }
static void put(long k, long v);
static void grow(void) {
    Slot *old = t; size_t oc = cap;
    cap = cap ? cap * 2 : 16; t = calloc(cap, sizeof *t); count = 0;
    if (!t) exit(1);
    for (size_t i = 0; i < oc; i++) if (old[i].used) put(old[i].key, old[i].val);
    free(old);
}
static void put(long k, long v) {
    if ((count + 1) * 4 > cap * 3) grow();
    size_t i = hash(k) & (cap - 1);
    while (t[i].used && t[i].key != k) i = (i + 1) & (cap - 1);
    if (!t[i].used) { t[i].used = 1; t[i].key = k; count++; }
    t[i].val = v;
}
static Slot *find(long k) {
    size_t i = hash(k) & (cap - 1);
    while (t[i].used) { if (t[i].key == k) return &t[i]; i = (i + 1) & (cap - 1); }
    return NULL;
}
int main(void) {
    long n = 2000000, x = 1;
    for (long i = 0; i < n; i++) { x = (x * 1103515245 + 12345) % 2147483648L; put(x, i); }
    long found = 0; x = 1;
    for (long i = 0; i < n; i++) { x = (x * 1103515245 + 12345) % 2147483648L; Slot *s = find(x); if (s) found += s->val & 1; }
    printf("%zu %ld\n", count, found);
    free(t);
    return 0;
}
