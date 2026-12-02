"""AoC 2026 jour 2 — Fulminating Farmland.

Ruban infini « roygbv » ; le robot part sur r (indice 0).
Partie 1 : distance jusqu'au prochain point de la couleur t depuis pos = ((t - pos - 1) mod 6) + 1.
Partie 2 : le glouton « toujours le plus long saut » ne dépend que des compteurs par couleur.
  Tant qu'il reste la couleur courante, le meilleur saut est 6 (même couleur) : on la vide d'un coup.
  Ensuite on saute vers la couleur restante la plus loin (d = 5, 4, …, 1) et on recommence.
  Chaque couleur est vidée une seule fois : au plus 6 transitions, donc O(n) pour compter + O(1).
"""
import sys

C = "roygbv"
IDX = {c: i for i, c in enumerate(C)}

def parse(text):
    prog = "".join(text.split())          # tolère retours de ligne / espaces
    bad = set(prog) - set(C)
    if bad:
        raise ValueError(f"couleurs inconnues : {sorted(bad)}")
    return prog

def part1(prog):
    pos = tot = 0
    for ch in prog:
        t = IDX[ch]
        tot += (t - pos - 1) % 6 + 1
        pos = t
    return tot

def part2(prog):
    cnt = [prog.count(c) for c in C]
    pos = tot = 0
    while True:
        tot += 6 * cnt[pos]; cnt[pos] = 0       # vider la couleur courante (sauts de 6)
        for d in range(5, 0, -1):               # couleur restante la plus éloignée
            t = (pos + d) % 6
            if cnt[t]:
                tot += d; cnt[t] -= 1; pos = t
                break
        else:
            return tot

if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "5000"))
        n = int(os.environ.get("AOC_BENCH_N", "5000"))
        p1 = p2 = None
        for _ in range(warmup):
            prog = parse(text); p1, p2 = part1(prog), part2(prog)
        first = (p1, p2)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            prog = parse(text); p1, p2 = part1(prog), part2(prog)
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
        prog = parse(text)
        print(part1(prog)); print(part2(prog))
