/* AoC 2026 jour 4 — Perilous Pier, en C.
   Période minimale d'un code-barres avec « ? » : plus petit p tel que chaque colonne r
   (positions r, r+p, r+2p, …) n'a qu'une seule couleur connue. On teste p = 1, 2, …
   et on s'arrête à la première colonne incohérente.
   Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées en un seul code-barres. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static char buf[1 << 22];
static char all[1 << 22];

static long period(const char *s, int n) {
    for (int p = 1; p <= n; p++) {
        int ok = 1;
        for (int r = 0; r < p && ok; r++) {
            char c0 = 0;
            for (int i = r; i < n; i += p) {
                char ch = s[i];
                if (ch == '?') continue;
                if (!c0) c0 = ch;
                else if (ch != c0) { ok = 0; break; }
            }
        }
        if (ok) return p;
    }
    return 0;
}

static void solve(const char *b, size_t n, long long *p1, long long *p2) {
    long long s1 = 0; int m = 0, start = 0;
    for (size_t i = 0; i <= n; i++) {
        char ch = i < n ? b[i] : '\n';
        if (ch == '\n' || ch == '\r' || ch == ' ') {
            if (m > start) s1 += period(all + start, m - start);
            start = m;
        } else all[m++] = ch;
    }
    *p1 = s1; *p2 = period(all, m);
}

static int env_int(const char *key, int def) {
    const char *s = getenv(key);
    return (s && *s) ? atoi(s) : def;
}
static int cmp_ll(const void *a, const void *b) {
    long long x = *(const long long *)a, y = *(const long long *)b;
    return (x > y) - (x < y);
}
static void bench(const char *b, size_t n) {
    int warmup = env_int("AOC_BENCH_WARMUP", 50), N = env_int("AOC_BENCH_N", 200);
    long long p1 = 0, p2 = 0;
    for (int i = 0; i < warmup; i++) solve(b, n, &p1, &p2);
    long long f1 = p1, f2 = p2;
    long long *times = malloc((size_t)N * sizeof *times);
    if (!times) { perror("malloc"); exit(1); }
    for (int i = 0; i < N; i++) {
        struct timespec a, c;
        clock_gettime(CLOCK_MONOTONIC, &a);
        solve(b, n, &p1, &p2);
        clock_gettime(CLOCK_MONOTONIC, &c);
        times[i] = (c.tv_sec - a.tv_sec) * 1000000000LL + (c.tv_nsec - a.tv_nsec);
        if (p1 != f1 || p2 != f2) { fprintf(stderr, "réponse instable\n"); exit(1); }
    }
    qsort(times, (size_t)N, sizeof *times, cmp_ll);
    long long sum = 0;
    for (int i = 0; i < N; i++) sum += times[i];
    printf("%lld\n%lld\n", f1, f2);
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
    long long p1, p2;
    solve(buf, n, &p1, &p2);
    printf("%lld\n%lld\n", p1, p2);
    return 0;
}
