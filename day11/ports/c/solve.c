/* Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
   Partie 2 : remontée du programme, ensemble des entrées possibles = union d'intervalles fermés triés. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>

#define NEG (-(1LL << 60))
#define POS (1LL << 60)

typedef struct { int kind; long long x; char cop; long long y; } Ins; /* kind '+' ou '-', cop 0 si aucune condition */
typedef struct { long long lo, hi; } Iv;

static Ins prog[4096]; static int np;
static Iv *A, *B, *T; static int cap;

static void parse(const char *t) {
    np = 0;
    while (*t) {
        const char *e = strchr(t, '\n'); if (!e) e = t + strlen(t);
        if (e > t) {
            char line[256]; int n = (int)(e - t); if (n > 255) n = 255;
            memcpy(line, t, n); line[n] = 0;
            Ins in = {0, 0, 0, 0};
            char *ifp = strstr(line, " if acc ");
            if (ifp) { in.cop = ifp[8]; in.y = atoll(ifp + 10); *ifp = 0; }
            char *rhs = strchr(line, '=') + 1; while (*rhs == ' ') rhs++;
            if (!strncmp(rhs, "acc +", 5)) { in.kind = '+'; in.x = atoll(rhs + 5); }
            else { in.kind = '-'; in.x = atoll(rhs); }
            prog[np++] = in;
        }
        if (!*e) break;
        t = e + 1;
    }
}

static long long part1(void) {
    long long acc = 2026;
    for (int i = 0; i < np; i++) {
        Ins *in = &prog[i];
        if (in->cop == '<' && !(acc < in->y)) continue;
        if (in->cop == '>' && !(acc > in->y)) continue;
        acc = in->kind == '+' ? acc + in->x : in->x - acc;
    }
    return acc;
}

static int cmp_iv(const void *a, const void *b) {
    long long x = ((const Iv *)a)->lo, y = ((const Iv *)b)->lo;
    return x < y ? -1 : x > y ? 1 : 0;
}

static int norm(Iv *src, int n, Iv *dst) {
    int m = 0;
    for (int i = 0; i < n; i++) if (src[i].lo <= src[i].hi) src[m++] = src[i];
    qsort(src, m, sizeof(Iv), cmp_iv);
    int k = 0;
    for (int i = 0; i < m; i++) {
        if (k > 0 && src[i].lo <= dst[k - 1].hi + 1) { if (src[i].hi > dst[k - 1].hi) dst[k - 1].hi = src[i].hi; }
        else dst[k++] = src[i];
    }
    return k;
}

static long long part2(void) {
    int n = 1; A[0].lo = A[0].hi = 2026;
    for (int i = np - 1; i >= 0; i--) {
        Ins *in = &prog[i];
        int m = 0;
        long long tlo, thi, slo, shi;
        if (in->cop == '<') { tlo = NEG; thi = in->y - 1; slo = in->y; shi = POS; }
        else { tlo = in->y + 1; thi = POS; slo = NEG; shi = in->y; }
        for (int j = 0; j < n; j++) {
            long long a = A[j].lo, b = A[j].hi, pa, pb;
            if (in->kind == '+') { pa = a - in->x; pb = b - in->x; }
            else { pa = in->x - b; pb = in->x - a; }
            if (in->cop) { if (pa < tlo) pa = tlo; if (pb > thi) pb = thi; }
            if (pa <= pb) { T[m].lo = pa; T[m].hi = pb; m++; }
        }
        if (in->cop) {
            for (int j = 0; j < n; j++) {
                long long a = A[j].lo, b = A[j].hi;
                if (a < slo) a = slo; if (b > shi) b = shi;
                if (a <= b) { T[m].lo = a; T[m].hi = b; m++; }
            }
        }
        n = norm(T, m, B);
        Iv *tmp = A; A = B; B = tmp;
        if (n * 2 + 4 > cap) { fprintf(stderr, "capacite\n"); exit(1); }
    }
    long long tot = 0;
    for (int j = 0; j < n; j++) {
        if (A[j].lo <= NEG || A[j].hi >= POS) { fprintf(stderr, "preimage infinie\n"); exit(1); }
        tot += A[j].hi - A[j].lo + 1;
    }
    return tot;
}

static char *slurp(const char *path) {
    FILE *f = fopen(path, "rb"); if (!f) { perror(path); exit(1); }
    fseek(f, 0, SEEK_END); long sz = ftell(f); fseek(f, 0, SEEK_SET);
    char *buf = malloc(sz + 1); if (fread(buf, 1, sz, f) != (size_t)sz) exit(1); buf[sz] = 0; fclose(f);
    return buf;
}

static long long now_ns(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1000000000LL + ts.tv_nsec; }
static int cmp_ll(const void *a, const void *b) { long long x = *(const long long *)a, y = *(const long long *)b; return x < y ? -1 : x > y ? 1 : 0; }

int main(int argc, char **argv) {
    char *text = slurp(argc > 1 ? argv[1] : "input.txt");
    cap = 1 << 21;
    A = malloc(sizeof(Iv) * cap); B = malloc(sizeof(Iv) * cap); T = malloc(sizeof(Iv) * cap);
    parse(text);
    long long p1 = part1(), p2 = part2();
    const char *bench = getenv("AOC_BENCH");
    if (bench) {
        int warm, it; sscanf(bench, "%d,%d", &warm, &it);
        for (int i = 0; i < warm; i++) { parse(text); if (part1() != p1 || part2() != p2) return 1; }
        long long *ts = malloc(sizeof(long long) * it), sum = 0;
        for (int i = 0; i < it; i++) {
            long long t0 = now_ns(); parse(text); long long a = part1(), b = part2(); ts[i] = now_ns() - t0;
            if (a != p1 || b != p2) return 1; sum += ts[i];
        }
        qsort(ts, it, sizeof(long long), cmp_ll);
        long long med = it % 2 ? ts[it / 2] : (ts[it / 2 - 1] + ts[it / 2]) / 2;
        fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n", med, ts[0], ts[it - 1], sum / it, it, warm);
    }
    printf("%lld\n%lld\n", p1, p2);
    return 0;
}
