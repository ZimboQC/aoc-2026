/* Jour 8 — Word Pass, port C (même algorithme que best.py).
 * La chaîne n'est jamais construite : la lettre d'index p (0-indexé) ≥ L0 vient de l'étape k,
 * le plus petit k avec T(k) = L0 + k(k+1)/2 > p ; avec j = p − T(k−1), c'est une copie de
 * l'index 2k−2−j. On remonte jusqu'au seed. Entiers 64 bits : p ≈ 1e14, 8q+1 ≈ 8e14.
 * Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire) */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
typedef int64_t i64;
#define OFFSET 100000000000000LL

static i64 isqrt64(i64 x) {          /* racine entière exacte : flottant puis correction */
  i64 r = (i64)sqrt((double)x);
  while (r * r > x) r--;
  while ((r + 1) * (r + 1) <= x) r++;
  return r;
}
static char letter(const char *seed, i64 L0, i64 p) {
  while (p >= L0) {
    i64 q = p - L0, k = (isqrt64(8 * q + 1) - 1) / 2 + 1;
    i64 j = p - (L0 + (k - 1) * k / 2);
    p = 2 * k - 2 - j;
  }
  return seed[p];
}
/* Trois lignes « clé: valeur » : seed, départ, longueur. */
static void solve(const char *buf, char out[2][64]) {
  char seed[256]; i64 st = 0, n = 0; int line = 0; const char *s = buf;
  while (*s && line < 3) {
    const char *c = strchr(s, ':'); if (!c) break; c++;
    while (*c == ' ') c++;
    if (line == 0) { int L = 0; while (c[L] && c[L] != '\n' && c[L] != '\r' && c[L] != ' ') { seed[L] = c[L]; L++; } seed[L] = 0; }
    else if (line == 1) st = strtoll(c, NULL, 10);
    else n = strtoll(c, NULL, 10);
    line++; s = strchr(c, '\n'); if (!s) break; s++;
  }
  i64 L0 = (i64)strlen(seed);
  for (int part = 0; part < 2; part++) {
    i64 b = st - 1 + (part ? OFFSET : 0);
    for (i64 i = 0; i < n; i++) out[part][i] = letter(seed, L0, b + i);
    out[part][n] = 0;
  }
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
