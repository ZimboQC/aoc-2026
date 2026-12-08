// Jour 8 — Word Pass, port Java (même algorithme que best.py : remontée de la position vers le seed).
// Usage : java Solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, après réchauffement du JIT)
import java.nio.file.*;
import java.util.*;

public class Solve {
    static final long OFFSET = 100_000_000_000_000L;

    static long isqrt(long x) {
        long r = (long) Math.sqrt((double) x);
        while (r * r > x) r--;
        while ((r + 1) * (r + 1) <= x) r++;
        return r;
    }
    static char letter(String seed, long p) {
        long l0 = seed.length();
        while (p >= l0) {
            long q = p - l0;
            long k = (isqrt(8 * q + 1) - 1) / 2 + 1; // T(k-1) <= p < T(k)
            long j = p - (l0 + (k - 1) * k / 2);
            p = 2 * k - 2 - j;
        }
        return seed.charAt((int) p);
    }
    static String[] solve(String text) {
        List<String> v = new ArrayList<>();
        for (String l : text.split("\n"))
            if (!l.isBlank()) v.add(l.substring(l.indexOf(':') + 1).trim());
        String seed = v.get(0);
        long st = Long.parseLong(v.get(1)), n = Long.parseLong(v.get(2));
        String[] out = new String[2];
        for (int part = 0; part < 2; part++) {
            long b = st - 1 + (part == 1 ? OFFSET : 0);
            StringBuilder sb = new StringBuilder();
            for (long i = 0; i < n; i++) sb.append(letter(seed, b + i));
            out[part] = sb.toString();
        }
        return out;
    }
    public static void main(String[] args) throws Exception {
        String text = Files.readString(Path.of(args.length > 0 ? args[0] : "input.txt"));
        if (System.getenv("AOC_BENCH") != null) {
            int wu = Integer.parseInt(Optional.ofNullable(System.getenv("AOC_BENCH_WARMUP")).orElse("20"));
            int n = Integer.parseInt(Optional.ofNullable(System.getenv("AOC_BENCH_N")).orElse("100"));
            String[] first = solve(text);
            for (int i = 0; i < wu; i++) first = solve(text);
            long[] ts = new long[n]; long sum = 0;
            for (int i = 0; i < n; i++) {
                long t0 = System.nanoTime();
                String[] r = solve(text);
                ts[i] = System.nanoTime() - t0; sum += ts[i];
                if (!Arrays.equals(r, first)) { System.err.println("réponse instable"); System.exit(1); }
            }
            Arrays.sort(ts);
            System.out.println(first[0] + "\n" + first[1]);
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n",
                    ts[n / 2], ts[0], ts[n - 1], sum / n, n, wu);
        } else {
            String[] r = solve(text);
            System.out.println(r[0] + "\n" + r[1]);
        }
    }
}
