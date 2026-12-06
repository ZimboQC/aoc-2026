/* Jour 6 — Obscured Airfield, en C (port de best.py).
   Usage : solve FICHIER [ex]   (un 2e argument = paramètres de l'exemple pour la partie 2)
   Grille dépliée une seule fois depuis un coin : rangée 0 le long du bord, puis chaque case
   (r,j) = l'unique voisin de (r-1,j) qui n'est ni (r-2,j) ni (r-1,j±1).
   Partie 1 : case (k/2,k/2). Partie 2 : 8 matrices orthogonales, translation par la lumière 1.
   AOC_BENCH=1 : calcul seul (lecture des lignes comprise), réchauffé, médiane sur stderr. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define MAXID 65536
#define MAXN  65536
static int adj[MAXID][4];
static unsigned char deg[MAXID], present[MAXID];
static int nodes, minid, maxid;
static int grid[MAXN];
static int px[MAXID], py[MAXID];
static char buf[1 << 22];

static const int M[8][4] = {{1,0,0,1},{0,-1,1,0},{-1,0,0,-1},{0,1,-1,0},
                            {1,0,0,-1},{-1,0,0,1},{0,1,1,0},{0,-1,-1,0}};

static void die(const char *m) { fprintf(stderr, "%s\n", m); exit(1); }

static void add(int u, int v) {
    for (int i = 0; i < deg[u]; i++) if (adj[u][i] == v) return;
    if (deg[u] == 4 || deg[v] == 4) die("degré > 4");
    adj[u][deg[u]++] = v; adj[v][deg[v]++] = u;
}

static void touch(int u) {
    if (u <= 0 || u >= MAXID) die("ID hors bornes");
    if (!present[u]) { present[u] = 1; nodes++; if (u > maxid) maxid = u; if (u < minid) minid = u; }
}

static void parse(const char *s, size_t n) {
    memset(deg, 0, sizeof deg); memset(present, 0, sizeof present);
    nodes = 0; maxid = 0; minid = MAXID;
    size_t i = 0;
    while (i < n) {
        while (i < n && (s[i] < '0' || s[i] > '9')) i++;
        if (i >= n) break;
        int a = 0; while (i < n && s[i] >= '0' && s[i] <= '9') a = a * 10 + (s[i++] - '0');
        touch(a);
        if (i >= n || s[i] != '-') die("tiret attendu");
        i++;
        for (;;) {
            int b = 0; while (i < n && s[i] >= '0' && s[i] <= '9') b = b * 10 + (s[i++] - '0');
            touch(b); add(a, b);
            if (i < n && s[i] == ',') { i++; continue; }
            break;
        }
    }
}

static int solve(const char *s, size_t n, int ex, int *p1, int *ox, int *oy) {
    parse(s, n);
    int k = 0; while ((k + 1) * (k + 1) <= nodes) k++;
    if (k * k != nodes || k < 2) die("pas un carré");
    int c = -1;
    for (int u = minid; u <= maxid; u++) if (present[u] && deg[u] == 2) { c = u; break; }
    if (c < 0) die("pas de coin");
    grid[0] = c; grid[1] = adj[c][0];
    for (int j = 2; j < k; j++) {
        int prev = grid[j - 2], cur = grid[j - 1], nx = -1, cnt = 0;
        for (int t = 0; t < deg[cur]; t++) { int v = adj[cur][t]; if (v != prev && deg[v] < 4) { nx = v; cnt++; } }
        if (cnt != 1) die("bord ambigu");
        grid[j] = nx;
    }
    for (int r = 1; r < k; r++)
        for (int j = 0; j < k; j++) {
            int up = grid[(r - 1) * k + j];
            int b1 = j ? grid[(r - 1) * k + j - 1] : -1;
            int b2 = j + 1 < k ? grid[(r - 1) * k + j + 1] : -1;
            int b3 = r >= 2 ? grid[(r - 2) * k + j] : -1;
            int nx = -1, cnt = 0;
            for (int t = 0; t < deg[up]; t++) { int v = adj[up][t]; if (v != b1 && v != b2 && v != b3) { nx = v; cnt++; } }
            if (cnt != 1) die("case ambiguë");
            grid[r * k + j] = nx;
        }
    if (k % 2 == 0) die("côté pair");
    *p1 = grid[(k / 2) * k + k / 2];
    for (int r = 0; r < k; r++) for (int j = 0; j < k; j++) { px[grid[r * k + j]] = j; py[grid[r * k + j]] = r; }
    static const int TO[3][2] = {{47,30},{29,59},{56,35}}, TE[3][2] = {{11,20},{10,22},{12,20}};
    const int (*T)[2] = ex ? TE : TO; int target = ex ? 7 : 2026;
    if (!present[1] || !present[2] || !present[3] || target >= MAXID || !present[target]) die("lumière manquante");
    int found = 0;
    for (int m = 0; m < 8; m++) {
        int a = M[m][0], b = M[m][1], cc = M[m][2], d = M[m][3];
        int tx = T[0][0] - (a * px[1] + b * py[1]), ty = T[0][1] - (cc * px[1] + d * py[1]);
        int ok = 1;
        for (int i = 2; i <= 3; i++)
            if (a * px[i] + b * py[i] + tx != T[i - 1][0] || cc * px[i] + d * py[i] + ty != T[i - 1][1]) ok = 0;
        if (ok) {
            int x = a * px[target] + b * py[target] + tx, y = cc * px[target] + d * py[target] + ty;
            if (found && (x != *ox || y != *oy)) die("orientation non unique");
            *ox = x; *oy = y; found = 1;
        }
    }
    if (!found) die("aucune orientation");
    return 0;
}

static int cmpll(const void *a, const void *b) {
    long long x = *(const long long *)a, y = *(const long long *)b; return (x > y) - (x < y);
}

int main(int argc, char **argv) {
    FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb");
    if (!f) { perror("fopen"); return 1; }
    size_t n = fread(buf, 1, sizeof buf - 1, f); fclose(f);
    int ex = argc > 2, p1 = 0, x = 0, y = 0;
    if (getenv("AOC_BENCH")) {
        int warm = getenv("AOC_BENCH_WARMUP") ? atoi(getenv("AOC_BENCH_WARMUP")) : 200;
        int N = getenv("AOC_BENCH_N") ? atoi(getenv("AOC_BENCH_N")) : 500;
        for (int i = 0; i < warm; i++) solve(buf, n, ex, &p1, &x, &y);
        int f1 = p1, fx = x, fy = y;
        long long *t = malloc(sizeof(long long) * N);
        for (int i = 0; i < N; i++) {
            struct timespec a, b; clock_gettime(CLOCK_MONOTONIC, &a);
            solve(buf, n, ex, &p1, &x, &y);
            clock_gettime(CLOCK_MONOTONIC, &b);
            t[i] = (b.tv_sec - a.tv_sec) * 1000000000LL + (b.tv_nsec - a.tv_nsec);
            if (p1 != f1 || x != fx || y != fy) die("réponse instable");
        }
        qsort(t, N, sizeof *t, cmpll);
        long long s = 0; for (int i = 0; i < N; i++) s += t[i];
        printf("%d\n%d,%d\n", p1, x, y);
        fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n",
                t[N / 2], t[0], t[N - 1], s / N, N, warm);
        return 0;
    }
    solve(buf, n, ex, &p1, &x, &y);
    printf("%d\n%d,%d\n", p1, x, y);
    return 0;
}
