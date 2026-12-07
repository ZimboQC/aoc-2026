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
def parse(t):
    R = {}
    for l in lines(t):
        n, rest = l.split(" is ", 1)
        if rest.startswith("at "):
            x, y = rest[3:].split(","); R[n] = ("at", int(x), int(y))
        elif rest.startswith("between "):
            a, b = rest[8:].split(" and "); R[n] = ("bt", a, b)
        else:
            d, src = rest.split(" from "); x, y = d.split(","); R[n] = ("off", int(x), int(y), src)
    return R
def solve_pos(R):
    from fractions import Fraction as F
    memo = {}
    def pos(n):
        if n in memo: return memo[n]
        r = R[n]
        if r[0] == "at": v = (F(r[1]), F(r[2]))
        elif r[0] == "bt":
            a, b = pos(r[1]), pos(r[2]); v = ((a[0]+b[0])/2, (a[1]+b[1])/2)
        else:
            a = pos(r[3]); v = (a[0]+r[1], a[1]+r[2])
        memo[n] = v; return v
    sys.setrecursionlimit(100000)
    return pos
def fmt(v):
    assert v[0].denominator == 1 and v[1].denominator == 1, v
    return f"{int(v[0])},{int(v[1])}"
def part1(R):
    return fmt(solve_pos(R)("SHOVEL"))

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

def part2(_R):
    t = lines(RAW)
    from fractions import Fraction as F
    out = []
    for k in (0, 1):
        E = [(dict((a, b) for a, b in d.items() if b), c) for d, c in eqs(t, k)]
        known = {}
        ch = True
        while ch and "X" not in known:
            ch = False
            for d, c in E:
                unk = [v for v in d if v not in known]
                if len(unk) == 1:
                    u = unk[0]; s = c - sum(F(d[v]) * known[v] for v in d if v != u)
                    known[u] = s / d[u]; ch = True
        if "X" not in known:
            # Correctif d'après course (la nuit : KeyError 'X', la propagation bloque).
            # Résolution du reste : moindres carrés numpy sur les équations encore ouvertes, puis
            # contrôle que X est déterminé (sa composante dans le noyau, par SVD, est nulle).
            import numpy as np
            rest = [(d, c - sum(F(d[v]) * known[v] for v in d if v in known))
                    for d, c in E if any(v not in known for v in d)]
            var = sorted({v for d, _ in rest for v in d if v not in known})
            ix = {v: i for i, v in enumerate(var)}
            A = np.zeros((len(rest), len(var))); b = np.zeros(len(rest))
            for i, (d, c) in enumerate(rest):
                for v, a in d.items():
                    if v not in known: A[i, ix[v]] = a
                b[i] = float(c)
            sol, *_ = np.linalg.lstsq(A, b, rcond=None)
            _, s, Vt = np.linalg.svd(A)
            rank = int((s > 1e-9 * s[0]).sum())
            null = Vt[rank:]
            assert np.abs(null[:, ix["X"]]).max(initial=0) < 1e-9, "X indéterminé"
            v = sol[ix["X"]]; assert abs(v - round(v)) < 1e-6, v
            known["X"] = F(int(round(v)))
        v = known["X"]; assert v.denominator == 1; out.append(int(v))
    return f"{out[0]},{out[1]}"
if __name__ == "__main__":
    f = part1 if L == 1 else part2
    ex = EXAMPLE2 if L == 2 and EXAMPLE2 else EXAMPLE
    if EXPECT.get(L) is None: print("ATTENTION : pas de réponse d'exemple pour la partie", L, file=sys.stderr)
    else:
        IS_EX = True
        try: got = f(parse(ex.strip("\n")))
        finally: IS_EX = False
        assert got == EXPECT[L], f"exemple partie {L} : obtenu {got}, attendu {EXPECT[L]}"
    RAW = read()
    print(f(parse(RAW)))
