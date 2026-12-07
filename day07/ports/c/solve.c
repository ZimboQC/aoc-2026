/* Jour 7 — Lava Flows, port C (même algorithme que best.py, arithmétique modulo p = 999 999 937).
 * 1. union-find pondéré : « at » et « from » sont des différences N − S = (dx,dy) (origine = id 0) ;
 * 2. Gauss–Jordan modulo p sur les « between » (2N − A − B = 0) réécrits sur les racines,
 *    deux seconds membres (x et y) ;
 * 3. valeur d'un lieu = décalage + valeur de sa racine si elle est déterminée, sinon « ? ».
 * Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>

#define P 999999937LL
#define MAXN 8192
#define HS 16384
typedef int64_t i64;

static int hkey[HS], hid[HS], nn;
static int par[MAXN]; static i64 ox[MAXN], oy[MAXN];
static int bt[MAXN][3], nb;
static int col[MAXN], ncol;
static i64 *M; static int W;

static int nameid(const char *s, int len) {
  int k = 0; for (int i = 0; i < len; i++) k = k * 27 + (s[i] - 'A' + 1);
  unsigned h = ((unsigned)k * 2654435761u) >> 18;
  while (hkey[h] && hkey[h] != k) h = (h + 1) & (HS - 1);
  if (!hkey[h]) { hkey[h] = k; hid[h] = nn; par[nn] = nn; ox[nn] = oy[nn] = 0; nn++; }
  return hid[h];
}
static int lookup(const char *s) {
  int k = 0; for (; *s; s++) k = k * 27 + (*s - 'A' + 1);
  unsigned h = ((unsigned)k * 2654435761u) >> 18;
  while (hkey[h] && hkey[h] != k) h = (h + 1) & (HS - 1);
  return hkey[h] ? hid[h] : -1;
}
static int find(int v, i64 *fx, i64 *fy) {
  i64 x = 0, y = 0; while (par[v] != v) { x += ox[v]; y += oy[v]; v = par[v]; }
  *fx = x; *fy = y; return v;
}
static void unite(int a, int b, i64 dx, i64 dy) {
  i64 ax, ay, bx, by; int ra = find(a, &ax, &ay), rb = find(b, &bx, &by);
  if (ra == rb) { if (ax - bx != dx || ay - by != dy) { fprintf(stderr, "contradiction\n"); exit(1); } return; }
  i64 kx = dx + bx - ax, ky = dy + by - ay;
  if (ra == 0) { int t = ra; ra = rb; rb = t; kx = -kx; ky = -ky; }
  par[ra] = rb; ox[ra] = kx; oy[ra] = ky;
}
static i64 md(i64 v) { v %= P; return v < 0 ? v + P : v; }
static i64 pw(i64 a, i64 e) { i64 r = 1; a %= P; while (e) { if (e & 1) r = r * a % P; a = a * a % P; e >>= 1; } return r; }
static const char *rd(const char *s, i64 *v) {
  int neg = 0; if (*s == '+') s++; else if (*s == '-') { neg = 1; s++; }
  i64 x = 0; while (*s >= '0' && *s <= '9') x = x * 10 + (*s++ - '0'); *v = neg ? -x : x; return s;
}
static int nameat(const char **ps) { const char *s = *ps, *b = s; while (*s >= 'A' && *s <= 'Z') s++; *ps = s; return nameid(b, (int)(s - b)); }

static int pivrow[MAXN];
static void solve(const char *buf, char out[2][64]) {
  memset(hkey, 0, sizeof hkey); nn = 0; nb = 0;
  par[0] = 0; ox[0] = oy[0] = 0; nn = 1;              /* id 0 = origine (clé 0 jamais utilisée) */
  const char *s = buf;
  while (*s) {
    if (*s < 'A' || *s > 'Z') { s++; continue; }
    int n = nameat(&s); s += 4;                         /* " is " */
    if (s[0] == 'a' && s[1] == 't') { i64 x, y; s = rd(s + 3, &x); s = rd(s + 1, &y); unite(n, 0, x, y); }
    else if (s[0] == 'b') { s += 8; int a = nameat(&s); s += 5; int b = nameat(&s);
      bt[nb][0] = n; bt[nb][1] = a; bt[nb][2] = b; nb++; }
    else { i64 x, y; s = rd(s, &x); s = rd(s + 1, &y); s += 6; int src = nameat(&s); unite(n, src, x, y); }
    while (*s && *s != '\n') s++;
  }
  for (int i = 0; i < nn; i++) col[i] = -1;
  ncol = 0;
  int root[MAXN][3]; i64 off[MAXN][3][2];
  for (int r = 0; r < nb; r++) for (int j = 0; j < 3; j++) {
    int q = find(bt[r][j], &off[r][j][0], &off[r][j][1]); root[r][j] = q;
    if (q && col[q] < 0) col[q] = ncol++;
  }
  W = ncol + 2; M = calloc((size_t)nb * W, sizeof(i64));
  for (int r = 0; r < nb; r++) {
    i64 *row = M + (size_t)r * W; static const int cf[3] = {2, -1, -1}; i64 cx = 0, cy = 0;
    for (int j = 0; j < 3; j++) {
      cx -= cf[j] * off[r][j][0]; cy -= cf[j] * off[r][j][1];
      if (root[r][j]) { int c = col[root[r][j]]; row[c] = md(row[c] + cf[j]); }
    }
    row[ncol] = md(cx); row[ncol + 1] = md(cy);
  }
  /* Gauss–Jordan modulo P */
  int pr = 0; for (int c = 0; c < ncol; c++) pivrow[c] = -1;
  for (int c = 0; c < ncol && pr < nb; c++) {
    int sel = -1; for (int r = pr; r < nb; r++) if (M[(size_t)r * W + c]) { sel = r; break; }
    if (sel < 0) continue;
    i64 *a = M + (size_t)sel * W, *b = M + (size_t)pr * W;
    if (sel != pr) for (int k = 0; k < W; k++) { i64 t = a[k]; a[k] = b[k]; b[k] = t; }
    i64 inv = pw(b[c], P - 2); for (int k = c; k < W; k++) b[k] = b[k] * inv % P;
    for (int r = 0; r < nb; r++) {
      if (r == pr) continue; i64 *q = M + (size_t)r * W, f = q[c]; if (!f) continue;
      for (int k = c; k < W; k++) if (b[k]) q[k] = (q[k] + (P - f) * b[k]) % P;
    }
    pivrow[c] = pr++;
  }
  for (int r = pr; r < nb; r++) if (M[(size_t)r * W + ncol] || M[(size_t)r * W + ncol + 1]) { fprintf(stderr, "contradiction\n"); exit(1); }
  const char *tg[2] = {"SHOVEL", "X"};
  for (int t = 0; t < 2; t++) {
    int id = lookup(tg[t]); strcpy(out[t], "?"); if (id < 0) continue;
    i64 fx, fy; int q = find(id, &fx, &fy); i64 vx = 0, vy = 0;
    if (q) {
      int c = col[q]; if (c < 0 || pivrow[c] < 0) continue;
      i64 *row = M + (size_t)pivrow[c] * W; int ok = 1;
      for (int k = 0; k < ncol; k++) if (k != c && row[k]) { ok = 0; break; }
      if (!ok) continue;
      vx = row[ncol] > P / 2 ? row[ncol] - P : row[ncol]; vy = row[ncol + 1] > P / 2 ? row[ncol + 1] - P : row[ncol + 1];
    }
    sprintf(out[t], "%lld,%lld", (long long)(vx + fx), (long long)(vy + fy));
  }
  free(M);
}
static int cmp(const void *a, const void *b) { i64 x = *(const i64 *)a, y = *(const i64 *)b; return (x > y) - (x < y); }
int main(int argc, char **argv) {
  FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb"); if (!f) { perror("input"); return 1; }
  fseek(f, 0, SEEK_END); long sz = ftell(f); rewind(f);
  char *buf = malloc(sz + 1); if (fread(buf, 1, sz, f) != (size_t)sz) return 1; buf[sz] = 0; fclose(f);
  char out[2][64];
  if (getenv("AOC_BENCH")) {
    int wu = getenv("AOC_BENCH_WARMUP") ? atoi(getenv("AOC_BENCH_WARMUP")) : 20;
    int n = getenv("AOC_BENCH_N") ? atoi(getenv("AOC_BENCH_N")) : 100;
    for (int i = 0; i < wu; i++) solve(buf, out);
    char ref[2][64]; memcpy(ref, out, sizeof ref);
    i64 *ts = malloc(n * sizeof(i64)), sum = 0;
    for (int i = 0; i < n; i++) {
      struct timespec a, b; clock_gettime(CLOCK_MONOTONIC, &a); solve(buf, out); clock_gettime(CLOCK_MONOTONIC, &b);
      ts[i] = (b.tv_sec - a.tv_sec) * 1000000000LL + (b.tv_nsec - a.tv_nsec); sum += ts[i];
      if (memcmp(ref, out, sizeof ref)) { fprintf(stderr, "réponse instable\n"); return 1; }
    }
    qsort(ts, n, sizeof(i64), cmp);
    printf("%s\n%s\n", out[0], out[1]);
    fprintf(stderr, "BENCH median_ns=%lld min_ns=%lld max_ns=%lld mean_ns=%lld n=%d warmup=%d\n",
            (long long)ts[n / 2], (long long)ts[0], (long long)ts[n - 1], (long long)(sum / n), n, wu);
  } else { solve(buf, out); printf("%s\n%s\n", out[0], out[1]); }
  return 0;
}
