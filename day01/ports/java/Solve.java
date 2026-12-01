// AoC 2026 jour 1 — Dusty Shed, en Java. Tableau indexé par ID.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static final int MAXID = 100_000;
    static final int[] cnt = new int[MAXID];
    static int hi = 0;

    static long pick3(boolean most) {
        int u0 = -1, u1 = -1;
        long prod = 1;
        for (int k = 0; k < 3; k++) {
            int best = -1;
            for (int id = 0; id <= hi; id++) {
                if (cnt[id] == 0 || id == u0 || id == u1) continue;
                if (best < 0 || (most ? cnt[id] > cnt[best] : cnt[id] < cnt[best])) best = id;
            }
            if (k == 0) u0 = best;
            else if (k == 1) u1 = best;
            prod *= best;
        }
        return prod;
    }

    /** Parse un tampon déjà en mémoire, remplit cnt, retourne [partie1, partie2]. */
    static int span = MAXID;
    static long[] solve(byte[] data) {
        Arrays.fill(cnt, 0, span, 0);
        hi = 0;
        int v = 0;
        boolean in = false;
        for (int i = 0; i < data.length; i++) {
            int ch = data[i] & 0xFF;
            if (ch >= '0' && ch <= '9') {
                v = v * 10 + (ch - '0');
                in = true;
            } else if (in) {
                cnt[v]++;
                if (v > hi) hi = v;
                v = 0;
                in = false;
            }
        }
        if (in) {
            cnt[v]++;
            if (v > hi) hi = v;
        }
        span = hi + 1;
        return new long[] { pick3(true), pick3(false) };
    }

    static void bench(byte[] data) {
        int warmup = parseEnv("AOC_BENCH_WARMUP", 5000);
        int n = parseEnv("AOC_BENCH_N", 5000);
        long[] ans = null;
        for (int i = 0; i < warmup; i++) {
            ans = solve(data);
        }
        long first1 = ans[0], first2 = ans[1];
        long[] times = new long[n];
        for (int i = 0; i < n; i++) {
            long t0 = System.nanoTime();
            ans = solve(data);
            long t1 = System.nanoTime();
            times[i] = t1 - t0;
            if (ans[0] != first1 || ans[1] != first2) {
                throw new IllegalStateException("réponse instable pendant le banc d'essai");
            }
        }
        Arrays.sort(times);
        long med = times[n / 2];
        long min = times[0];
        long max = times[n - 1];
        long sum = 0;
        for (long t : times) sum += t;
        System.out.println(first1);
        System.out.println(first2);
        System.err.printf(
            "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n",
            med, min, max, sum / n, n, warmup);
    }

    static int parseEnv(String key, int def) {
        String s = System.getenv(key);
        return (s == null || s.isEmpty()) ? def : Integer.parseInt(s);
    }

    public static void main(String[] args) throws IOException {
        Path path = Path.of(args.length > 0 ? args[0] : "input.txt");
        byte[] data = Files.readAllBytes(path);
        if (System.getenv("AOC_BENCH") != null) {
            bench(data);
            return;
        }
        long[] ans = solve(data);
        System.out.println(ans[0]);
        System.out.println(ans[1]);
    }
}
