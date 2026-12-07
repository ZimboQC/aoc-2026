"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1) :
vérifier d'un coup d'œil ce qui est affiché, puis écrire parse, part1, part2. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse.
Pour lancer solve_b sous pypy3, la première ligne du fichier doit être exactement : #!pypy"""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
'''
EXAMPLE2 = None                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: '10185,13797', 2: None}
def parse(t): return lines(t)

def eqs(R_lines, k):
    E = []
    for l in R_lines:
        n, rest = l.split(" is ", 1)
        if rest.startswith("at "):
            v = ints(rest)[k]; E.append(({n: 1}, v))
        elif rest.startswith("between "):
            a, b = rest[8:].split(" and ")
            d = defaultdict(int); d[n] += 2; d[a] -= 1; d[b] -= 1
            E.append((dict(d), 0))
        else:
            dd, src = rest.split(" from "); v = [int(x) for x in dd.split(",")][k]
            d = defaultdict(int); d[n] += 1; d[src] -= 1
            E.append((dict(d), v))
    return E

def solve(t, k, target):
    from fractions import Fraction as F
    E = eqs(t, k)
    piv = {}  # var -> (row dict, const) with row[var]==1, eliminated
    for d, c in E:
        d = {a: F(b) for a, b in d.items() if b}; c = F(c)
        for v in list(d):
            if v in piv and v in d:
                pr, pc = piv[v]; f = d[v]
                for a, b in pr.items():
                    nb = d.get(a, 0) - f * b
                    if nb: d[a] = nb
                    else: d.pop(a, None)
                c -= f * pc
        if not d:
            assert c == 0; continue
        v = next(iter(d)); f = d[v]
        d = {a: b / f for a, b in d.items()}; c = c / f
        for w, (pr, pc) in piv.items():
            if v in pr:
                g = pr[v]
                for a, b in d.items():
                    nb = pr.get(a, 0) - g * b
                    if nb: pr[a] = nb
                    else: pr.pop(a, None)
                piv[w] = (pr, pc - g * c)
        piv[v] = (d, c)
    pr, pc = piv[target]; assert pr == {target: 1}, "indéterminé"
    assert pc.denominator == 1
    return int(pc)
def part1(t): return f"{solve(t,0,'SHOVEL')},{solve(t,1,'SHOVEL')}"
def part2(t): return f"{solve(t,0,'X')},{solve(t,1,'X')}"
if __name__ == "__main__":
    f = part1 if L == 1 else part2
    ex = EXAMPLE2 if L == 2 and EXAMPLE2 else EXAMPLE
    if EXPECT.get(L) is None: print("ATTENTION : pas de réponse d'exemple pour la partie", L, file=sys.stderr)
    else:
        IS_EX = True
        try: got = f(parse(ex.strip("\n")))
        finally: IS_EX = False
        assert got == EXPECT[L], f"exemple partie {L} : obtenu {got}, attendu {EXPECT[L]}"
    print(f(parse(read())))
