#!/usr/bin/env python3
"""Référence indépendante et naïve (aucun code partagé avec best.py) :
P1 = toutes les permutations robots → abris sur les distances BFS ; P2 = BFS simple sur l'état
joint (tuple de positions absolues), sans heuristique. Seulement pour de petits plans.
Usage : python3 brute.py plan.txt"""
import sys
from collections import deque
from itertools import permutations


def main():
    out1 = out2 = 1
    for block in open(sys.argv[1]).read().strip('\n').split('\n\n'):
        g = block.split('\n')
        free = lambda r, c: 0 <= r < len(g) and 0 <= c < len(g[r]) and g[r][c] != '#'
        robs = [(r, c) for r in range(len(g)) for c in range(len(g[r])) if g[r][c] == '@']
        shel = [(r, c) for r in range(len(g)) for c in range(len(g[r])) if g[r][c] == 'S']
        def bfs(s):
            D = {s: 0}; q = deque([s])
            while q:
                r, c = q.popleft()
                for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (r + dr, c + dc)
                    if free(*n) and n not in D: D[n] = D[(r, c)] + 1; q.append(n)
            return D
        Ds = [bfs(p) for p in robs]
        best = min(sum(Ds[i][s] if s in Ds[i] else 10 ** 9 for i, s in enumerate(perm))
                   for perm in permutations(shel, len(robs)))
        out1 *= best
        S = set(shel)
        start = tuple(robs); D = {start: 0}; q = deque([start]); ans = None
        while q:
            st = q.popleft()
            if all(p in S for p in st): ans = D[st]; break
            for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ns = tuple((r + dr, c + dc) if free(r + dr, c + dc) else (r, c) for r, c in st)
                if ns not in D: D[ns] = D[st] + 1; q.append(ns)
        if ans is None: print('impossible'); return
        out2 *= ans
    print(out1); print(out2)


main()
