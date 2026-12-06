#!pypy
"""Jour 6 — juge indépendant (phase B), écrit sans regarder la logique de solve_a.py.

Usage : python3 solve_b.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant.

Partie 1 — épluchage : on enlève d'un coup tout l'anneau extérieur (les nœuds de degré < 4 dans le
graphe restant), puis on recommence. Une grille k × k devient (k−2) × (k−2) à chaque tour ; pour k
impair, il reste à la fin un seul nœud isolé : le centre. Aucun BFS, aucune coordonnée.

Partie 2 — trilatération : dans une grille, la distance dans le graphe = la distance de Manhattan.
Un BFS depuis chacune des lumières 1, 2, 3 donne d(k, X) ; on cherche le point entier P tel que
|P − T_k|₁ = d(k, X) pour k = 1, 2, 3. Pas de coins, pas de matrices. Si plusieurs points
conviennent (la « boule » de Manhattan a des côtés plats : sur notre input, 19 points pour 2026),
on fait la même chose pour tous les nœuds, puis on élimine par cohérence d'arc : un candidat P de u
ne survit que si chaque voisin de u garde un candidat à distance 1 de P. Les nœuds déjà uniques
servent d'ancres et le flou se résorbe de proche en proche.
"""
import sys
from collections import deque

L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
EX = {1: 6, 2: "12,22"}
EXAMPLE = "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3\n"


def parse(t):
    g = {}
    for line in t.split():
        a, rest = line.split("-")
        a = int(a)
        g.setdefault(a, set())
        for x in rest.split(","):
            x = int(x)
            g[a].add(x)
            g.setdefault(x, set()).add(a)
    return g


def part1(g):
    deg = {u: len(v) for u, v in g.items()}
    alive = set(g)
    while len(alive) > 1:
        ring = [u for u in alive if deg[u] < 4]
        assert ring, "pas d'anneau à enlever : ce n'est pas une grille"
        for u in ring:
            alive.discard(u)
        for u in ring:
            for v in g[u]:
                if v in alive:
                    deg[v] -= 1
        # après un tour, les nouveaux bords ont perdu des voisins : le critère « < 4 » reste juste
    assert len(alive) == 1, "grille de côté pair : pas de centre exact"
    return alive.pop()


def dist(g, s):
    d = {s: 0}
    q = deque([s])
    while q:
        u = q.popleft()
        for v in g[u]:
            if v not in d:
                d[v] = d[u] + 1
                q.append(v)
    return d


def ring_points(c, r):
    (x, y) = c
    for dx in range(-r, r + 1):
        rest = r - abs(dx)
        for dy in {rest, -rest}:
            yield (x + dx, y + dy)


def part2(g, T, target):
    D = {k: dist(g, k) for k in T}
    # 1) chaque nœud : les points à la bonne distance de Manhattan des trois ancres
    cand = {}
    for u in g:
        cand[u] = {P for P in ring_points(T[1], D[1][u])
                   if all(abs(P[0] - T[k][0]) + abs(P[1] - T[k][1]) == D[k][u] for k in (2, 3))}
        assert cand[u], f"aucun point pour {u} : ce n'est pas une grille bien orientée"
    # 2) cohérence d'arc : un candidat P de u survit si chaque voisin v a un candidat à distance 1
    todo = set(g)
    while todo:
        u = todo.pop()
        keep = {P for P in cand[u]
                if all(any(abs(P[0] - Q[0]) + abs(P[1] - Q[1]) == 1 for Q in cand[v]) for v in g[u])}
        if keep != cand[u]:
            assert keep, f"plus aucun point pour {u}"
            cand[u] = keep
            todo |= g[u]
    assert len(cand[target]) == 1, f"ambiguïté qui reste : {sorted(cand[target])}"
    # contrôle : placement injectif de toute la grille
    if all(len(c) == 1 for c in cand.values()):
        assert len({next(iter(c)) for c in cand.values()}) == len(g)
    return "%d,%d" % next(iter(cand[target]))


def solve(t, L, ex=False):
    g = parse(t)
    if L == 1:
        return part1(g)
    T = {1: (11, 20), 2: (10, 22), 3: (12, 20)} if ex else {1: (47, 30), 2: (29, 59), 3: (56, 35)}
    return part2(g, T, 7 if ex else 2026)


if __name__ == "__main__":
    assert solve(EXAMPLE, L, ex=True) == EX[L], "exemple"
    print(solve(open("input.txt").read(), L))
