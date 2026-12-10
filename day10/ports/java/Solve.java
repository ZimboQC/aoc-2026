// Jour 10 — Icy Expanse, port Java (même algorithme que best.py, sans le dédoublonnage des robots).
// P1 : distances BFS robot → abris, affectation de coût minimal par masques.
// P2 : A* sur l'état joint (base mixte, long), h = max(distances seules, tables de paires exactes
//      quand |Ca|×|Cb| ≤ 1000), file par seaux de f (LIFO), table de hachage ouverte.
import java.nio.file.*;
import java.util.*;

public class Solve {
    static final int PAIRMAX = 1000, HBITS = 20, HCAP = 1 << HBITS, NB = 16384;
    static final int[] DR = {-1, 1, 0, 0}, DC = {0, 0, -1, 1};

    static final class Robot { int[][] t = new int[4][]; int[] cells; boolean[] goal; }

    static int[] bfs(Robot r, int[] src) {
        int n = r.cells.length; int[] d = new int[n]; Arrays.fill(d, -1);
        int[] q = new int[n]; int qt = 0;
        for (int s : src) { d[s] = 0; q[qt++] = s; }
        for (int k = 0; k < qt; k++) { int x = q[k]; for (int dir = 0; dir < 4; dir++) { int y = r.t[dir][x]; if (d[y] < 0) { d[y] = d[x] + 1; q[qt++] = y; } } }
        return d;
    }

    static List<Robot> build(byte[] g, int h, int w) {
        int[] cmap = new int[h * w]; Arrays.fill(cmap, -1);
        List<Robot> robs = new ArrayList<>();
        int[] buf = new int[h * w];
        for (int p = 0; p < h * w; p++) {
            if (g[p] != '@') continue;
            int n = 0; buf[n++] = p; cmap[p] = 0;
            for (int k = 0; k < n; k++) {
                int pr = buf[k] / w, pc = buf[k] % w;
                for (int d = 0; d < 4; d++) {
                    int qr = pr + DR[d], qc = pc + DC[d];
                    if (qr < 0 || qr >= h || qc < 0 || qc >= w) continue;
                    int q = qr * w + qc;
                    if (g[q] != '#' && cmap[q] < 0) { cmap[q] = n; buf[n++] = q; }
                }
            }
            Robot r = new Robot(); r.cells = Arrays.copyOf(buf, n); r.goal = new boolean[n];
            for (int d = 0; d < 4; d++) r.t[d] = new int[n];
            for (int k = 0; k < n; k++) {
                int pr = r.cells[k] / w, pc = r.cells[k] % w;
                r.goal[k] = g[r.cells[k]] == 'S';
                for (int d = 0; d < 4; d++) {
                    int qr = pr + DR[d], qc = pc + DC[d], to = k;
                    if (qr >= 0 && qr < h && qc >= 0 && qc < w && g[qr * w + qc] != '#') to = cmap[qr * w + qc];
                    r.t[d][k] = to;
                }
            }
            robs.add(r);
        }
        return robs;
    }

    static long part1(byte[] g, List<Robot> robs) {
        int[] sid = new int[g.length]; int ns = 0;
        for (int p = 0; p < g.length; p++) if (g[p] == 'S') sid[p] = ns++;
        long[][] cost = new long[robs.size()][ns];
        for (int i = 0; i < robs.size(); i++) {
            Robot r = robs.get(i); Arrays.fill(cost[i], -1);
            int[] d = bfs(r, new int[]{0});
            for (int k = 0; k < r.cells.length; k++) if (r.goal[k]) cost[i][sid[r.cells[k]]] = d[k];
        }
        final long INF = 1L << 60;
        long[] dp = new long[1 << ns]; Arrays.fill(dp, INF); dp[0] = 0;
        long best = INF;
        for (int m = 0; m < 1 << ns; m++) {
            if (dp[m] == INF) continue;
            int i = Integer.bitCount(m);
            if (i == robs.size()) { best = Math.min(best, dp[m]); continue; }
            for (int j = 0; j < ns; j++)
                if ((m >> j & 1) == 0 && cost[i][j] >= 0 && dp[m] + cost[i][j] < dp[m | 1 << j]) dp[m | 1 << j] = dp[m] + cost[i][j];
        }
        return best;
    }

    static long[] hkey = new long[HCAP]; static int[] hval = new int[HCAP];
    static int[] head = new int[NB];
    static long[] nst = new long[1 << 16]; static int[] ng = new int[1 << 16], nnext = new int[1 << 16]; static int nnodes;

    static int slot(long k) { return (int) ((k * 0x9E3779B97F4A7C15L) >>> (64 - HBITS)); }
    static int hget(long k) {
        int h = slot(k); long k1 = k + 1;
        while (hkey[h] != 0) { if (hkey[h] == k1) return hval[h]; h = (h + 1) & (HCAP - 1); }
        return 1 << 30;
    }
    static void hput(long k, int v) {
        int h = slot(k); long k1 = k + 1;
        while (hkey[h] != 0 && hkey[h] != k1) h = (h + 1) & (HCAP - 1);
        hkey[h] = k1; hval[h] = v;
    }
    static void push(int f, long s, int g) {
        if (f >= NB) return;       // h infinie (impasse d'une abstraction de paire) : jamais le but, abandonné
        if (nnodes == nst.length) { int c = nnodes * 2; nst = Arrays.copyOf(nst, c); ng = Arrays.copyOf(ng, c); nnext = Arrays.copyOf(nnext, c); }
        nst[nnodes] = s; ng[nnodes] = g; nnext[nnodes] = head[f]; head[f] = nnodes++;
    }

    static long part2(List<Robot> robs) {
        int n = robs.size();
        Robot[] R = robs.toArray(new Robot[0]);
        int[] sz = new int[n]; int[][] dsh = new int[n][];
        for (int i = 0; i < n; i++) {
            sz[i] = R[i].cells.length;
            int c = 0; for (boolean b : R[i].goal) if (b) c++;
            int[] src = new int[c]; c = 0;
            for (int k = 0; k < sz[i]; k++) if (R[i].goal[k]) src[c++] = k;
            dsh[i] = bfs(R[i], src);
        }
        List<int[]> pd = new ArrayList<>(); List<int[]> pab = new ArrayList<>();
        for (int a = 0; a < n; a++)
            for (int b = a + 1; b < n; b++) {
                int na = sz[a], nb = sz[b];
                if (na * nb > PAIRMAX) continue;
                int[] d = new int[na * nb];
                for (int x = 0; x < na * nb; x++) d[x] = (R[a].goal[x / nb] && R[b].goal[x % nb]) ? 0 : 1 << 29;
                for (boolean ch = true; ch; ) {
                    ch = false;
                    for (int x = 0; x < na * nb; x++) {
                        if (d[x] == 0) continue;
                        int xa = x / nb, xb = x % nb, m = 1 << 29;
                        for (int dir = 0; dir < 4; dir++) m = Math.min(m, d[R[a].t[dir][xa] * nb + R[b].t[dir][xb]]);
                        if (m + 1 < d[x]) { d[x] = m + 1; ch = true; }
                    }
                }
                pd.add(d); pab.add(new int[]{a, b});
            }
        int np2 = pd.size(); int[][] PD = pd.toArray(new int[0][]); int[] PA = new int[np2], PB = new int[np2];
        for (int k = 0; k < np2; k++) { PA[k] = pab.get(k)[0]; PB[k] = pab.get(k)[1]; }
        long[] mult = new long[n]; mult[0] = 1;
        for (int i = 1; i < n; i++) mult[i] = mult[i - 1] * sz[i - 1];
        Arrays.fill(hkey, 0); Arrays.fill(head, -1); nnodes = 0;
        int[] pos = new int[n], np = new int[n];
        int f = heur(pos, n, dsh, np2, PD, PA, PB, sz);
        hput(0, 0); push(f, 0, 0);
        for (;;) {
            if (head[f] < 0) { if (++f >= NB) return -1; continue; }
            int nd = head[f]; head[f] = nnext[nd];
            long s = nst[nd]; int g = ng[nd];
            if (hget(s) != g) continue;
            if (g == f) return g;
            long t = s;
            for (int i = 0; i < n; i++) { pos[i] = (int) (t % sz[i]); t /= sz[i]; }
            for (int dir = 0; dir < 4; dir++) {
                long ns = 0;
                for (int i = 0; i < n; i++) { np[i] = R[i].t[dir][pos[i]]; ns += np[i] * mult[i]; }
                if (g + 1 < hget(ns)) { hput(ns, g + 1); push(g + 1 + heur(np, n, dsh, np2, PD, PA, PB, sz), ns, g + 1); }
            }
        }
    }

    static int heur(int[] pos, int n, int[][] dsh, int np2, int[][] PD, int[] PA, int[] PB, int[] sz) {
        int h = 0;
        for (int i = 0; i < n; i++) h = Math.max(h, dsh[i][pos[i]]);
        for (int k = 0; k < np2; k++) h = Math.max(h, PD[k][pos[PA[k]] * sz[PB[k]] + pos[PB[k]]]);
        return h;
    }

    static long[] solve(String text) {
        long a = 1, b = 1;
        for (String block : text.split("\n\n")) {
            List<String> lines = new ArrayList<>();
            for (String l : block.split("\n")) if (!l.isEmpty()) lines.add(l);
            if (lines.isEmpty()) continue;
            int h = lines.size(), w = 0;
            for (String l : lines) w = Math.max(w, l.length());
            byte[] g = new byte[h * w]; Arrays.fill(g, (byte) '#');
            for (int r = 0; r < h; r++) { String l = lines.get(r); for (int c = 0; c < l.length(); c++) g[r * w + c] = (byte) l.charAt(c); }
            List<Robot> robs = build(g, h, w);
            a *= part1(g, robs);
            b *= part2(robs);
        }
        return new long[]{a, b};
    }

    public static void main(String[] args) throws Exception {
        String text = Files.readString(Path.of(args.length > 0 ? args[0] : "input.txt"));
        if (System.getenv("AOC_BENCH") != null) {
            int wu = System.getenv("AOC_BENCH_WARMUP") != null ? Integer.parseInt(System.getenv("AOC_BENCH_WARMUP")) : 20;
            int n = System.getenv("AOC_BENCH_N") != null ? Integer.parseInt(System.getenv("AOC_BENCH_N")) : 100;
            long[] r = null;
            for (int i = 0; i < wu; i++) r = solve(text);
            long[] ts = new long[n]; long sum = 0;
            for (int i = 0; i < n; i++) {
                long t0 = System.nanoTime(); long[] x = solve(text); ts[i] = System.nanoTime() - t0; sum += ts[i];
                if (x[0] != r[0] || x[1] != r[1]) { System.err.println("réponse instable"); System.exit(1); }
            }
            Arrays.sort(ts);
            System.out.println(r[0]); System.out.println(r[1]);
            System.err.println("BENCH median_ns=" + ts[n / 2] + " min_ns=" + ts[0] + " max_ns=" + ts[n - 1] + " mean_ns=" + sum / n + " n=" + n + " warmup=" + wu);
        } else {
            long[] r = solve(text);
            System.out.println(r[0]); System.out.println(r[1]);
        }
    }
}
