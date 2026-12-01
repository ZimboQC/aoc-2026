"""AoC 2026 jour 1 — Dusty Shed. Comptage des IDs (Counter), O(n + k log k)."""
import sys
from collections import Counter
from math import prod

def counts(text):
    return Counter(int(x) for x in text.split())

def part1(c):  # produit des 3 IDs les plus fréquents
    return prod(v for v, _ in sorted(c.items(), key=lambda kv: -kv[1])[:3])

def part2(c):  # produit des 3 IDs les moins fréquents
    return prod(v for v, _ in sorted(c.items(), key=lambda kv: kv[1])[:3])

if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "5000"))
        n = int(os.environ.get("AOC_BENCH_N", "5000"))
        p1 = p2 = None
        for _ in range(warmup):
            c = counts(text); p1, p2 = part1(c), part2(c)
        first = (p1, p2)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            c = counts(text); p1, p2 = part1(c), part2(c)
            times.append(time.perf_counter_ns() - t0)
            if (p1, p2) != first:
                raise SystemExit("réponse instable")
        print(first[0]); print(first[1])
        print(
            f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
            f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
            file=sys.stderr,
        )
    else:
        c = counts(text)
        print(part1(c)); print(part2(c))
