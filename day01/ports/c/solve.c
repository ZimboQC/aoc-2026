/* AoC 2026 jour 1 — Dusty Shed, en C. Tableau indexé par ID, une seule lecture. */
#include <stdio.h>
#include <stdlib.h>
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

int main(int argc, char **argv) {
    FILE *f = fopen(argc > 1 ? argv[1] : "input.txt", "rb");
    if (!f) { perror("fopen"); return 1; }
    size_t n = fread(buf, 1, sizeof buf, f);
    fclose(f);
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
