#!/usr/bin/env python3
"""Preuve de la remontée : pour des seeds aléatoires (2 à 20 lettres), on construit vraiment la
chaîne par simulation directe (règle de l'énoncé) jusqu'à N lettres, et on compare CHAQUE index
0 ≤ p < N avec best.letter(seed, p). Vérifie aussi l'exemple de l'énoncé (11 étapes affichées).
Usage : python3 tests/check_descent.py [nb_seeds] [N]"""
import random, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from best import letter, password

def simulate(seed, n):
    s = list(seed); k = 1
    while len(s) < n:
        s += s[k-1:2*k-1][::-1]; k += 1
    return s

# L'exemple : la chaîne après l'étape 11 est donnée en toutes lettres dans l'énoncé.
ex = "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
assert "".join(simulate("abcde", len(ex))) == ex
assert "".join(letter("abcde", p) for p in range(len(ex))) == ex
assert password("abcde", 60, 8) == "dceacbed"
assert password("abcde", 100000000000060, 8) == "edebcaac"

nseeds = int(sys.argv[1]) if len(sys.argv) > 1 else 200
N = int(sys.argv[2]) if len(sys.argv) > 2 else 20000
rng = random.Random(8)
checked = 0
for _ in range(nseeds):
    seed = "".join(rng.choice("abcdefghijklmnopqrstuvwxyz") for _ in range(rng.randint(2, 20)))
    s = simulate(seed, N)
    for p in range(N):
        assert letter(seed, p) == s[p], (seed, p)
    checked += N
print(f"OK : exemple de l'énoncé + {nseeds} seeds × {N} index = {checked} lettres identiques")
