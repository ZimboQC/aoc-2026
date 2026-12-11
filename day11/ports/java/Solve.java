// Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
// Partie 2 : remontée du programme, ensemble des entrées possibles = union d'intervalles fermés triés.
import java.nio.file.*;
import java.util.*;

public class Solve {
    static final long NEG = -(1L << 60), POS = 1L << 60;
    static int np;
    static byte[] kind = new byte[4096], cop = new byte[4096];
    static long[] xs = new long[4096], ys = new long[4096];

    static void parse(String t) {
        np = 0;
        for (String line : t.split("\n")) {
            if (line.isBlank()) continue;
            byte c = 0; long y = 0;
            int i = line.indexOf(" if acc ");
            if (i >= 0) {
                String[] p = line.substring(i + 8).trim().split("\\s+");
                c = (byte) p[0].charAt(0); y = Long.parseLong(p[1]);
                line = line.substring(0, i);
            }
            String rhs = line.split("=", 2)[1].trim();
            if (rhs.startsWith("acc +")) { kind[np] = '+'; xs[np] = Long.parseLong(rhs.substring(5).trim()); }
            else { kind[np] = '-'; xs[np] = Long.parseLong(rhs.split("\\s+")[0]); }
            cop[np] = c; ys[np] = y; np++;
        }
    }

    static long part1() {
        long acc = 2026;
        for (int i = 0; i < np; i++) {
            if (cop[i] == '<' && !(acc < ys[i])) continue;
            if (cop[i] == '>' && !(acc > ys[i])) continue;
            acc = kind[i] == '+' ? acc + xs[i] : xs[i] - acc;
        }
        return acc;
    }

    // intervalles stockés dans deux tableaux parallèles
    static long[] lo = new long[1 << 20], hi = new long[1 << 20];
    static long[] tlo = new long[1 << 21], thi = new long[1 << 21];
    static long[] keys = new long[1 << 21];

    static int norm(int m) {
        int w = 0;
        for (int i = 0; i < m; i++) if (tlo[i] <= thi[i]) { tlo[w] = tlo[i]; thi[w] = thi[i]; w++; }
        // tri par lo : clé = (lo décalé) << 21 | index, valeurs distinctes de lo possibles -> trier paires
        Long[] idx = null;
        sortPairs(w);
        int k = 0;
        for (int i = 0; i < w; i++) {
            if (k > 0 && tlo[i] <= hi[k - 1] + 1) { if (thi[i] > hi[k - 1]) hi[k - 1] = thi[i]; }
            else { lo[k] = tlo[i]; hi[k] = thi[i]; k++; }
        }
        if (idx != null) return k;
        return k;
    }

    static void sortPairs(int n) {
        // tri fusion sur indices via clé empaquetée impossible (lo sur 64 bits) : tri d'objets évité, tri rapide par indices
        Integer[] order = new Integer[n];
        for (int i = 0; i < n; i++) order[i] = i;
        Arrays.sort(order, (a, b) -> Long.compare(tlo[a], tlo[b]));
        long[] a = new long[n], b = new long[n];
        for (int i = 0; i < n; i++) { a[i] = tlo[order[i]]; b[i] = thi[order[i]]; }
        System.arraycopy(a, 0, tlo, 0, n); System.arraycopy(b, 0, thi, 0, n);
    }

    static long part2() {
        int n = 1; lo[0] = 2026; hi[0] = 2026;
        for (int i = np - 1; i >= 0; i--) {
            long tl, th, sl, sh;
            if (cop[i] == '<') { tl = NEG; th = ys[i] - 1; sl = ys[i]; sh = POS; }
            else { tl = ys[i] + 1; th = POS; sl = NEG; sh = ys[i]; }
            int m = 0;
            for (int j = 0; j < n; j++) {
                long pa, pb;
                if (kind[i] == '+') { pa = lo[j] - xs[i]; pb = hi[j] - xs[i]; }
                else { pa = xs[i] - hi[j]; pb = xs[i] - lo[j]; }
                if (cop[i] != 0) { pa = Math.max(pa, tl); pb = Math.min(pb, th); }
                tlo[m] = pa; thi[m] = pb; m++;
            }
            if (cop[i] != 0) {
                for (int j = 0; j < n; j++) { tlo[m] = Math.max(lo[j], sl); thi[m] = Math.min(hi[j], sh); m++; }
            }
            n = norm(m);
        }
        long tot = 0;
        for (int j = 0; j < n; j++) {
            if (lo[j] <= NEG || hi[j] >= POS) throw new RuntimeException("preimage infinie");
            tot += hi[j] - lo[j] + 1;
        }
        return tot;
    }

    static long[] solve(String t) { parse(t); return new long[]{part1(), part2()}; }

    public static void main(String[] args) throws Exception {
        String text = Files.readString(Path.of(args.length > 0 ? args[0] : "input.txt"));
        long[] r = solve(text);
        String bench = System.getenv("AOC_BENCH");
        if (bench != null) {
            String[] p = bench.split(",");
            int warm = Integer.parseInt(p[0].trim()), it = Integer.parseInt(p[1].trim());
            for (int i = 0; i < warm; i++) if (!Arrays.equals(solve(text), r)) throw new RuntimeException("instable");
            long[] ts = new long[it]; long sum = 0;
            for (int i = 0; i < it; i++) {
                long t0 = System.nanoTime();
                long[] q = solve(text);
                ts[i] = System.nanoTime() - t0;
                if (!Arrays.equals(q, r)) throw new RuntimeException("instable");
                sum += ts[i];
            }
            Arrays.sort(ts);
            long med = it % 2 == 1 ? ts[it / 2] : (ts[it / 2 - 1] + ts[it / 2]) / 2;
            System.err.printf("BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d%n", med, ts[0], ts[it - 1], sum / it, it, warm);
        }
        System.out.println(r[0]);
        System.out.println(r[1]);
    }
}
