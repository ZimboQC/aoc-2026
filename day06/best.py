#!/usr/bin/env python3
"""Jour 6 — Obscured Airfield : solution finale (phase B, révision de solve_a.py).

Usage : python3 best.py [fichier] [ex]
  fichier : input.txt par défaut ; un 2e argument (n'importe lequel) = paramètres de l'exemple
  de l'énoncé pour la partie 2 (1→(11,20), 2→(10,22), 3→(12,20), lumière 7) au lieu de ceux
  de notre énoncé (1→(47,30), 2→(29,59), 3→(56,35), lumière 2026).
Imprime la partie 1 puis la partie 2.

Une seule reconstruction de la grille, en O(n) :
  1. un coin c (degré 2 ; on prend le plus petit ID pour être déterministe) et ses deux voisins
     a et b : c est en (0,0), a en (1,0), b en (0,1) ;
  2. rangée 0 : on longe le bord depuis c par a ; le suivant d'un nœud du bord est son voisin
     de degré < 4 qui n'est pas le précédent (le voisin vers l'intérieur est de degré 4) ;
  3. rangée r ≥ 1 : la case (r, j) est le seul voisin de (r−1, j) qui n'est ni (r−2, j), ni
     (r−1, j−1), ni (r−1, j+1). Chaque case est contrôlée (exactement un candidat).
Partie 1 : la case (k//2, k//2) (k impair, sinon pas de centre exact).
Partie 2 : x = colonne, y = rangée ; on essaie les 8 matrices orthogonales entières, la lumière 1
fixe la translation, 2 et 3 contrôlent ; une seule orientation doit convenir.
"""
import sys

OURS = ({1: (47, 30), 2: (29, 59), 3: (56, 35)}, 2026)
EXAMPLE = ({1: (11, 20), 2: (10, 22), 3: (12, 20)}, 7)
MATS = [(1, 0, 0, 1), (0, -1, 1, 0), (-1, 0, 0, -1), (0, 1, -1, 0),
        (1, 0, 0, -1), (-1, 0, 0, 1), (0, 1, 1, 0), (0, -1, -1, 0)]


def parse(text):
    g = {}
    for line in text.split():
        a, rest = line.split("-")
        a = int(a)
        ga = g.setdefault(a, [])
        for x in map(int, rest.split(",")):
            if x not in ga:
                ga.append(x)
                g.setdefault(x, []).append(a)
    return g


def unfold(g, corner=None):
    """Rend la grille k × k (liste de rangées d'ID). corner : coin de départ (par défaut le plus
    petit ID de degré 2 ; l'animation en choisit un autre)."""
    n = len(g)
    k = int(round(n ** 0.5))
    assert k * k == n and k >= 2, "pas un carré"
    c = corner if corner is not None else min(u for u in g if len(g[u]) == 2)
    assert len(g[c]) == 2, "le départ doit être un coin"
    a, b = g[c]
    row = [c, a]
    while len(row) < k:
        prev, cur = row[-2], row[-1]
        nxt = [v for v in g[cur] if v != prev and len(g[v]) < 4]
        assert len(nxt) == 1, "bord ambigu"
        row.append(nxt[0])
    assert len(g[row[-1]]) == 2, "la rangée 0 ne finit pas sur un coin"
    grid = [row]
    for r in range(1, k):
        up = grid[r - 1]
        up2 = grid[r - 2] if r >= 2 else None
        new = []
        for j in range(k):
            ban = {up[j - 1] if j else None, up[j + 1] if j + 1 < k else None,
                   up2[j] if up2 else None}
            nx = [v for v in g[up[j]] if v not in ban]
            assert len(nx) == 1, f"case ({r},{j}) ambiguë"
            new.append(nx[0])
        grid.append(new)
    return grid


def part1(grid):
    k = len(grid)
    assert k % 2 == 1, "côté pair : pas de centre exact"
    return grid[k // 2][k // 2]


def part2(grid, params=OURS):
    T, target = params
    pos = {u: (x, y) for y, row in enumerate(grid) for x, u in enumerate(row)}
    sols = set()
    for a, b, c, d in MATS:
        def M(p):
            return a * p[0] + b * p[1], c * p[0] + d * p[1]
        m1 = M(pos[1])
        tx, ty = T[1][0] - m1[0], T[1][1] - m1[1]
        if all((M(pos[i])[0] + tx, M(pos[i])[1] + ty) == T[i] for i in (2, 3)):
            q = M(pos[target])
            sols.add((q[0] + tx, q[1] + ty))
    assert len(sols) == 1, f"orientation non unique : {sols}"
    x, y = sols.pop()
    return f"{x},{y}"


def solve(text, params=OURS):
    grid = unfold(parse(text))
    return part1(grid), part2(grid, params)


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    params = EXAMPLE if len(sys.argv) > 2 else OURS
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "20"))
        n = int(os.environ.get("AOC_BENCH_N", "100"))
        first = None
        for _ in range(warmup):
            first = solve(text, params)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            res = solve(text, params)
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
        p1, p2 = solve(text, params)
        print(p1); print(p2)
