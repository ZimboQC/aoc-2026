/* AoC 2026 jour 3 — Foggy Forest, en C.
   Arbres listés en ordre de lecture. Pour chaque paire (p, q) avec q plus bas et pas plus à gauche,
   v = q − p = (a, b), a > 0, b ≥ 0, est le vecteur d'arête « canonique » d'au plus un carré :
   coins p, q, q + rot(v), p + rot(v), avec rot(a, b) = (−b, a). Chaque carré est vu une seule fois.
   Partie 1 = ceux avec b = 0 (alignés sur la grille) ; partie 2 = tous. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static char buf[1 << 22];
static unsigned char *grid;
static int *tr, *tc;
static int H, W, NT;

static void parse(const char *b, size_t n) {
    H = W = 0; int w = 0;
    for (size_t i = 0; i < n; i++) {
        if (b[i] == '\n') { if (w) { if (w > W) W = w; H++; } w = 0; }
        else if (b[i] != '\r') w++;
    }
    if (w) { if (w > W) W = w; H++; }
    grid = calloc((size_t)H * W + 1, 1);
    tr = malloc(sizeof(int) * ((size_t)H * W + 1)); tc = malloc(sizeof(int) * ((size_t)H * W + 1));
    int r = 0, c = 0; NT = 0;
    for (size_t i = 0; i < n; i++) {
        char ch = b[i];
        if (ch == '\n') { if (c) r++; c = 0; continue; }
        if (ch == '\r') continue;
        if (ch == '#') { grid[r * W + c] = 1; tr[NT] = r; tc[NT] = c; NT++; }
        c++;
    }
}

static int tree(int r, int c) { return r >= 0 && r < H && c >= 0 && c < W && grid[r * W + c]; }

static void solve(long long *p1, long long *p2) {
    long long n1 = 0, n2 = 0;
    for (int x = 0; x < NT; x++) {
        int pr = tr[x], pc = tc[x];
        for (int y = x + 1; y < NT; y++) {
            int a = tr[y] - pr, b = tc[y] - pc;
            if (a <= 0 || b < 0) continue;
            if (tree(tr[y] - b, tc[y] + a) && tree(pr - b, pc + a)) { n2++; if (b == 0) n1++; }
        }
    }
    *p1 = n1; *p2 = n2;
}

static int env_int(const char *key, int def) {
    const char *s = getenv(key);
    return (s && *s) ? atoi(s) : def;
}
static int cmp_ll(const void *a, const void *b) {
    long long x = *(const long long *)a, y = *(const long long *)b;
    return (x > y) - (x < y);
}
static void run_once(const char *b, size_t n, long long *p1, long long *p2) {
    parse(b, n); solve(p1, p2); free(grid); free(tr); free(tc);
}
static void bench(const char *b, size_t n) {
    int warmup = env_int("AOC_BENCH_WARMUP", 50), N = env_int("AOC_BENCH_N", 200);
    long long p1 = 0, p2 = 0;
    for (int i = 0; i < warmup; i++) run_once(b, n, &p1, &p2);
    long long f1 = p1, f2 = p2;
    long long *times = malloc((size_t)N * sizeof *times);
    if (!times) { perror("malloc"); exit(1); }
    for (int i = 0; i < N; i++) {
        struct timespec a, c;
        clock_gettime(CLOCK_MONOTONIC, &a);
        run_once(b, n, &p1, &p2);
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
    run_once(buf, n, &p1, &p2);
    printf("%lld\n%lld\n", p1, p2);
    return 0;
}
