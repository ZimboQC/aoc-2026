// Jour 7 — Lava Flows, port Java (même algorithme que best.py, arithmétique modulo p = 999 999 937).
// Union-find pondéré pour « at » / « from », Gauss–Jordan modulo p sur les « between ».
// Usage : java Solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
import java.nio.file.*;
import java.util.*;

public class Solve {
    static final long P = 999999937L;
    static long md(long v) { v %= P; return v < 0 ? v + P : v; }
    static long pw(long a, long e) { long r = 1; a %= P; while (e > 0) { if ((e & 1) == 1) r = r * a % P; a = a * a % P; e >>= 1; } return r; }
    static long num(String s) { return Long.parseLong(s.startsWith("+") ? s.substring(1) : s); }

    int[] par = new int[16]; long[] ox = new long[16], oy = new long[16]; int nn = 1;
    HashMap<String, Integer> ids = new HashMap<>();
    long fx, fy;
    int get(String s) {
        Integer i = ids.get(s); if (i != null) return i;
        if (nn == par.length) { par = Arrays.copyOf(par, nn * 2); ox = Arrays.copyOf(ox, nn * 2); oy = Arrays.copyOf(oy, nn * 2); }
        par[nn] = nn; ox[nn] = oy[nn] = 0; ids.put(s, nn); return nn++;
    }
    int find(int v) { long x = 0, y = 0; while (par[v] != v) { x += ox[v]; y += oy[v]; v = par[v]; } fx = x; fy = y; return v; }
    void unite(int a, int b, long dx, long dy) {
        int ra = find(a); long ax = fx, ay = fy; int rb = find(b); long bx = fx, by = fy;
        if (ra == rb) { if (ax - bx != dx || ay - by != dy) throw new IllegalStateException("contradiction"); return; }
        long kx = dx + bx - ax, ky = dy + by - ay;
        if (ra == 0) { int t = ra; ra = rb; rb = t; kx = -kx; ky = -ky; }
        par[ra] = rb; ox[ra] = kx; oy[ra] = ky;
    }

    static String[] solve(String text) { return new Solve().run(text); }

    String[] run(String text) {
        par[0] = 0;
        ArrayList<int[]> bts = new ArrayList<>();
        for (String line : text.split("\n")) {
            line = line.trim(); if (line.isEmpty()) continue;
            int k = line.indexOf(" is "); int n = get(line.substring(0, k)); String rest = line.substring(k + 4);
            if (rest.startsWith("at ")) { String[] xy = rest.substring(3).split(","); unite(n, 0, num(xy[0]), num(xy[1])); }
            else if (rest.startsWith("between ")) { String[] ab = rest.substring(8).split(" and "); int a = get(ab[0]), b = get(ab[1]); bts.add(new int[]{n, a, b}); }
            else { String[] ds = rest.split(" from "); String[] xy = ds[0].split(","); int s = get(ds[1]); unite(n, s, num(xy[0]), num(xy[1])); }
        }
        int[] col = new int[nn]; Arrays.fill(col, -1); int ncol = 0;
        int nb = bts.size(); int[][] rr = new int[nb][3]; long[][] rx = new long[nb][3], ry = new long[nb][3];
        for (int i = 0; i < nb; i++) for (int j = 0; j < 3; j++) {
            int q = find(bts.get(i)[j]); rr[i][j] = q; rx[i][j] = fx; ry[i][j] = fy;
            if (q != 0 && col[q] < 0) col[q] = ncol++;
        }
        int w = ncol + 2; long[] m = new long[nb * w]; long[] cf = {2, -1, -1};
        for (int i = 0; i < nb; i++) {
            long cx = 0, cy = 0;
            for (int j = 0; j < 3; j++) { cx -= cf[j] * rx[i][j]; cy -= cf[j] * ry[i][j]; if (rr[i][j] != 0) { int c = col[rr[i][j]]; m[i * w + c] = md(m[i * w + c] + cf[j]); } }
            m[i * w + ncol] = md(cx); m[i * w + ncol + 1] = md(cy);
        }
        int[] pivrow = new int[ncol]; Arrays.fill(pivrow, -1); int pr = 0;
        for (int c = 0; c < ncol && pr < nb; c++) {
            int sel = -1; for (int r = pr; r < nb; r++) if (m[r * w + c] != 0) { sel = r; break; }
            if (sel < 0) continue;
            if (sel != pr) for (int k = 0; k < w; k++) { long t = m[sel * w + k]; m[sel * w + k] = m[pr * w + k]; m[pr * w + k] = t; }
            int b = pr * w; long inv = pw(m[b + c], P - 2);
            for (int k = c; k < w; k++) m[b + k] = m[b + k] * inv % P;
            for (int r = 0; r < nb; r++) {
                if (r == pr) continue; int q = r * w; long f = m[q + c]; if (f == 0) continue;
                for (int k = c; k < w; k++) if (m[b + k] != 0) m[q + k] = (m[q + k] + (P - f) * m[b + k]) % P;
            }
            pivrow[c] = pr++;
        }
        for (int r = pr; r < nb; r++) if (m[r * w + ncol] != 0 || m[r * w + ncol + 1] != 0) throw new IllegalStateException("contradiction");
        String[] out = {"?", "?"}; String[] tg = {"SHOVEL", "X"};
        for (int t = 0; t < 2; t++) {
            Integer id = ids.get(tg[t]); if (id == null) continue;
            int q = find(id); long ofx = fx, ofy = fy, vx = 0, vy = 0;
            if (q != 0) {
                int c = col[q]; if (c < 0 || pivrow[c] < 0) continue;
                int row = pivrow[c] * w; boolean ok = true;
                for (int k = 0; k < ncol; k++) if (k != c && m[row + k] != 0) { ok = false; break; }
                if (!ok) continue;
                vx = m[row + ncol]; vy = m[row + ncol + 1]; if (vx > P / 2) vx -= P; if (vy > P / 2) vy -= P;
            }
            out[t] = (vx + ofx) + "," + (vy + ofy);
        }
        return out;
    }

    static int envInt(String k, int d) { try { return Integer.parseInt(System.getenv(k)); } catch (Exception e) { return d; } }

    public static void main(String[] args) throws Exception {
        String text = Files.readString(Path.of(args.length > 0 ? args[0] : "input.txt"));
        if (System.getenv("AOC_BENCH") != null) {
            int wu = envInt("AOC_BENCH_WARMUP", 20), n = envInt("AOC_BENCH_N", 100);
            String[] first = solve(text); for (int i = 1; i < wu; i++) first = solve(text);
            long[] ts = new long[n]; long sum = 0;
            for (int i = 0; i < n; i++) { long t0 = System.nanoTime(); String[] r = solve(text); ts[i] = System.nanoTime() - t0; sum += ts[i]; if (!Arrays.equals(r, first)) throw new IllegalStateException("réponse instable"); }
            Arrays.sort(ts);
            System.out.println(first[0]); System.out.println(first[1]);
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n", ts[n / 2], ts[0], ts[n - 1], sum / n, n, wu);
        } else { String[] r = solve(text); System.out.println(r[0]); System.out.println(r[1]); }
    }
}
