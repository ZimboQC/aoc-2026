/* Jour 10 — Icy Expanse, port C (même algorithme que best.py, sans le dédoublonnage des robots).
 * P1 : distances BFS robot → abris, affectation de coût minimal par masques.
 * P2 : A* sur l'état joint (base mixte, entier 64 bits), h = max(distances seules, tables de paires
 *      exactes quand |Ca|×|Cb| ≤ 1000), file par seaux de f (LIFO), table de hachage ouverte.
 * Usage : ./solve input.txt   → deux lignes : partie 1, partie 2. AOC_BENCH=1 : calcul seul. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
typedef long long i64;
typedef unsigned long long u64;
#define MAXROB 16
#define MAXCELL 4096
#define MAXGRID 65536
#define PAIRMAX 1000
#define HBITS 20
#define HCAP (1 << HBITS)
#define NB 16384
#define NODES (1 << 21)

static int nrob, W, H;
static char grid[MAXGRID];
static int sz[MAXROB], T[MAXROB][4][MAXCELL], cellabs[MAXROB][MAXCELL], isg[MAXROB][MAXCELL];
static int dsh[MAXROB][MAXCELL], cmap[MAXGRID];
static int npair, pa[MAXROB * MAXROB], pb[MAXROB * MAXROB];
static int ptab[MAXROB * MAXROB / 2][PAIRMAX];
static u64 hkey[HCAP]; static int hval[HCAP];
static int head[NB]; static u64 nst[NODES]; static int ng[NODES], nnext[NODES], nnodes;
static i64 mult[MAXROB];

static void bfs(int r, const int *src, int ns, int *D) {
  static int q[MAXCELL];
  for (int i = 0; i < sz[r]; i++) D[i] = -1;
  int qh = 0, qt = 0;
  for (int k = 0; k < ns; k++) { D[src[k]] = 0; q[qt++] = src[k]; }
  while (qh < qt) { int x = q[qh++]; for (int d = 0; d < 4; d++) { int y = T[r][d][x]; if (D[y] < 0) { D[y] = D[x] + 1; q[qt++] = y; } } }
}

/* une région = H lignes de largeur W dans grid ; construit les robots */
static void build(void) {
  static const int dr[4] = {-1, 1, 0, 0}, dc[4] = {0, 0, -1, 1};
  nrob = 0;
  for (int i = 0; i < H * W; i++) cmap[i] = -1;
  for (int p = 0; p < H * W; p++) {
    if (grid[p] != '@') continue;
    int r = nrob++, n = 0;
    cellabs[r][n++] = p; cmap[p] = 0;
    for (int k = 0; k < n; k++) {
      int pr = cellabs[r][k] / W, pc = cellabs[r][k] % W;
      for (int d = 0; d < 4; d++) {
        int qr = pr + dr[d], qc = pc + dc[d];
        if (qr < 0 || qr >= H || qc < 0 || qc >= W) continue;
        int q = qr * W + qc;
        if (grid[q] != '#' && cmap[q] < 0) { cmap[q] = n; cellabs[r][n++] = q; }
      }
    }
    sz[r] = n;
    for (int k = 0; k < n; k++) {
      int pr = cellabs[r][k] / W, pc = cellabs[r][k] % W;
      isg[r][k] = grid[cellabs[r][k]] == 'S';
      for (int d = 0; d < 4; d++) {
        int qr = pr + dr[d], qc = pc + dc[d], t = k;
        if (qr >= 0 && qr < H && qc >= 0 && qc < W && grid[qr * W + qc] != '#') t = cmap[qr * W + qc];
        T[r][d][k] = t;
      }
    }
  }
}

static i64 part1(void) {
  static int D[MAXCELL], sid[MAXGRID], cost[MAXROB][32];
  static i64 dp[1 << 20];
  int ns = 0;
  for (int p = 0; p < H * W; p++) if (grid[p] == 'S') sid[p] = ns++;
  for (int r = 0; r < nrob; r++) {
    int z = 0; bfs(r, &z, 1, D);
    for (int j = 0; j < ns; j++) cost[r][j] = -1;
    for (int k = 0; k < sz[r]; k++) if (isg[r][k]) cost[r][sid[cellabs[r][k]]] = D[k];
  }
  const i64 INF = 1LL << 60;
  for (int m = 0; m < (1 << ns); m++) dp[m] = INF;
  dp[0] = 0;
  i64 best = INF;
  for (int m = 0; m < (1 << ns); m++) {
    if (dp[m] == INF) continue;
    int i = __builtin_popcount(m);
    if (i == nrob) { if (dp[m] < best) best = dp[m]; continue; }
    for (int j = 0; j < ns; j++)
      if (!(m >> j & 1) && cost[i][j] >= 0 && dp[m] + cost[i][j] < dp[m | 1 << j]) dp[m | 1 << j] = dp[m] + cost[i][j];
  }
  return best;
}

static int hget(u64 k) {
  u64 h = (k * 0x9E3779B97F4A7C15ULL) >> (64 - HBITS);
  k++;
  while (hkey[h]) { if (hkey[h] == k) return hval[h]; h = (h + 1) & (HCAP - 1); }
  return 1 << 30;
}
static void hput(u64 k, int v) {
  u64 h = (k * 0x9E3779B97F4A7C15ULL) >> (64 - HBITS);
  k++;
  while (hkey[h] && hkey[h] != k) h = (h + 1) & (HCAP - 1);
  hkey[h] = k; hval[h] = v;
}
static void push(int f, u64 s, int g) {
  if (f >= NB) return;     /* h infinie (impasse d'une abstraction de paire) : jamais le but, abandonné */
  if (nnodes >= NODES) { fprintf(stderr, "débordement\n"); exit(2); }
  nst[nnodes] = s; ng[nnodes] = g; nnext[nnodes] = head[f]; head[f] = nnodes++;
}
static int heur(const int *pos) {
  int h = 0;
  for (int i = 0; i < nrob; i++) if (dsh[i][pos[i]] > h) h = dsh[i][pos[i]];
  for (int k = 0; k < npair; k++) { int v = ptab[k][pos[pa[k]] * sz[pb[k]] + pos[pb[k]]]; if (v > h) h = v; }
  return h;
}

static int part2(void) {
  static int src[MAXCELL];
  for (int r = 0; r < nrob; r++) {
    int ns = 0;
    for (int k = 0; k < sz[r]; k++) if (isg[r][k]) src[ns++] = k;
    bfs(r, src, ns, dsh[r]);
  }
  npair = 0;
  for (int a = 0; a < nrob; a++)
    for (int b = a + 1; b < nrob; b++) {
      int na = sz[a], nb = sz[b];
      if (na * nb > PAIRMAX) continue;
      int *D = ptab[npair]; pa[npair] = a; pb[npair] = b; npair++;
      for (int x = 0; x < na * nb; x++) D[x] = (isg[a][x / nb] && isg[b][x % nb]) ? 0 : 1 << 29;
      for (int ch = 1; ch;) {          /* itération de valeur : D = 1 + min_d D∘T_d */
        ch = 0;
        for (int x = 0; x < na * nb; x++) {
          if (!D[x]) continue;
          int xa = x / nb, xb = x % nb, m = 1 << 29;
          for (int d = 0; d < 4; d++) { int v = D[T[a][d][xa] * nb + T[b][d][xb]]; if (v < m) m = v; }
          if (m + 1 < D[x]) { D[x] = m + 1; ch = 1; }
        }
      }
    }
  mult[0] = 1;
  for (int i = 1; i < nrob; i++) mult[i] = mult[i - 1] * sz[i - 1];
  memset(hkey, 0, sizeof hkey);
  for (int f = 0; f < NB; f++) head[f] = -1;
  nnodes = 0;
  int pos[MAXROB], np[MAXROB];
  for (int i = 0; i < nrob; i++) pos[i] = 0;
  int f = heur(pos);
  hput(0, 0); push(f, 0, 0);
  for (;;) {
    if (head[f] < 0) { f++; if (f >= NB) return -1; continue; }
    int nd = head[f]; head[f] = nnext[nd];
    u64 s = nst[nd]; int g = ng[nd];
    if (hget(s) != g) continue;
    if (g == f) return g;               /* h = 0 : tous à l'abri */
    u64 t = s;
    for (int i = 0; i < nrob; i++) { pos[i] = (int)(t % sz[i]); t /= sz[i]; }
    for (int d = 0; d < 4; d++) {
      u64 ns = 0;
      for (int i = 0; i < nrob; i++) { np[i] = T[i][d][pos[i]]; ns += (u64)np[i] * mult[i]; }
      if (g + 1 < hget(ns)) { hput(ns, g + 1); push(g + 1 + heur(np), ns, g + 1); }
    }
  }
}

static void solve(const char *buf, i64 out[2]) {
  out[0] = 1; out[1] = 1;
  const char *p = buf;
  for (;;) {
    while (*p == '\n') p++;
    if (!*p) break;
    /* une région : lignes jusqu'à une ligne vide */
    const char *lines[512]; int lens[512]; H = 0; W = 0;
    while (*p && *p != '\n') {
      const char *e = strchr(p, '\n'); if (!e) e = p + strlen(p);
      lines[H] = p; lens[H] = (int)(e - p); if (lens[H] > W) W = lens[H]; H++;
      p = *e ? e + 1 : e;
    }
    for (int r = 0; r < H; r++) for (int c = 0; c < W; c++) grid[r * W + c] = c < lens[r] ? lines[r][c] : '#';
    build();
    out[0] *= part1();
    out[1] *= part2();
  }
}

static int cmp(const void *a, const void *b) { i64 x = *(const i64 *)a, y = *(const i64 *)b; return (x > y) - (x < y); }
int main(int argc, char **argv) {
  FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb"); if (!f) { perror("input"); return 1; }
  fseek(f, 0, SEEK_END); long n0 = ftell(f); rewind(f);
  char *buf = malloc(n0 + 1); if (fread(buf, 1, n0, f) != (size_t)n0) return 1; buf[n0] = 0; fclose(f);
  i64 out[2] = {0, 0};
  if (getenv("AOC_BENCH")) {
    int wu = getenv("AOC_BENCH_WARMUP") ? atoi(getenv("AOC_BENCH_WARMUP")) : 20;
    int n = getenv("AOC_BENCH_N") ? atoi(getenv("AOC_BENCH_N")) : 100;
    for (int i = 0; i < wu; i++) solve(buf, out);
    i64 ref[2] = {out[0], out[1]};
    i64 *ts = malloc(n * sizeof(i64)), sum = 0;
    for (int i = 0; i < n; i++) {
      struct timespec a, b; clock_gettime(CLOCK_MONOTONIC, &a); solve(buf, out); clock_gettime(CLOCK_MONOTONIC, &b);
      ts[i] = (b.tv_sec - a.tv_sec) * 1000000000LL + (b.tv_nsec - a.tv_nsec); sum += ts[i];
      if (out[0] != ref[0] || out[1] != ref[1]) { fprintf(stderr, "réponse instable\n"); return 1; }
    }
    qsort(ts, n, sizeof(i64), cmp);
    printf("%lld\n%lld\n", out[0], out[1]);
    fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n",
            (long long)ts[n / 2], (long long)ts[0], (long long)ts[n - 1], (long long)(sum / n), n, wu);
  } else { solve(buf, out); printf("%lld\n%lld\n", out[0], out[1]); }
  return 0;
}
