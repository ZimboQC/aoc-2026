#!/usr/bin/env python3
"""Contre-vérifications de best.py (jour 10).
1. Force brute indépendante (son propre découpage, rien de best.py ; même idée que tests/brute.py, qu'on peut lancer seule sur un fichier) sur 40 entrées aléatoires (tests/gen.py) :
   partie 1 = meilleure des permutations d'abris (BFS de chaque robot), partie 2 = parcours en largeur
   de TOUS les états joints, sans heuristique. best.py doit donner les deux mêmes produits.
2. Les candidates de la nuit : solve_a.py (partie 1 : BFS + affectation par masques ; partie 2 : A* avec
   base de motifs à 3 robots) et solve_b.py (partie 1 : algorithme hongrois de scipy ; partie 2 : A* avec
   motifs à 2 robots) donnent les mêmes réponses sur les 15 premières entrées.
3. L'exemple de l'énoncé (48384 / 11424) et l'input (57388498944 / 1097652175, acceptées par le site).
Usage : python3 tests/check_cross.py"""
import itertools, os, subprocess, sys, tempfile
from collections import deque
D = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, D)
import best

STEPS = ((-1, 0), (1, 0), (0, -1), (0, 1))


def brute(text):
    p1 = p2 = 1
    for block in text.strip('\n').split('\n\n'):
        g = block.split('\n')
        free = {(r, c) for r, row in enumerate(g) for c, ch in enumerate(row) if ch != '#'}
        robots = sorted(p for p in free if g[p[0]][p[1]] == '@')
        shel = sorted(p for p in free if g[p[0]][p[1]] == 'S')

        def go(p, d):
            q = (p[0] + d[0], p[1] + d[1])
            return q if q in free else p
        # partie 1
        dist = []
        for s in robots:
            seen = {s: 0}; dq = deque([s])
            while dq:
                p = dq.popleft()
                for d in STEPS:
                    q = (p[0] + d[0], p[1] + d[1])
                    if q in free and q not in seen: seen[q] = seen[p] + 1; dq.append(q)
            dist.append([seen.get(t, 10**9) for t in shel])
        p1 *= min(sum(dist[i][j] for i, j in enumerate(perm))
                  for perm in itertools.permutations(range(len(shel)), len(robots)))
        # partie 2 : largeur d'abord sur les états joints (tuple des positions)
        start = tuple(robots); shelset = set(shel)
        seen = {start: 0}; dq = deque([start])
        while True:
            st = dq.popleft()
            if all(p in shelset for p in st) and len(set(st)) == len(st): break
            for d in STEPS:
                ns = tuple(go(p, d) for p in st)
                if ns not in seen: seen[ns] = seen[st] + 1; dq.append(ns)
        p2 *= seen[st]
    return p1, p2


def cand(script, level, text):
    with tempfile.TemporaryDirectory() as t:
        open(os.path.join(t, "input.txt"), "w").write(text)
        r = subprocess.run([sys.executable, os.path.join(D, script), str(level)], cwd=t, capture_output=True, text=True)
        return int(r.stdout.split()[-1]) if r.returncode == 0 else None


ok = ko = 0


def report(name, good, detail=""):
    global ok, ko
    ok += good; ko += not good
    print(f"  {'✔' if good else '✘'} {name}{detail}")


for f, want in (("example.txt", (48384, 11424)), ("input.txt", (57388498944, 1097652175))):
    path = os.path.join(D, f)
    if os.path.exists(path):
        got = best.solve(open(path).read())
        report(f"{f:12s} best.py = {want[0]} / {want[1]}", got == want, "" if got == want else f" (obtenu {got})")
bad = n = 0
for s in range(1, 41):
    text = subprocess.run([sys.executable, os.path.join(D, "tests/gen.py"), str(s)], capture_output=True, text=True).stdout
    b, want = best.solve(text), brute(text)
    if b != want: bad += 1; print(f"  ✘ graine {s} : best {b}, force brute {want}")
    n += 1
report(f"{n} entrées aléatoires : best.py = force brute (permutations + BFS joint), écarts : {bad}", not bad)
bad = n = 0
for s in range(1, 16):
    text = subprocess.run([sys.executable, os.path.join(D, "tests/gen.py"), str(s)], capture_output=True, text=True).stdout
    want = best.solve(text)
    got = (cand("solve_a.py", 1, text), cand("solve_a.py", 2, text), cand("solve_b.py", 1, text), cand("solve_b.py", 2, text))
    if got != (want[0], want[1], want[0], want[1]): bad += 1; print(f"  ✘ graine {s} : best {want}, candidates {got}")
    n += 1
report(f"{n} entrées aléatoires : best.py = solve_a = solve_b (les deux parties), écarts : {bad}", not bad)
print(f"Réussites : {ok} · Échecs : {ko}"); sys.exit(1 if ko else 0)
