#!/usr/bin/env python3
"""Jour 8 — Word Pass : solution finale (phase B, révision de solve_a.py / solve_b.py).

Usage : python3 best.py [fichier]     (input.txt par défaut)
Imprime le mot de passe de la partie 1 puis celui de la partie 2 (départ + 100 000 000 000 000).

La chaîne n'est jamais construite, ni pour la partie 1 ni pour la partie 2.
Avec L0 = len(seed), après l'étape k la chaîne mesure T(k) = L0 + k(k+1)/2.
L'étape k recopie, inversées, les lettres d'index k-1 … 2k-2 (index 0) aux index T(k-1) … T(k)-1.
Donc la lettre d'index p ≥ L0 a été écrite par l'étape k = le plus petit k tel que T(k) > p ;
avec j = p - T(k-1) (sa place dans le bloc écrit), c'est une copie de la lettre d'index
(k-1) + (k-1-j) = 2k-2-j. On recommence jusqu'à tomber dans le seed (p < L0).
k se calcule exactement : m = (isqrt(8q+1) - 1) // 2 est le plus grand m tel que m(m+1)/2 ≤ q
(q = p - L0), et k = m + 1. Comme la source (≤ 2k-2) est environ √(8p), p fond très vite :
1e14 → ~2,8e7 → ~1,5e4 → ~350 → … (une dizaine de tours par lettre au plus).
"""
import sys
from math import isqrt

OFFSET = 100_000_000_000_000


def parse(text):
    lines = [l for l in text.splitlines() if l.strip()]
    seed = lines[0].split(":", 1)[1].strip()
    start = int(lines[1].split(":", 1)[1])
    length = int(lines[2].split(":", 1)[1])
    return seed, start, length


def letter(seed, p):
    """Lettre d'index p (0-indexé) de la chaîne étendue à l'infini."""
    L0 = len(seed)
    while p >= L0:
        q = p - L0
        k = (isqrt(8 * q + 1) - 1) // 2 + 1      # T(k-1) ≤ p < T(k)
        j = p - (L0 + (k - 1) * k // 2)
        p = 2 * k - 2 - j
    return seed[p]


def password(seed, start, length):
    return "".join(letter(seed, start - 1 + i) for i in range(length))


def solve(text):
    seed, start, length = parse(text)
    return password(seed, start, length), password(seed, start + OFFSET, length)


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "20"))
        n = int(os.environ.get("AOC_BENCH_N", "100"))
        first = None
        for _ in range(warmup):
            first = solve(text)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            res = solve(text)
            times.append(time.perf_counter_ns() - t0)
            if res != first:
                raise SystemExit("réponse instable")
        print(first[0]); print(first[1])
        print(
            f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
            f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
            file=sys.stderr,
        )
    else:
        p1, p2 = solve(text)
        print(p1); print(p2)
