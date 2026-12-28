/*
 * Erdős #1052: C port of upn_box_search.py (same search tree, same pruning).
 *
 * It finds all unitary perfect numbers n whose prime-power components are all
 * <= B. The search and the reachability lemma are described in
 * upn_box_search.py; the arithmetic core of the lemma is checked in Lean in
 * ReachLemma.lean. The node count is the same as in the Python version, so the
 * outputs can be compared one-to-one.
 *
 * Build: cc -O2 -o upn_box_search upn_box_search.c
 * Run:   ./upn_box_search B          (B <= 10^15)
 * Output: one line "SOL a=<a> odd=<q1>,<q2>,..." per solution, then
 *         "NODES a=<a> <count>" per a, then "TOTAL B=<B> nodes=<n> seconds=<t>".
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

typedef uint64_t u64;
typedef unsigned __int128 u128;

static u64 mulmod(u64 a, u64 b, u64 m) { return (u64)((u128)a * b % m); }
static u64 powmod(u64 a, u64 e, u64 m) {
    u64 r = 1; a %= m;
    while (e) { if (e & 1) r = mulmod(r, a, m); a = mulmod(a, a, m); e >>= 1; }
    return r;
}
static const u64 MR_BASES[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37};
static int is_prime(u64 n) {
    if (n < 2) return 0;
    for (int i = 0; i < 12; i++) { if (n % MR_BASES[i] == 0) return n == MR_BASES[i]; }
    u64 d = n - 1; int s = 0;
    while ((d & 1) == 0) { d >>= 1; s++; }
    for (int i = 0; i < 12; i++) {          /* deterministic for n < 3.3e24 */
        u64 x = powmod(MR_BASES[i], d, n);
        if (x == 1 || x == n - 1) continue;
        int ok = 0;
        for (int j = 1; j < s; j++) { x = mulmod(x, x, n); if (x == n - 1) { ok = 1; break; } }
        if (!ok) return 0;
    }
    return 1;
}
static u64 gcd64(u64 a, u64 b) { while (b) { u64 t = a % b; a = b; b = t; } return a; }
static u64 rng = 88172645463325252ULL;
static u64 xrand(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return rng; }
static u64 pollard_brent(u64 n) {
    if ((n & 1) == 0) return 2;
    for (;;) {
        u64 y = xrand() % (n - 1) + 1, c = xrand() % (n - 1) + 1, m = 128, g = 1, r = 1, q = 1, x = 0, ys = 0;
        while (g == 1) {
            x = y;
            for (u64 i = 0; i < r; i++) y = (mulmod(y, y, n) + c) % n;
            u64 k = 0;
            while (k < r && g == 1) {
                ys = y;
                u64 lim = (m < r - k) ? m : r - k;
                for (u64 i = 0; i < lim; i++) {
                    y = (mulmod(y, y, n) + c) % n;
                    q = mulmod(q, x > y ? x - y : y - x, n);
                }
                g = gcd64(q, n);
                k += m;
            }
            r <<= 1;
        }
        if (g == n) {
            g = 1;
            while (g == 1) { ys = (mulmod(ys, ys, n) + c) % n; g = gcd64(x > ys ? x - ys : ys - x, n); }
        }
        if (g != n) return g;
    }
}

#define MAXF 16
typedef struct { int n; u64 p[MAXF]; int k[MAXF]; } fact_t;

static void add_factor(fact_t *f, u64 p, int k) {
    for (int i = 0; i < f->n; i++) if (f->p[i] == p) { f->k[i] += k; return; }
    f->p[f->n] = p; f->k[f->n] = k; f->n++;
}
static void factor_rec(u64 n, fact_t *f) {
    if (n == 1) return;
    if (is_prime(n)) { add_factor(f, n, 1); return; }
    u64 d = pollard_brent(n);
    factor_rec(d, f); factor_rec(n / d, f);
}
static void factor(u64 n, fact_t *f) {
    f->n = 0;
    static const u64 sp[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41};
    for (int i = 0; i < 13; i++) { int k = 0; while (n % sp[i] == 0) { n /= sp[i]; k++; } if (k) add_factor(f, sp[i], k); }
    factor_rec(n, f);
}

/* direct-mapped cache of factorizations of q+1 (collisions just recompute) */
#define CBITS 19
typedef struct { u64 key; fact_t f; } centry;
static centry *cache;
static const fact_t *factor_cached(u64 m) {
    u64 h = (m * 0x9E3779B97F4A7C15ULL) >> (64 - CBITS);
    centry *e = &cache[h];
    if (e->key != m) { e->key = m; factor(m, &e->f); }
    return &e->f;
}

/* search state: primes with their demand and fixed exponent (0 = pending) */
#define MAXP 256
static int np;
static u64 P[MAXP];
static int D[MAXP], E[MAXP];
static u64 B;
static int budget, cur_a;
static u64 nodes;
static int find(u64 p) { for (int i = 0; i < np; i++) if (P[i] == p) return i; return -1; }

static int pow_le(u64 r, int d, u64 bound) {   /* r^d <= bound ? */
    u64 x = 1;
    for (int i = 0; i < d; i++) { if (x > bound / r) return 0; x *= r; }
    return 1;
}

static void print_solution(void) {
    printf("SOL a=%d odd=", cur_a);
    /* components p^e, sorted by p */
    int idx[MAXP], m = 0;
    for (int i = 0; i < np; i++) if (D[i] > 0) idx[m++] = i;
    for (int i = 1; i < m; i++) { int t = idx[i], j = i; while (j > 0 && P[idx[j - 1]] > P[t]) { idx[j] = idx[j - 1]; j--; } idx[j] = t; }
    for (int i = 0; i < m; i++) {
        u64 q = 1; for (int j = 0; j < E[idx[i]]; j++) q *= P[idx[i]];
        printf(i ? ",%llu" : "%llu", (unsigned long long)q);
    }
    printf("\n"); fflush(stdout);
}

static void dfs(int v2used) {
    nodes++;
    int npend = 0, ri = -1;
    for (int i = 0; i < np; i++)
        if (D[i] > 0 && E[i] == 0) { npend++; if (ri < 0 || P[i] > P[ri]) ri = i; }
    if (v2used + npend > budget) return;
    if (npend == 0) {
        if (v2used == budget) {
            int ok = 1;
            for (int i = 0; i < np; i++) if (E[i] > 0 && D[i] != E[i]) ok = 0;
            if (ok) print_solution();
        }
        return;
    }
    u64 r = P[ri];
    int e = D[ri] > 1 ? D[ri] : 1;
    u64 q = 1;
    for (int j = 0; j < e; j++) q *= r;        /* r^e <= B was checked when the demand was added */
    while (q <= B) {
        const fact_t *fc = factor_cached(q + 1);
        fact_t f = *fc;                          /* copy: the cache slot may be reused below */
        int v2 = 0, ok = 1;
        int added_idx[MAXF], added_k[MAXF], na = 0, np_before = np;
        for (int i = 0; i < f.n; i++) {
            if (f.p[i] == 2) { v2 = f.k[i]; continue; }
            int j = find(f.p[i]);
            if (j < 0) { j = np++; P[j] = f.p[i]; D[j] = 0; E[j] = 0; }
            D[j] += f.k[i];
            added_idx[na] = j; added_k[na] = f.k[i]; na++;
        }
        E[ri] = e;
        for (int t = 0; t < na; t++) {
            int j = added_idx[t];
            if (E[j] > 0) { if (D[j] > E[j]) ok = 0; }
            else if (!pow_le(P[j], D[j], B)) ok = 0;
        }
        if (D[ri] > e) ok = 0;
        if (ok) dfs(v2used + v2);
        E[ri] = 0;
        for (int t = 0; t < na; t++) D[added_idx[t]] -= added_k[t];
        np = np_before;                          /* new primes were appended at the end */
        e++;
        if (q > B / r) break;
        q *= r;
    }
}

int main(int argc, char **argv) {
    if (argc != 2) { fprintf(stderr, "usage: %s B\n", argv[0]); return 2; }
    B = strtoull(argv[1], NULL, 10);
    if (B < 2 || B > 1000000000000000ULL) { fprintf(stderr, "B out of range\n"); return 2; }
    cache = calloc((size_t)1 << CBITS, sizeof(centry));
    if (!cache) return 1;
    clock_t t0 = clock();
    u64 total = 0;
    static u64 per_a[70];
    int amax = 0;
    for (int a = 1; a < 63 && ((u64)1 << a) <= B; a++) {
        cur_a = a; budget = a + 1; np = 0; nodes = 0;
        fact_t f; factor(((u64)1 << a) + 1, &f);
        for (int i = 0; i < f.n; i++) { P[np] = f.p[i]; D[np] = f.k[i]; E[np] = 0; np++; }
        dfs(0);
        per_a[a] = nodes; total += nodes; amax = a;
    }
    for (int a = 1; a <= amax; a++) printf("NODES a=%d %llu\n", a, (unsigned long long)per_a[a]);
    printf("TOTAL B=%llu nodes=%llu seconds=%.1f\n", (unsigned long long)B, (unsigned long long)total,
           (double)(clock() - t0) / CLOCKS_PER_SEC);
    return 0;
}
