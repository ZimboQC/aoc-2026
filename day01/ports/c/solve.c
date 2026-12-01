/* AoC 2026 jour 1 — Dusty Shed, en C. Tableau indexé par ID, une seule lecture. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MAXID 100000
static unsigned cnt[MAXID];
static char buf[1 << 22];
static int hi = 0; /* plus grand ID vu : borne les balayages */

/* Choisit 3 IDs : le plus fréquent (most=1) ou le plus rare (most=0), parmi les IDs présents. */
static long long pick3(int most) {
    int used[3] = {-1, -1, -1};
    long long prod = 1;
    for (int k = 0; k < 3; k++) {
        int best = -1;
        for (int id = 0; id <= hi; id++) {
            if (!cnt[id] || id == used[0] || id == used[1]) continue;
            if (best < 0 || (most ? cnt[id] > cnt[best] : cnt[id] < cnt[best])) best = id;
        }
        used[k] = best;
        prod *= best;
    }
    return prod;
}


static void reset_and_solve(const char *buf, size_t n, long long *p1, long long *p2) {
    /* On ne remet à zéro que 0..hi (ou tout le tableau au premier appel). */
    static int span = MAXID;
    memset(cnt, 0, (size_t)span * sizeof *cnt);
    hi = 0;
    int v = 0, in = 0;
    for (size_t i = 0; i < n; i++) {
        char ch = buf[i];
        if (ch >= '0' && ch <= '9') { v = v * 10 + (ch - '0'); in = 1; }
        else if (in) { cnt[v]++; if (v > hi) hi = v; v = 0; in = 0; }
    }
    if (in) { cnt[v]++; if (v > hi) hi = v; }
    span = hi + 1;
    *p1 = pick3(1);
    *p2 = pick3(0);
}

static int env_int(const char *key, int def) {
    const char *s = getenv(key);
    return (s && *s) ? atoi(s) : def;
}

static int cmp_ll(const void *a, const void *b) {
    long long x = *(const long long *)a, y = *(const long long *)b;
    return (x > y) - (x < y);
}

static void bench(const char *buf, size_t n) {
    int warmup = env_int("AOC_BENCH_WARMUP", 5000);
    int N = env_int("AOC_BENCH_N", 5000);
    long long p1 = 0, p2 = 0, first1 = 0, first2 = 0;
    for (int i = 0; i < warmup; i++) reset_and_solve(buf, n, &p1, &p2);
    first1 = p1; first2 = p2;
    long long *times = malloc((size_t)N * sizeof *times);
    if (!times) { perror("malloc"); exit(1); }
    for (int i = 0; i < N; i++) {
        struct timespec a, b;
        clock_gettime(CLOCK_MONOTONIC, &a);
        reset_and_solve(buf, n, &p1, &p2);
        clock_gettime(CLOCK_MONOTONIC, &b);
        times[i] = (b.tv_sec - a.tv_sec) * 1000000000LL + (b.tv_nsec - a.tv_nsec);
        if (p1 != first1 || p2 != first2) { fprintf(stderr, "réponse instable\n"); exit(1); }
    }
    qsort(times, (size_t)N, sizeof *times, cmp_ll);
    long long sum = 0;
    for (int i = 0; i < N; i++) sum += times[i];
    printf("%lld\n%lld\n", first1, first2);
    fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n",
            times[N / 2], times[0], times[N - 1], sum / N, N, warmup);
    free(times);
}

int main(int argc, char **argv) {
    FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb");
    if (!f) { perror("fopen"); return 1; }
    size_t n = fread(buf, 1, sizeof buf, f);
    fclose(f);
    if (getenv("AOC_BENCH")) { bench(buf, n); return 0; }
    int v = 0, in = 0;
    for (size_t i = 0; i < n; i++) {
        char ch = buf[i];
        if (ch >= '0' && ch <= '9') { v = v * 10 + (ch - '0'); in = 1; }
        else if (in) { cnt[v]++; if (v > hi) hi = v; v = 0; in = 0; }
    }
    if (in) { cnt[v]++; if (v > hi) hi = v; }
    printf("%lld\n%lld\n", pick3(1), pick3(0));
    return 0;
}
