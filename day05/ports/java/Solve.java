// AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en Java.
// Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un chiffre chacun), [oct], [bksp],
// calculés en entier, chiffre par chiffre. Partie 1 : valeurs distinctes en ≤ 3 pressions
// (BFS par couches, sans plafond). Partie 2 : BFS sur 0..9999, un bouton qui dépasserait
// 9999 ne fait rien.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Solve {
    static final int APP = 0, MUL = 1, DIV = 2, REP = 3, OCT = 4, BKSP = 5;

    static long[][] parse(String s) { // {kind, a, b}
        String[] toks = s.split("\\[");
        long[][] bt = new long[toks.length - 1][];
        for (int i = 1; i < toks.length; i++) {
            String t = toks[i].substring(0, toks[i].indexOf(']'));
            long[] b;
            if (t.equals("oct")) b = new long[] {OCT, 0, 0};
            else if (t.equals("bksp")) b = new long[] {BKSP, 0, 0};
            else if (t.charAt(0) == '*') b = new long[] {MUL, Long.parseLong(t.substring(1)), 0};
            else if (t.charAt(0) == '/') b = new long[] {DIV, Long.parseLong(t.substring(1)), 0};
            else if (t.contains("->")) {
                if (t.length() != 4) throw new IllegalArgumentException("remplacement à un chiffre seulement");
                b = new long[] {REP, t.charAt(0) - '0', t.charAt(3) - '0'};
            } else {
                long k = 1; for (int j = 0; j < t.length(); j++) k *= 10;
                b = new long[] {APP, Long.parseLong(t), k};
            }
            bt[i - 1] = b;
        }
        return bt;
    }

    static long press(long v, long[] b) {
        long r = 0, place = 1;
        switch ((int) b[0]) {
            case APP: return v == 0 ? b[1] : v * b[2] + b[1];
            case MUL: return v * b[1];
            case DIV: return v / b[1];
            case BKSP: return v / 10;
            case OCT: do { r += (v % 8) * place; place *= 10; v /= 8; } while (v != 0); return r;
            default: do { long d = v % 10; if (d == b[1]) d = b[2]; r += d * place; place *= 10; v /= 10; } while (v != 0); return r;
        }
    }

    static long[] solve(String s) {
        long[][] bt = parse(s);
        long[] seen = new long[1 + bt.length * (1 + bt.length * (1 + bt.length))];
        int m = 1, lo = 0;
        for (int k = 0; k < 3; k++) {
            int hi = m;
            for (int i = lo; i < hi; i++)
                for (long[] b : bt) {
                    long w = press(seen[i], b); boolean f = false;
                    for (int t = 0; t < m; t++) if (seen[t] == w) { f = true; break; }
                    if (!f) seen[m++] = w;
                }
            lo = hi;
        }
        long p1 = 0; for (int i = 0; i < m; i++) p1 += seen[i];
        boolean[] vis = new boolean[10000]; int[] q = new int[10000];
        int qh = 0, qt = 0; q[qt++] = 0; vis[0] = true; long p2 = 0;
        while (qh < qt) {
            int v = q[qh++]; p2 += v;
            for (long[] b : bt) {
                long w = press(v, b);
                if (w <= 9999 && !vis[(int) w]) { vis[(int) w] = true; q[qt++] = (int) w; }
            }
        }
        return new long[] {p1, p2};
    }

    static int parseEnv(String k, int def) {
        try { return Integer.parseInt(System.getenv(k)); } catch (Exception e) { return def; }
    }

    public static void main(String[] args) throws IOException {
        String text = Files.readString(Path.of(args.length > 0 ? args[0] : "input.txt"));
        if (System.getenv("AOC_BENCH") != null) {
            int warmup = parseEnv("AOC_BENCH_WARMUP", 50), n = parseEnv("AOC_BENCH_N", 200);
            long[] ans = null;
            for (int i = 0; i < warmup; i++) ans = solve(text);
            long f1 = ans[0], f2 = ans[1];
            long[] times = new long[n];
            for (int i = 0; i < n; i++) {
                long t0 = System.nanoTime();
                ans = solve(text);
                times[i] = System.nanoTime() - t0;
                if (ans[0] != f1 || ans[1] != f2) throw new IllegalStateException("réponse instable");
            }
            Arrays.sort(times);
            long sum = 0; for (long t : times) sum += t;
            System.out.println(f1); System.out.println(f2);
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n",
                times[n / 2], times[0], times[n - 1], sum / n, n, warmup);
            return;
        }
        long[] ans = solve(text);
        System.out.println(ans[0]); System.out.println(ans[1]);
    }
}
