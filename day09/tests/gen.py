#!/usr/bin/env python3
"""Écrit un plan aléatoire du même format que l'input du jour 9, avec UNE seule boucle possible.
1) grille R×C (3–12) avec quelques # ; 2) une boucle hamiltonienne au hasard (le solveur de best.py,
branches tirées au hasard) ; 3) on part du plan tout « . » et on révèle des traces au hasard jusqu'à
ce que best.py ne trouve plus qu'une seule boucle (unicité prouvée par recherche exhaustive).
Une graine sur 3 (multiple de 3) donne au contraire un plan AMBIGU (aucune révélation de plus) : la
partie 2 dépend alors de l'ordre de recherche, que tous les ports reproduisent exactement (première
arête inconnue dans l'ordre des index, « posée » avant « coupée ») ; c'est ce qui exerce le retour arrière.
Usage : python3 tests/gen.py GRAINE > fichier.txt"""
import os, random, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import best

NAME = {5: '|', 10: '-', 6: 'F', 12: '7', 3: 'L', 9: 'J'}


def random_loop(b, rnd, cap=3000):
    st = b.initial()
    if st is None: return None
    q = b.start(st)
    if q is None: return None
    fin = list(range(b.N)); n = [0]

    def search(st, fin, non, queue):
        n[0] += 1
        if n[0] > cap: return None
        loop = [fin, non]
        if not b.propagate(st, queue, loop): return None
        unk = [e for e, v in enumerate(st) if v == -1]
        if not unk: return st
        e = rnd.choice(unk)
        for v in rnd.sample((1, 0), 2):
            s2 = st[:]; s2[e] = v
            r = search(s2, fin[:], loop[1], [e])
            if r is not None or n[0] > cap: return r
        return None
    sys.setrecursionlimit(10000)
    return search(st, fin, 0, q)


def main(seed):
    rnd = random.Random(seed)
    while True:
        R, C = rnd.randint(3, 12), rnd.randint(3, 12)
        g = [['#' if rnd.random() < rnd.choice((0, 0.05, 0.12)) else '.' for _ in range(C)] for _ in range(R)]
        b = best.Board('\n'.join(''.join(l) for l in g))
        if b.ncell < 4: continue
        st = random_loop(b, rnd)
        if st is None: continue
        shapes = {}
        for p in range(b.N):
            if b.open[p]:
                m = sum(1 << k for k, x in enumerate(b.inc[p]) if x >= 0 and st[x] == 1)
                shapes[p] = NAME[m]
        cells = list(shapes); rnd.shuffle(cells)
        frac = rnd.choice((0.0, 0.1, 0.25))
        for p in cells[:int(frac * len(cells))]: g[p // C][p % C] = shapes[p]
        ambigu = seed % 3 == 0          # une graine sur 3 : plan ambigu (plusieurs boucles possibles)
        for p in cells[int(frac * len(cells)):]:
            if ambigu: break
            if len(best.Board('\n'.join(''.join(l) for l in g)).solutions(2)) == 1: break
            g[p // C][p % C] = shapes[p]
        print('\n'.join(''.join(l) for l in g))
        return


main(int(sys.argv[1]) if len(sys.argv) > 1 else 0)
