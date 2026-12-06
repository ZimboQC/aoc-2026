"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1) :
vérifier d'un coup d'œil ce qui est affiché, puis écrire parse, part1, part2. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse.
Pour lancer solve_b sous pypy3, la première ligne du fichier doit être exactement : #!pypy"""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
'''
EXAMPLE2 = None                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: 6, 2: '12,22'}
def parse(t):
    g = defaultdict(set)
    for l in lines(t):
        a, b = l.split("-")
        a = int(a)
        g[a]
        for x in b.split(","):
            x = int(x); g[a].add(x); g[x].add(a)
    return g
def part1(g):
    best = None
    for s in g:
        d = bfs(s, lambda u: g[u])
        e = max(d.values())
        if best is None or e < best[0]: best = (e, [s])
        elif e == best[0]: best[1].append(s)
    assert len(best[1]) == 1, best
    return best[1][0]
def part2(g):
    T = {1: (11, 20), 2: (10, 22), 3: (12, 20)} if IS_EX else {1: (47, 30), 2: (29, 59), 3: (56, 35)}
    corners = [n for n in g if len(g[n]) == 2]
    assert len(corners) == 4, corners
    c0 = corners[0]
    D = {c: bfs(c, lambda u: g[u]) for c in corners}
    others = sorted(corners[1:], key=lambda c: D[c0][c])
    cA = others[0]; w = D[c0][cA]
    pos = {}
    for n in g:
        d0, dA = D[c0][n], D[cA][n]
        assert (d0 - dA + w) % 2 == 0
        x = (d0 - dA + w) // 2; y = d0 - x
        pos[n] = (x, y)
    sols = set()
    for a, b, c, d in [(1,0,0,1),(0,-1,1,0),(-1,0,0,-1),(0,1,-1,0),(1,0,0,-1),(-1,0,0,1),(0,1,1,0),(0,-1,-1,0)]:
        def M(p): return (a*p[0] + b*p[1], c*p[0] + d*p[1])
        m1 = M(pos[1]); t = (T[1][0] - m1[0], T[1][1] - m1[1])
        if all((M(pos[k])[0] + t[0], M(pos[k])[1] + t[1]) == T[k] for k in (2, 3)):
            q = M(pos[7 if IS_EX else 2026]); sols.add((q[0] + t[0], q[1] + t[1]))
    assert len(sols) == 1, sols
    x, y = sols.pop()
    return f"{x},{y}"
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
