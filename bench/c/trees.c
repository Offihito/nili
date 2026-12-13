#include <stdio.h>
#include <stdlib.h>
typedef struct Node { struct Node *l, *r; } Node;
static Node *make(int d) {
    Node *n = malloc(sizeof *n);
    if (!n) exit(1);
    if (d == 0) { n->l = n->r = NULL; return n; }
    n->l = make(d - 1); n->r = make(d - 1);
    return n;
}
static long check(Node *n) { return n->l ? 1 + check(n->l) + check(n->r) : 1; }
static void drop(Node *n) { if (n->l) { drop(n->l); drop(n->r); } free(n); }
int main(void) {
    int max = 18;
    Node *ll = make(max);
    long total = 0;
    for (int d = 4; d <= max; d += 2) {
        long it = 1L << (max - d + 4);
        for (long i = 0; i < it; i++) { Node *t = make(d); total += check(t); drop(t); }
    }
    printf("%ld %ld\n", total, check(ll));
    drop(ll);
    return 0;
}
