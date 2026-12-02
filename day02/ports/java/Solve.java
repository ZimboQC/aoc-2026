// AoC 2026 jour 2 — Fulminating Farmland, en Java.
// Une passe : partie 1 (distance modulo 6) + compteurs ; partie 2 : glouton par couleurs.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static final byte[] COL = new byte[256];
    static {
        Arrays.fill(COL, (byte) -1);
        String c = "roygbv";
        for (int i = 0; i < 6; i++) COL[c.charAt(i)] = (byte) i;
    }

    static long[] solve(byte[] data) {
        long[] cnt = new long[6];
        int pos = 0;
        long tot = 0;
        for (byte b : data) {
            int t = COL[b & 0xFF];
            if (t < 0) continue;
            tot += (t - pos + 5) % 6 + 1;
            pos = t;
            cnt[t]++;
        }
        long p1 = tot;
        pos = 0;
        tot = 0;
        while (true) {
            tot += 6 * cnt[pos];
            cnt[pos] = 0;
            boolean moved = false;
            for (int d = 5; d >= 1; d--) {
                int t = (pos + d) % 6;
                if (cnt[t] > 0) { tot += d; cnt[t]--; pos = t; moved = true; break; }
            }
            if (!moved) return new long[] { p1, tot };
        }
    }

    static int parseEnv(String key, int def) {
        String s = System.getenv(key);
        return (s == null || s.isEmpty()) ? def : Integer.parseInt(s);
    }

    static void bench(byte[] data) {
        int warmup = parseEnv("AOC_BENCH_WARMUP", 5000);
        int n = parseEnv("AOC_BENCH_N", 5000);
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
