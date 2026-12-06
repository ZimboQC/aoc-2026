// Jour 6 — Obscured Airfield, en Java (port de best.py).
// Usage : java Solve FICHIER [ex]   (2e argument = paramètres de l'exemple pour la partie 2)
// Grille dépliée une fois depuis un coin, centre = (k/2, k/2), puis 8 orientations.
// AOC_BENCH=1 : calcul seul (lecture des lignes comprise), réchauffé, médiane sur stderr.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static final int[][] MATS = {{1,0,0,1},{0,-1,1,0},{-1,0,0,-1},{0,1,-1,0},
                                 {1,0,0,-1},{-1,0,0,1},{0,1,1,0},{0,-1,-1,0}};

    static RuntimeException die(String m) { return new IllegalStateException(m); }

    static String[] solve(byte[] s, boolean ex) {
        int n = s.length;
        int[] edges = new int[16];
        int ne = 0, maxid = 0, i = 0;
        while (i < n) {
            while (i < n && (s[i] < '0' || s[i] > '9')) i++;
            if (i >= n) break;
            int a = 0; while (i < n && s[i] >= '0' && s[i] <= '9') a = a * 10 + (s[i++] - '0');
            if (i >= n || s[i] != '-') throw die("tiret attendu");
            i++;
            for (;;) {
                int b = 0; while (i < n && s[i] >= '0' && s[i] <= '9') b = b * 10 + (s[i++] - '0');
                if (ne + 2 > edges.length) edges = Arrays.copyOf(edges, edges.length * 2);
                edges[ne++] = a; edges[ne++] = b;
                maxid = Math.max(maxid, Math.max(a, b));
                if (i < n && s[i] == ',') { i++; continue; }
                break;
            }
        }
        int m = maxid + 1;
        int[] adj = new int[m * 4];
        byte[] deg = new byte[m];
        boolean[] present = new boolean[m];
        int nodes = 0;
        for (int e = 0; e < ne; e += 2) {
            int a = edges[e], b = edges[e + 1];
            if (!present[a]) { present[a] = true; nodes++; }
            if (!present[b]) { present[b] = true; nodes++; }
            boolean dup = false;
            for (int t = 0; t < deg[a]; t++) if (adj[a * 4 + t] == b) dup = true;
            if (dup) continue;
            if (deg[a] == 4 || deg[b] == 4) throw die("degré > 4");
            adj[a * 4 + deg[a]++] = b; adj[b * 4 + deg[b]++] = a;
        }
        int k = 0; while ((k + 1) * (k + 1) <= nodes) k++;
        if (k * k != nodes || k < 2) throw die("pas un carré");
        int c = -1;
        for (int u = 0; u < m; u++) if (present[u] && deg[u] == 2) { c = u; break; }
        if (c < 0) throw die("pas de coin");
        int[] grid = new int[k * k];
        grid[0] = c; grid[1] = adj[c * 4];
        for (int j = 2; j < k; j++) {
            int prev = grid[j - 2], cur = grid[j - 1], nx = -1, cnt = 0;
            for (int t = 0; t < deg[cur]; t++) { int v = adj[cur * 4 + t]; if (v != prev && deg[v] < 4) { nx = v; cnt++; } }
            if (cnt != 1) throw die("bord ambigu");
            grid[j] = nx;
        }
        for (int r = 1; r < k; r++) for (int j = 0; j < k; j++) {
            int up = grid[(r - 1) * k + j];
            int b1 = j > 0 ? grid[(r - 1) * k + j - 1] : -1;
            int b2 = j + 1 < k ? grid[(r - 1) * k + j + 1] : -1;
            int b3 = r >= 2 ? grid[(r - 2) * k + j] : -1;
            int nx = -1, cnt = 0;
            for (int t = 0; t < deg[up]; t++) { int v = adj[up * 4 + t]; if (v != b1 && v != b2 && v != b3) { nx = v; cnt++; } }
            if (cnt != 1) throw die("case ambiguë");
            grid[r * k + j] = nx;
        }
        if (k % 2 == 0) throw die("côté pair");
        int p1 = grid[(k / 2) * k + k / 2];
        int[] px = new int[m], py = new int[m];
        for (int r = 0; r < k; r++) for (int j = 0; j < k; j++) { px[grid[r * k + j]] = j; py[grid[r * k + j]] = r; }
        int[][] T = ex ? new int[][]{{11, 20}, {10, 22}, {12, 20}} : new int[][]{{47, 30}, {29, 59}, {56, 35}};
        int target = ex ? 7 : 2026;
        if (target >= m || !present[target] || !present[1] || !present[2] || !present[3]) throw die("lumière manquante");
        String sol = null;
        for (int[] M : MATS) {
            int a = M[0], b = M[1], cc = M[2], d = M[3];
            int tx = T[0][0] - (a * px[1] + b * py[1]), ty = T[0][1] - (cc * px[1] + d * py[1]);
            boolean ok = true;
            for (int q = 2; q <= 3; q++)
                if (a * px[q] + b * py[q] + tx != T[q - 1][0] || cc * px[q] + d * py[q] + ty != T[q - 1][1]) ok = false;
            if (ok) {
                String s2 = (a * px[target] + b * py[target] + tx) + "," + (cc * px[target] + d * py[target] + ty);
                if (sol != null && !sol.equals(s2)) throw die("orientation non unique");
                sol = s2;
            }
        }
        if (sol == null) throw die("aucune orientation");
        return new String[]{Integer.toString(p1), sol};
    }

    static int parseEnv(String k, int def) {
        try { return Integer.parseInt(System.getenv(k)); } catch (Exception e) { return def; }
    }

    public static void main(String[] args) throws IOException {
        byte[] text = Files.readAllBytes(Path.of(args.length > 0 ? args[0] : "input.txt"));
        boolean ex = args.length > 1;
        if (System.getenv("AOC_BENCH") != null) {
            int warmup = parseEnv("AOC_BENCH_WARMUP", 200), n = parseEnv("AOC_BENCH_N", 500);
            String[] ans = null;
            for (int i = 0; i < warmup; i++) ans = solve(text, ex);
            String f1 = ans[0], f2 = ans[1];
            long[] times = new long[n];
            for (int i = 0; i < n; i++) {
                long t0 = System.nanoTime();
                ans = solve(text, ex);
                times[i] = System.nanoTime() - t0;
                if (!ans[0].equals(f1) || !ans[1].equals(f2)) throw die("réponse instable");
            }
            Arrays.sort(times);
            long sum = 0; for (long t : times) sum += t;
            System.out.println(f1); System.out.println(f2);
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n",
                times[n / 2], times[0], times[n - 1], sum / n, n, warmup);
            return;
        }
        String[] ans = solve(text, ex);
        System.out.println(ans[0]); System.out.println(ans[1]);
    }
}
