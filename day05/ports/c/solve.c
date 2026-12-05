/* AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en C.
   Chaque bouton est une fonction valeur → valeur, calculée chiffre par chiffre en entier :
   [A] ajout de chiffres, [*A], [/A], [A->B] (A et B : un chiffre), [oct], [bksp].
   Partie 1 : valeurs distinctes en ≤ 3 pressions (BFS par couches, sans plafond).
   Partie 2 : BFS sur 0..9999 ; un bouton qui dépasserait 9999 ne fait rien. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum { APP, MUL, DIV, REP, OCT, BKSP };
typedef struct { int kind; long long a, b; } Btn;
static Btn bt[64];
static int nb;
static char buf[1 << 16];

static void parse(const char *s, size_t n) {
    nb = 0;
    for (size_t i = 0; i < n; i++) {
        if (s[i] != '[') continue;
        size_t j = i + 1;
        while (j < n && s[j] != ']') j++;
        const char *t = s + i + 1; size_t L = j - i - 1;
        Btn b = {0, 0, 0};
        if (L == 3 && !memcmp(t, "oct", 3)) b.kind = OCT;
        else if (L == 4 && !memcmp(t, "bksp", 4)) b.kind = BKSP;
        else if (t[0] == '*') { b.kind = MUL; b.a = atoll(t + 1); }
        else if (t[0] == '/') { b.kind = DIV; b.a = atoll(t + 1); }
        else if (L == 4 && t[1] == '-' && t[2] == '>') { b.kind = REP; b.a = t[0] - '0'; b.b = t[3] - '0'; }
        else {
            b.kind = APP; b.a = 0; b.b = 1;
            for (size_t k = 0; k < L; k++) {
                if (t[k] < '0' || t[k] > '9') { fprintf(stderr, "bouton inattendu\n"); exit(1); }
                b.a = b.a * 10 + (t[k] - '0'); b.b *= 10;
            }
        }
        bt[nb++] = b; i = j;
    }
}

static long long press(long long v, const Btn *b) {
    long long r = 0, place = 1;
    switch (b->kind) {
    case APP: return v == 0 ? b->a : v * b->b + b->a;
    case MUL: return v * b->a;
    case DIV: return v / b->a;
    case BKSP: return v / 10;
    case OCT: do { r += (v % 8) * place; place *= 10; v /= 8; } while (v); return r;
    default:  do { long long d = v % 10; if (d == b->a) d = b->b; r += d * place; place *= 10; v /= 10; } while (v); return r;
    }
}

static long long seen1[1 << 16];
static unsigned char seen2[10000];
static int q[10000];

static void solve(const char *s, size_t n, long long *p1, long long *p2) {
    parse(s, n);
    /* partie 1 : seen1[0..m) = valeurs vues ; la couche courante = [lo, hi) */
    int m = 1, lo = 0; seen1[0] = 0;
    for (int k = 0; k < 3; k++) {
        int hi = m;
        for (int i = lo; i < hi; i++)
            for (int j = 0; j < nb; j++) {
                long long w = press(seen1[i], &bt[j]); int f = 0;
                for (int t = 0; t < m; t++) if (seen1[t] == w) { f = 1; break; }
                if (!f) seen1[m++] = w;
            }
        lo = hi;
    }
    long long s1 = 0; for (int i = 0; i < m; i++) s1 += seen1[i];
    /* partie 2 */
    memset(seen2, 0, sizeof seen2);
    int qh = 0, qt = 0; q[qt++] = 0; seen2[0] = 1; long long s2 = 0;
    while (qh < qt) {
        int v = q[qh++]; s2 += v;
        for (int j = 0; j < nb; j++) {
            long long w = press(v, &bt[j]);
            if (w <= 9999 && !seen2[w]) { seen2[w] = 1; q[qt++] = (int)w; }
        }
    }
    *p1 = s1; *p2 = s2;
}

static int env_int(const char *key, int def) { const char *s = getenv(key); return (s && *s) ? atoi(s) : def; }
static int cmp_ll(const void *a, const void *b) { long long x = *(const long long *)a, y = *(const long long *)b; return (x > y) - (x < y); }
static void bench(const char *b, size_t n) {
    int warmup = env_int("AOC_BENCH_WARMUP", 50), N = env_int("AOC_BENCH_N", 200);
    long long p1 = 0, p2 = 0;
    for (int i = 0; i < warmup; i++) solve(b, n, &p1, &p2);
    long long f1 = p1, f2 = p2, *times = malloc((size_t)N * sizeof *times);
    for (int i = 0; i < N; i++) {
        struct timespec a, c;
        clock_gettime(CLOCK_MONOTONIC, &a);
        solve(b, n, &p1, &p2);
        clock_gettime(CLOCK_MONOTONIC, &c);
        times[i] = (c.tv_sec - a.tv_sec) * 1000000000LL + (c.tv_nsec - a.tv_nsec);
        if (p1 != f1 || p2 != f2) { fprintf(stderr, "réponse instable\n"); exit(1); }
    }
    qsort(times, (size_t)N, sizeof *times, cmp_ll);
    long long sum = 0; for (int i = 0; i < N; i++) sum += times[i];
    printf("%lld\n%lld\n", f1, f2);
    fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n",
            times[N / 2], times[0], times[N - 1], sum / N, N, warmup);
    free(times);
}

int main(int argc, char **argv) {
    FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb");
    if (!f) { perror("fopen"); return 1; }
    size_t n = fread(buf, 1, sizeof buf, f); fclose(f);
    if (getenv("AOC_BENCH")) { bench(buf, n); return 0; }
    long long p1, p2; solve(buf, n, &p1, &p2);
    printf("%lld\n%lld\n", p1, p2);
    return 0;
}
