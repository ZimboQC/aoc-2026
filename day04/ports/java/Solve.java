// AoC 2026 jour 4 — Perilous Pier, en Java.
// Plus petit p tel que chaque colonne r (positions r, r+p, …) n'a qu'une couleur connue.
// Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static long period(byte[] s, int a, int b) { // s[a..b)
        int n = b - a;
        next:
        for (int p = 1; p <= n; p++) {
            for (int r = 0; r < p; r++) {
                byte c0 = 0;
                for (int i = a + r; i < b; i += p) {
                    byte ch = s[i];
                    if (ch == '?') continue;
                    if (c0 == 0) c0 = ch;
                    else if (ch != c0) continue next;
                }
            }
            return p;
        }
        return 0;
    }

    static long[] solve(byte[] data) {
        byte[] all = new byte[data.length];
        int m = 0, start = 0; long p1 = 0;
        for (int i = 0; i <= data.length; i++) {
            byte ch = i < data.length ? data[i] : (byte) '\n';
            if (ch == '\n' || ch == '\r' || ch == ' ') {
                if (m > start) p1 += period(all, start, m);
                start = m;
            } else all[m++] = ch;
        }
        return new long[] {p1, period(all, 0, m)};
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
