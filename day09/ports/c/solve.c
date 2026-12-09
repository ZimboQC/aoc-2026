// Jour 9 — Peaceful Parlor, port C de best.py (voir ../README.md).
// Arêtes : 2p = p–(p+1) (droite), 2p+1 = p–(p+C) (bas). st[e] : -1 inconnue, 0 coupée, 1 posée.
// P1 : règle « exactement 2 sur 4 » jusqu'au point fixe. P2 : idem + anti-boucle prématurée
// (fin[] = autre bout de chaque chemin) + recherche avec retour arrière par journal (trail).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
typedef long long i64;
static int R, C, N, NCELL;
static char *grid;            // N cases, '#' pour le remplissage
static signed char *st;       // 2N arêtes
static int *inc;              // 4N : arêtes haut, droite, bas, gauche (-1 hors grille)
static int *fin, *q, *tr, *ftr; static int qn, trn, ftrn, non, loopmode;
static const int COSTM[16] = {0,0,0,11,0,2,5,0,0,13,3,0,7,0,0,0}; // masque h=1 d=2 b=4 g=8

static void setv(int e, int v) { st[e] = v; q[qn++] = e; tr[trn++] = e; }
static int cell(int p) {
  int on = 0, un = 0;
  for (int k = 0; k < 4; k++) { int x = inc[4*p+k]; if (x >= 0) { if (st[x] == 1) on++; else if (st[x] < 0) un++; } }
  if (on > 2 || on + un < 2) return 0;
  if (un && (on == 2 || on + un == 2)) {
    int v = on == 2 ? 0 : 1;
    for (int k = 0; k < 4; k++) { int x = inc[4*p+k]; if (x >= 0 && st[x] < 0) setv(x, v); }
  }
  return 1;
}
static void setfin(int i, int v) { ftr[2*ftrn] = i; ftr[2*ftrn+1] = fin[i]; ftrn++; fin[i] = v; }
static int propagate(void) {
  while (qn) {
    int e = q[--qn], a = e >> 1, b = (e & 1) ? a + C : a + 1;
    if (loopmode && st[e] == 1) {
      non++;
      int ea = fin[a], eb = fin[b];
      if (ea == b) { if (non != NCELL) { qn = 0; return 0; } }
      else {
        setfin(ea, eb); setfin(eb, ea);
        if (non < NCELL - 1) {
          int d = eb - ea, f = d == 1 ? 2*ea : d == -1 ? 2*eb : d == C ? 2*ea+1 : d == -C ? 2*eb+1 : -1;
          if (f >= 0 && st[f] < 0) setv(f, 0);
        }
      }
    }
    if (grid[a] != '#' && !cell(a)) { qn = 0; return 0; }
    if (grid[b] != '#' && !cell(b)) { qn = 0; return 0; }
  }
  return 1;
}
static const int SHAPE[128] = {['|']=5, ['-']=10, ['F']=6, ['7']=12, ['L']=3, ['J']=9};
static int init(void) {                // 0 si contradiction
  qn = trn = ftrn = non = 0;
  for (int e = 0; e < 2*N; e++) st[e] = 0;
  for (int p = 0; p < N; p++) { fin[p] = p; for (int k = 0; k < 4; k++) if (inc[4*p+k] >= 0) st[inc[4*p+k]] = -1; }
  for (int p = 0; p < N; p++) if (grid[p] == '#') for (int k = 0; k < 4; k++) if (inc[4*p+k] >= 0) st[inc[4*p+k]] = 0;
  for (int p = 0; p < N; p++) {
    int m = SHAPE[(unsigned char)grid[p] & 127]; if (!m) continue;
    for (int k = 0; k < 4; k++) {
      int e = inc[4*p+k], w = (m >> k) & 1;
      if (e < 0) { if (w) return 0; }
      else if (st[e] < 0) st[e] = w; else if (st[e] != w) return 0;
    }
  }
  // file de départ : arêtes fixées (dans la grille), puis passage sur chaque case
  for (int p = 0; p < N; p++) for (int k = 1; k <= 2; k++) { int e = inc[4*p+k]; if (e >= 0 && st[e] >= 0) q[qn++] = e; }
  for (int p = 0; p < N; p++) if (grid[p] != '#' && !cell(p)) return 0;
  return 1;
}
static i64 score(int known_only) {
  i64 t = 0;
  for (int p = 0; p < N; p++) {
    if (grid[p] == '#') continue;
    int m = 0;
    for (int k = 0; k < 4; k++) { int x = inc[4*p+k]; if (x >= 0 && st[x] == 1) m |= 1 << k; }
    if (COSTM[m]) t += (i64)COSTM[m] * (1 + p / C + 1000LL * (p % C));
    else if (!known_only) return -1;
  }
  return t;
}
static int *dE, *dV, *dT, *dF, *dN;
static i64 part2(void) {
  loopmode = 1;
  if (!init()) return -1;
  int ok = propagate(), depth = 0, scan = 0;
  for (;;) {
    if (ok) {
      while (scan < 2*N && st[scan] >= 0) scan++;
      if (scan == 2*N) return score(0);
      dE[depth] = scan; dV[depth] = 1; dT[depth] = trn; dF[depth] = ftrn; dN[depth] = non; depth++;
      setv(scan, 1); ok = propagate();
    } else {
      while (depth && dV[depth-1] == 0) depth--;
      if (!depth) return -1;
      int d = depth - 1;
      while (trn > dT[d]) st[tr[--trn]] = -1;
      while (ftrn > dF[d]) { ftrn--; fin[ftr[2*ftrn]] = ftr[2*ftrn+1]; }
      non = dN[d]; qn = 0; scan = dE[d];
      dV[d] = 0; setv(dE[d], 0); ok = propagate();
    }
  }
}
static i64 part1(void) { loopmode = 0; if (!init() || !propagate()) return -1; return score(1); }
static void parse(const char *buf) {
  R = C = 0; int len = 0;
  for (const char *s = buf;; s++) {
    if (*s == '\n' || !*s) { if (len) { R++; if (len > C) C = len; } len = 0; if (!*s) break; }
    else if (*s != '\r') len++;
  }
  N = R * C; grid = malloc(N); memset(grid, '#', N);
  int r = 0, c = 0;
  for (const char *s = buf;; s++) {
    if (*s == '\n' || !*s) { if (c) r++; c = 0; if (!*s) break; }
    else if (*s != '\r') grid[r*C + c++] = *s;
  }
  NCELL = 0; for (int p = 0; p < N; p++) NCELL += grid[p] != '#';
  st = malloc(2*N); inc = malloc(16*N); fin = malloc(4*N); q = malloc(8*N + 64); tr = malloc(8*N + 64); ftr = malloc(16*N + 64);
  dE = malloc(8*N+8); dV = malloc(8*N+8); dT = malloc(8*N+8); dF = malloc(8*N+8); dN = malloc(8*N+8);
  for (int p = 0; p < N; p++) {
    int rr = p / C, cc = p % C;
    inc[4*p] = rr ? 2*(p-C)+1 : -1; inc[4*p+1] = cc < C-1 ? 2*p : -1;
    inc[4*p+2] = rr < R-1 ? 2*p+1 : -1; inc[4*p+3] = cc ? 2*(p-1) : -1;
  }
}
static void cleanup(void) { free(grid); free(st); free(inc); free(fin); free(q); free(tr); free(ftr); free(dE); free(dV); free(dT); free(dF); free(dN); }
static void solve(const char *buf, i64 out[2]) { parse(buf); out[0] = part1(); out[1] = part2(); cleanup(); }
static int cmp(const void *a, const void *b) { i64 x = *(const i64 *)a, y = *(const i64 *)b; return (x > y) - (x < y); }
int main(int argc, char **argv) {
  FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb"); if (!f) { perror("input"); return 1; }
  fseek(f, 0, SEEK_END); long sz = ftell(f); rewind(f);
  char *buf = malloc(sz + 1); if (fread(buf, 1, sz, f) != (size_t)sz) return 1; buf[sz] = 0; fclose(f);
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
