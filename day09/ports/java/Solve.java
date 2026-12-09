// Jour 9 — Peaceful Parlor, port Java de best.py (même algorithme que ../c/solve.c).
// Arêtes : 2p = p–(p+1), 2p+1 = p–(p+C). st : -1 inconnue, 0 coupée, 1 posée.
import java.nio.file.*;
import java.util.*;

public class Solve {
    static final long[] COSTM = {0, 0, 0, 11, 0, 2, 5, 0, 0, 13, 3, 0, 7, 0, 0, 0};
    int R, C, N, NCELL, qn, trn, ftrn, non; boolean lp;
    byte[] grid, st; int[] inc, fin, q, tr, ftr, dE, dV, dT, dF, dN;

    Solve(String text) {
        List<String> lines = new ArrayList<>();
        for (String l : text.split("\n")) { l = l.replace("\r", ""); if (!l.isEmpty()) lines.add(l); }
        R = lines.size(); C = 0; for (String l : lines) C = Math.max(C, l.length()); N = R * C;
        grid = new byte[N]; Arrays.fill(grid, (byte) '#');
        for (int i = 0; i < R; i++) for (int j = 0; j < lines.get(i).length(); j++) grid[i * C + j] = (byte) lines.get(i).charAt(j);
        for (int p = 0; p < N; p++) if (grid[p] != '#') NCELL++;
        st = new byte[2 * N]; inc = new int[4 * N]; fin = new int[N]; q = new int[2 * N + 8]; tr = new int[2 * N + 8];
        ftr = new int[4 * N + 8]; dE = new int[2 * N + 2]; dV = new int[2 * N + 2]; dT = new int[2 * N + 2]; dF = new int[2 * N + 2]; dN = new int[2 * N + 2];
        for (int p = 0; p < N; p++) {
            int r = p / C, c = p % C;
            inc[4 * p] = r > 0 ? 2 * (p - C) + 1 : -1; inc[4 * p + 1] = c < C - 1 ? 2 * p : -1;
            inc[4 * p + 2] = r < R - 1 ? 2 * p + 1 : -1; inc[4 * p + 3] = c > 0 ? 2 * (p - 1) : -1;
        }
    }
    void setv(int e, int v) { st[e] = (byte) v; q[qn++] = e; tr[trn++] = e; }
    boolean cell(int p) {
        int on = 0, un = 0;
        for (int k = 0; k < 4; k++) { int x = inc[4 * p + k]; if (x >= 0) { if (st[x] == 1) on++; else if (st[x] < 0) un++; } }
        if (on > 2 || on + un < 2) return false;
        if (un > 0 && (on == 2 || on + un == 2)) {
            int v = on == 2 ? 0 : 1;
            for (int k = 0; k < 4; k++) { int x = inc[4 * p + k]; if (x >= 0 && st[x] < 0) setv(x, v); }
        }
        return true;
    }
    void setfin(int i, int v) { ftr[2 * ftrn] = i; ftr[2 * ftrn + 1] = fin[i]; ftrn++; fin[i] = v; }
    boolean propagate() {
        while (qn > 0) {
            int e = q[--qn], a = e >> 1, b = (e & 1) == 1 ? a + C : a + 1;
            if (lp && st[e] == 1) {
                non++;
                int ea = fin[a], eb = fin[b];
                if (ea == b) { if (non != NCELL) { qn = 0; return false; } }
                else {
                    setfin(ea, eb); setfin(eb, ea);
                    if (non < NCELL - 1) {
                        int d = eb - ea, f = d == 1 ? 2 * ea : d == -1 ? 2 * eb : d == C ? 2 * ea + 1 : d == -C ? 2 * eb + 1 : -1;
                        if (f >= 0 && st[f] < 0) setv(f, 0);
                    }
                }
            }
            if ((grid[a] != '#' && !cell(a)) || (grid[b] != '#' && !cell(b))) { qn = 0; return false; }
        }
        return true;
    }
    static int shape(byte ch) {
        switch (ch) { case '|': return 5; case '-': return 10; case 'F': return 6; case '7': return 12; case 'L': return 3; case 'J': return 9; default: return 0; }
    }
    boolean init() {
        qn = trn = ftrn = non = 0;
        Arrays.fill(st, (byte) 0);
        for (int p = 0; p < N; p++) { fin[p] = p; for (int k = 0; k < 4; k++) if (inc[4 * p + k] >= 0) st[inc[4 * p + k]] = -1; }
        for (int p = 0; p < N; p++) if (grid[p] == '#') for (int k = 0; k < 4; k++) if (inc[4 * p + k] >= 0) st[inc[4 * p + k]] = 0;
        for (int p = 0; p < N; p++) {
            int m = shape(grid[p]); if (m == 0) continue;
            for (int k = 0; k < 4; k++) {
                int e = inc[4 * p + k], w = (m >> k) & 1;
                if (e < 0) { if (w == 1) return false; }
                else if (st[e] < 0) st[e] = (byte) w; else if (st[e] != w) return false;
            }
        }
        for (int p = 0; p < N; p++) for (int k = 1; k <= 2; k++) { int e = inc[4 * p + k]; if (e >= 0 && st[e] >= 0) q[qn++] = e; }
        for (int p = 0; p < N; p++) if (grid[p] != '#' && !cell(p)) return false;
        return true;
    }
    long score(boolean knownOnly) {
        long t = 0;
        for (int p = 0; p < N; p++) {
            if (grid[p] == '#') continue;
            int m = 0;
            for (int k = 0; k < 4; k++) { int x = inc[4 * p + k]; if (x >= 0 && st[x] == 1) m |= 1 << k; }
            if (COSTM[m] != 0) t += COSTM[m] * (1 + p / C + 1000L * (p % C));
            else if (!knownOnly) return -1;
        }
        return t;
    }
    long part1() { lp = false; if (!init() || !propagate()) return -1; return score(true); }
    long part2() {
        lp = true;
        if (!init()) return -1;
        boolean ok = propagate(); int depth = 0, scan = 0;
        for (;;) {
            if (ok) {
                while (scan < 2 * N && st[scan] >= 0) scan++;
                if (scan == 2 * N) return score(false);
                dE[depth] = scan; dV[depth] = 1; dT[depth] = trn; dF[depth] = ftrn; dN[depth] = non; depth++;
                setv(scan, 1); ok = propagate();
            } else {
                while (depth > 0 && dV[depth - 1] == 0) depth--;
                if (depth == 0) return -1;
                int d = depth - 1;
                while (trn > dT[d]) st[tr[--trn]] = -1;
                while (ftrn > dF[d]) { ftrn--; fin[ftr[2 * ftrn]] = ftr[2 * ftrn + 1]; }
                non = dN[d]; qn = 0; scan = dE[d];
                dV[d] = 0; setv(dE[d], 0); ok = propagate();
            }
        }
    }
    static long[] solve(String text) { Solve s = new Solve(text); long a = s.part1(); return new long[]{a, s.part2()}; }

    public static void main(String[] args) throws Exception {
        String text = new String(Files.readAllBytes(Paths.get(args.length > 0 ? args[0] : "input.txt")));
        if (System.getenv("AOC_BENCH") != null) {
            int wu = System.getenv("AOC_BENCH_WARMUP") != null ? Integer.parseInt(System.getenv("AOC_BENCH_WARMUP")) : 20;
            int n = System.getenv("AOC_BENCH_N") != null ? Integer.parseInt(System.getenv("AOC_BENCH_N")) : 100;
            long[] first = null;
            for (int i = 0; i < wu; i++) first = solve(text);
            long[] ts = new long[n]; long sum = 0;
            for (int i = 0; i < n; i++) {
                long t0 = System.nanoTime(); long[] r = solve(text); ts[i] = System.nanoTime() - t0; sum += ts[i];
                if (!Arrays.equals(r, first)) { System.err.println("réponse instable"); System.exit(1); }
            }
            Arrays.sort(ts);
            System.out.println(first[0]); System.out.println(first[1]);
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n", ts[n / 2], ts[0], ts[n - 1], sum / n, n, wu);
        } else { long[] r = solve(text); System.out.println(r[0]); System.out.println(r[1]); }
    }
}
