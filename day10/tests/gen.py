#!/usr/bin/env python3
"""Écrit une entrée aléatoire du même format que l'input du jour 10 : 1 à 3 régions, chacune faite de
1 à 5 compartiments côte à côte (séparés par un mur), un labyrinthe parfait par compartiment (arbre
couvrant tiré par parcours en profondeur), un robot `@` et un abri `S` (parfois deux abris) par
compartiment. Les compartiments plus bas qu'un voisin sont complétés par des #. Les labyrinthes sont
petits (jusqu'à 4 × 4 cellules, 9 × 9 tuiles) pour que le contrôle par force brute (tests/check_cross.py)
reste rapide ; une graine sur 4 donne un grand compartiment (jusqu'à 6 × 6) pour exercer les tables de paires.
Usage : python3 tests/gen.py GRAINE > fichier.txt"""
import os, random, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import best


def maze(rnd, a, b):
    """Grille (2a+1) × (2b+1) de tuiles : labyrinthe parfait de a × b cellules."""
    H, W = 2 * a + 1, 2 * b + 1
    g = [['#'] * W for _ in range(H)]
    seen = {(0, 0)}; stack = [(0, 0)]; g[1][1] = '.'
    while stack:
        r, c = stack[-1]
        nb = [(r + dr, c + dc) for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1))
              if 0 <= r + dr < a and 0 <= c + dc < b and (r + dr, c + dc) not in seen]
        if not nb: stack.pop(); continue
        q = rnd.choice(nb); seen.add(q); stack.append(q)
        g[2 * q[0] + 1][2 * q[1] + 1] = '.'
        g[r + q[0] + 1][c + q[1] + 1] = '.'
    return g


def region(rnd, big):
    comps = []
    for _ in range(rnd.randint(1, 5)):
        hi = 6 if big else 4
        a, b = rnd.randint(1, hi), rnd.randint(1, hi)
        if a * b < 2: b = 2
        g = maze(rnd, a, b)
        free = [(r, c) for r, row in enumerate(g) for c, ch in enumerate(row) if ch == '.']
        pos = rnd.sample(free, 3 if rnd.random() < 0.25 and len(free) > 2 else 2)
        g[pos[0][0]][pos[0][1]] = '@'
        for r, c in pos[1:]: g[r][c] = 'S'
        comps.append(g)
    H = max(len(g) for g in comps)
    rows = [['#'] for _ in range(H)]
    for g in comps:                                  # chaque compartiment partage son mur de gauche avec le voisin
        for r in range(H):
            rows[r] += g[r][1:] if r < len(g) else ['#'] * (len(g[0]) - 1)
    return '\n'.join(''.join(r) for r in rows)


def solvable(text, cap=300_000):
    """Région petite (espace joint ≤ cap) ET résoluble en mode diffusion (best.py ne lève pas d'erreur)."""
    robots = best.parse(text)[0]
    space = 1
    for rb in robots: space *= len(rb['cells'])
    if space > cap: return False
    try: best.part2_region(robots)
    except ValueError: return False
    return True


def good_region(rnd, big):
    while True:
        t = region(rnd, big)
        if solvable(t): return t


def main(seed):
    rnd = random.Random(seed)
    print('\n\n'.join(good_region(rnd, seed % 4 == 0) for _ in range(rnd.randint(1, 3))))


main(int(sys.argv[1]) if len(sys.argv) > 1 else 0)
