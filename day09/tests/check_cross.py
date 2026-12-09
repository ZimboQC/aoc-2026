#!/usr/bin/env python3
"""Contre-vérifications de best.py (jour 9).
1. Unicité : sur l'input, l'exemple, les autres exemples (s'ils existent) et tests/mini.txt, la recherche
   exhaustive de best.py ne trouve qu'UNE boucle, et en 1 seul nœud (la propagation suffit).
2. Indépendance : sur 40 plans aléatoires à boucle unique (tests/gen.py), la partie 1 de best.py
   = la cohérence d'arcs sur les domaines de formes de solve_a.py, et la partie 2 = la boucle trouvée
   par z3 (solve_a.py : PbEq + coupes de sous-tours) et par scipy milp (solve_b.py).
Usage : python3 tests/check_cross.py"""
import os, subprocess, sys, tempfile
D = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, D)
import best

ok = ko = 0
for f in ["input.txt", "example.txt", "example2.txt", "example3.txt", "tests/mini.txt"]:
    path = os.path.join(D, f)
    if not os.path.exists(path): continue
    b = best.Board(open(path).read())
    sols = b.solutions(2)
    good = len(sols) == 1 and b.nodes == 1
    ok += good; ko += not good
    print(f"  {'✔' if good else '✘'} {f:16s} boucles trouvées : {len(sols)} (recherche exhaustive), nœuds : {b.nodes}")


def cand(script, level, text):
    with tempfile.TemporaryDirectory() as t:
        open(os.path.join(t, "input.txt"), "w").write(text)
        r = subprocess.run([sys.executable, os.path.join(D, script), str(level)], cwd=t,
                           capture_output=True, text=True)
        return int(r.stdout.split()[-1]) if r.returncode == 0 else None


bad = 0; n = 0
for s in range(1, 200):
    if s % 3 == 0: continue                      # graines ambiguës : pas de réponse unique à comparer
    text = subprocess.run([sys.executable, os.path.join(D, "tests/gen.py"), str(s)], capture_output=True, text=True).stdout
    p1, p2 = best.solve(text)
    got = (cand("solve_a.py", 1, text), cand("solve_a.py", 2, text), cand("solve_b.py", 2, text))
    if got != (p1, p2, p2):
        bad += 1; print(f"  ✘ graine {s} : best {p1} {p2}, candidates {got}")
    n += 1
    if n == 40: break
print(f"  {'✔' if not bad else '✘'} {n} plans aléatoires : best.py = solve_a (P1 domaines, P2 z3) = solve_b (P2 milp), écarts : {bad}")
ok += not bad; ko += bool(bad)
print(f"Réussites : {ok} · Échecs : {ko}"); sys.exit(1 if ko else 0)
