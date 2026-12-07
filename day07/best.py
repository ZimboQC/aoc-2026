#!/usr/bin/env python3
"""Jour 7 — Lava Flows : solution finale (phase B, révision de solve_a.py / solve_b.py).

Usage : python3 best.py [fichier]     (input.txt par défaut)
Imprime la partie 1 (SHOVEL) puis la partie 2 (X), « x,y » ; « ? » si le lieu est absent
ou n'est pas déterminé par les instructions (cas de l'exemple de l'énoncé pour X).

Chaque instruction est une équation linéaire, la même pour x et pour y :
  « N is at a,b »          N − O = (a,b)          (O = origine, nœud spécial « @ »)
  « N is dx,dy from S »    N − S = (dx,dy)
  « N is between A and B » 2N − A − B = 0
Un lieu défini plusieurs fois donne simplement plusieurs équations (aucune n'écrase l'autre).

  1. Les équations à deux termes (« at » et « from ») sont des différences : un union-find
     pondéré les absorbe toutes, chaque lieu devient « racine de sa classe + décalage entier »
     (une contradiction entre deux définitions = erreur). 894 noms → 440 classes.
  2. Restent les 341 « between », réécrites sur les racines : une élimination de Gauss–Jordan
     exacte (Fraction), avec deux seconds membres (x et y) puisque les coefficients sont les mêmes.
  3. Un lieu est déterminé si sa racine est l'origine, ou une colonne pivot dont la ligne réduite
     ne touche aucune variable libre. Sinon : « ? ».
Pourquoi : la propagation « une seule inconnue par équation » (la nuit, solve_a.py) bloque, car X
n'apparaît que dans « FRJKTS is −112,−25 from X » et FRJKTS n'est fixé que par le système entier.
"""
import sys
from fractions import Fraction as Fr

ORIGIN = "@"
STATS = {}  # rempli par solve() : classes, betweens, pivots (pour l'animation et les notes)


def parse(text):
    """Rend (diffs, betweens) : diffs = [(n, s, dx, dy)] pour n − s = (dx,dy) ; betweens = [(n, a, b)]."""
    diffs, bts = [], []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        n, rest = line.split(" is ", 1)
        if rest.startswith("at "):
            x, y = rest[3:].split(",")
            diffs.append((n, ORIGIN, int(x), int(y)))
        elif rest.startswith("between "):
            a, b = rest[8:].split(" and ")
            bts.append((n, a, b))
        else:
            d, s = rest.split(" from ")
            x, y = d.split(",")
            diffs.append((n, s, int(x), int(y)))
    return diffs, bts


class UF:
    """Union-find pondéré : pos(v) = pos(racine(v)) + off(v). L'origine reste toujours racine."""

    def __init__(self):
        self.p, self.o = {ORIGIN: ORIGIN}, {ORIGIN: (0, 0)}

    def find(self, v):
        if v not in self.p:
            self.p[v], self.o[v] = v, (0, 0)
        path = []
        while self.p[v] != v:
            path.append(v)
            v = self.p[v]
        # compression : on recalcule les décalages depuis la racine
        ox = oy = 0
        for u in reversed(path):
            ox += self.o[u][0]; oy += self.o[u][1]
            self.o[u] = (ox, oy); self.p[u] = v
        return v

    def off(self, v):
        self.find(v)
        return self.o[v]

    def union(self, a, b, dx, dy):  # pos(a) − pos(b) = (dx,dy)
        ra, rb = self.find(a), self.find(b)
        (ax, ay), (bx, by) = self.o[a], self.o[b]
        if ra == rb:
            assert (ax - bx, ay - by) == (dx, dy), f"contradiction : {a} − {b}"
            return
        # pos(ra) − pos(rb) = d + off(b) − off(a)
        kx, ky = dx + bx - ax, dy + by - ay
        if ra == ORIGIN:
            ra, rb, kx, ky = rb, ra, -kx, -ky
        self.p[ra], self.o[ra] = rb, (kx, ky)


def solve(text, targets=("SHOVEL", "X")):
    diffs, bts = parse(text)
    uf = UF()
    for n, s, dx, dy in diffs:
        uf.union(n, s, dx, dy)
    # 2N − A − B = 0  →  Σ coef·racine = −(2·off(N) − off(A) − off(B))
    col, rows = {}, []
    for n, a, b in bts:
        row, cx, cy = {}, 0, 0
        for v, c in ((n, 2), (a, -1), (b, -1)):
            r = uf.find(v); ox, oy = uf.o[v]
            cx -= c * ox; cy -= c * oy
            if r != ORIGIN:
                row[r] = row.get(r, 0) + c
        row = {r: Fr(c) for r, c in row.items() if c}
        rows.append([row, Fr(cx), Fr(cy)])
    # Gauss–Jordan exact, lignes creuses (dict racine → coefficient)
    piv = {}  # racine pivot → [ligne, rx, ry], coefficient du pivot = 1
    for row, cx, cy in rows:
        for r in [r for r in row if r in piv]:
            f = row.get(r)
            if not f:
                continue
            pr, px, py = piv[r]
            for k, c in pr.items():
                nc = row.get(k, 0) - f * c
                if nc: row[k] = nc
                else: row.pop(k, None)
            cx -= f * px; cy -= f * py
        if not row:
            assert cx == 0 and cy == 0, "instructions contradictoires"
            continue
        r = next(iter(row)); f = row[r]
        row = {k: c / f for k, c in row.items()}; cx /= f; cy /= f
        for q, ent in piv.items():  # réduire les autres pivots (forme échelonnée réduite)
            g = ent[0].get(r)
            if g:
                for k, c in row.items():
                    nc = ent[0].get(k, 0) - g * c
                    if nc: ent[0][k] = nc
                    else: ent[0].pop(k, None)
                ent[1] -= g * cx; ent[2] -= g * cy
        piv[r] = [row, cx, cy]

    STATS.update(classes=len({uf.find(v) for v in uf.p}), betweens=len(rows), pivots=len(piv))

    def where(t):
        if t not in uf.p:
            return "?"
        r = uf.find(t); ox, oy = uf.o[t]
        if r == ORIGIN:
            vx, vy = Fr(0), Fr(0)
        elif r in piv and len(piv[r][0]) == 1:
            vx, vy = piv[r][1], piv[r][2]
        else:
            return "?"
        x, y = vx + ox, vy + oy
        assert x.denominator == 1 and y.denominator == 1, f"{t} pas entier : {x},{y}"
        return f"{x.numerator},{y.numerator}"

    return tuple(where(t) for t in targets)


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
