// AoC 2026 jour 3 — Foggy Forest, en Java.
// Paires d'arbres (p, q) avec v = q − p = (a, b), a > 0, b ≥ 0 : vecteur d'arête canonique.
// Coins p, q, q + rot(v), p + rot(v), rot(a, b) = (−b, a). Partie 1 : b = 0 ; partie 2 : tous.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static int H, W;
    static boolean[] grid;

    static boolean tree(int r, int c) {
        return r >= 0 && r < H && c >= 0 && c < W && grid[r * W + c];
    }

    static long[] solve(byte[] data) {
        int h = 0, w = 0, cur = 0;
        for (byte ch : data) {
            if (ch == '\n') { if (cur > 0) { if (cur > w) w = cur; h++; } cur = 0; }
            else if (ch != '\r') cur++;
        }
        if (cur > 0) { if (cur > w) w = cur; h++; }
        H = h; W = w; grid = new boolean[h * w];
        int[] tr = new int[h * w + 1], tc = new int[h * w + 1];
        int nt = 0, r = 0, c = 0;
        for (byte ch : data) {
            if (ch == '\n') { if (c > 0) r++; c = 0; continue; }
            if (ch == '\r') continue;
            if (ch == '#') { grid[r * w + c] = true; tr[nt] = r; tc[nt] = c; nt++; }
            c++;
        }
        long p1 = 0, p2 = 0;
        for (int x = 0; x < nt; x++) {
            int pr = tr[x], pc = tc[x];
            for (int y = x + 1; y < nt; y++) {
                int a = tr[y] - pr, b = tc[y] - pc;
                if (a <= 0 || b < 0) continue;
                if (tree(tr[y] - b, tc[y] + a) && tree(pr - b, pc + a)) { p2++; if (b == 0) p1++; }
            }
        }
        return new long[] {p1, p2};
    }

    static int parseEnv(String k, int def) {
        try { return Integer.parseInt(System.getenv(k)); } catch (Exception e) { return def; }
    }

    static void bench(byte[] data) {
        int warmup = parseEnv("AOC_BENCH_WARMUP", 50);
        int n = parseEnv("AOC_BENCH_N", 200);
        long[] ans = null;
        for (int i = 0; i < warmup; i++) ans = solve(data);
        long f1 = ans[0], f2 = ans[1];
        long[] times = new long[n];
        for (int i = 0; i < n; i++) {
            long t0 = System.nanoTime();
            ans = solve(data);
            times[i] = System.nanoTime() - t0;
            if (ans[0] != f1 || ans[1] != f2) throw new IllegalStateException("réponse instable");
        }
        Arrays.sort(times);
        long sum = 0;
        for (long t : times) sum += t;
        System.out.println(f1);
        System.out.println(f2);
        System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n",
            times[n / 2], times[0], times[n - 1], sum / n, n, warmup);
    }

    public static void main(String[] args) throws IOException {
        byte[] data = Files.readAllBytes(Path.of(args.length > 0 ? args[0] : "input.txt"));
        if (System.getenv("AOC_BENCH") != null) { bench(data); return; }
        long[] ans = solve(data);
        System.out.println(ans[0]);
        System.out.println(ans[1]);
    }
}
