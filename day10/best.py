#!/usr/bin/env python3
"""Jour 10 — Icy Expanse : solution finale (phase B, révision de solve_a.py / solve_b.py).

Usage : python3 best.py [fichier]     (input.txt par défaut)
Imprime la réponse de la partie 1 puis celle de la partie 2.

Chaque robot vit dans son propre compartiment (composante connexe de cases non-#). On numérote les
cases du compartiment (BFS depuis le robot : case 0 = départ) et on précalcule T[d][i] = la case
atteinte depuis i par la direction d (i lui-même si un # bloque). Les compartiments ne se touchent
pas : les robots ne se gênent jamais.

Partie 1 — instructions individuelles : le coût d'un robot vers un abri est la distance BFS dans
  son compartiment ; il faut une affectation robots → abris distincts de coût total minimal
  (programmation dynamique sur les masques d'abris, n ≤ 20). Produit sur les régions.

Partie 2 — mode diffusion : un état = la position de tous les robots (entier en base mixte), une
  arête = une des 4 directions appliquée à tous. A* avec une heuristique « base de motifs » :
    - motifs à 1 robot : distance de labyrinthe du robot jusqu'à son abri le plus proche ;
    - motifs à 2 robots (quand |C_a| × |C_b| ≤ PAIR_MAX = 1000) : distance exacte de la paire jusqu'au
      but dans le produit des deux compartiments, par itération de valeur (D = 1 + min_d D∘T_d).
  h = max des motifs. Chaque motif est une distance exacte dans une abstraction : h est admissible
  et cohérente, le max aussi ; donc A* (file par seaux de f, LIFO dans un seau) rend l'optimum dès
  qu'il retire un état avec h = 0 (h = 0 ⇔ chaque robot est sur un abri).
  Les robots identiques (même forme de compartiment, même position relative, même abri) bougent
  pareil : on n'en garde qu'un (aucun doublon sur notre input, mais c'est gratuit).
"""
import os, statistics, sys, time

DIRS = ((-1, 0), (1, 0), (0, -1), (0, 1))
PAIR_MAX = 1000           # paires seulement pour les petits compartiments (31² = 961, 17² = 289) ;
                          # au-delà (127², 1151²), les singletons suffisent et coûtent moins cher


def parse(text):
    regions = []
    for block in text.strip('\n').split('\n\n'):
        g = block.split('\n')
        H, W = len(g), max(map(len, g))
        g = [r.ljust(W, '#') for r in g]
        robots = []
        for r in range(H):
            for c in range(W):
                if g[r][c] != '@':
                    continue
                cells = [(r, c)]; ix = {(r, c): 0}; k = 0
                while k < len(cells):
                    pr, pc = cells[k]; k += 1
                    for dr, dc in DIRS:
                        q = (pr + dr, pc + dc)
                        if 0 <= q[0] < H and 0 <= q[1] < W and g[q[0]][q[1]] != '#' and q not in ix:
                            ix[q] = len(cells); cells.append(q)
                T = [[ix.get((pr + dr, pc + dc), i) for i, (pr, pc) in enumerate(cells)] for dr, dc in DIRS]
                shelters = [i for i, (pr, pc) in enumerate(cells) if g[pr][pc] == 'S']
                key = tuple((pr - r, pc - c, g[pr][pc]) for pr, pc in cells)   # forme relative au départ
                robots.append({'cells': cells, 'T': T, 'goal': shelters, 'key': key})
        regions.append(robots)
    return regions


def bfs_dist(T, sources, n):
    """Distance à l'ensemble `sources` (le graphe d'un compartiment est non orienté)."""
    D = [-1] * n
    q = list(sources)
    for s in q: D[s] = 0
    for x in q:
        for d in range(4):
            y = T[d][x]
            if D[y] < 0: D[y] = D[x] + 1; q.append(y)
    return D


def part1_region(robots):
    # coût robot i → abri j (les abris sont repérés par leur case absolue)
    shel = sorted({rb['cells'][s] for rb in robots for s in rb['goal']})
    sid = {p: j for j, p in enumerate(shel)}
    INF = 1 << 40
    cost = []
    for rb in robots:
        n = len(rb['cells'])
        D = bfs_dist(rb['T'], [0], n)
        row = [INF] * len(shel)
        for s in rb['goal']: row[sid[rb['cells'][s]]] = D[s]
        cost.append(row)
    dp = {0: 0}
    for row in cost:
        nd = {}
        for m, v in dp.items():
            for j, w in enumerate(row):
                if w < INF and not m >> j & 1:
                    k = m | 1 << j
                    if v + w < nd.get(k, INF): nd[k] = v + w
        dp = nd
    return min(dp.values())


def pair_table(A, B):
    """Distance exacte de la paire (a, b) au but, par itération de valeur sur |A|×|B| cases."""
    na, nb = len(A['cells']), len(B['cells'])
    INF = 1 << 30
    ga, gb = set(A['goal']), set(B['goal'])
    D = [0 if (x // nb in ga and x % nb in gb) else INF for x in range(na * nb)]
    succ = [[TA[x // nb] * nb + TB[x % nb] for x in range(na * nb)] for TA, TB in zip(A['T'], B['T'])]
    s0, s1, s2, s3 = succ
    changed = True
    while changed:
        changed = False
        for x in range(na * nb):
            v = D[x]
            if v:
                m = min(D[s0[x]], D[s1[x]], D[s2[x]], D[s3[x]]) + 1
                if m < v: D[x] = m; changed = True
    return D


def part2_region(robots):
    uniq = {}
    for rb in robots: uniq.setdefault(rb['key'], rb)          # dédoublonnage des robots identiques
    rbs = list(uniq.values())
    n = len(rbs)
    sizes = [len(rb['cells']) for rb in rbs]
    mult = [1] * n
    for i in range(1, n): mult[i] = mult[i - 1] * sizes[i - 1]
    single = [bfs_dist(rb['T'], rb['goal'], sizes[i]) for i, rb in enumerate(rbs)]
    pairs = []
    for i in range(n):
        for j in range(i + 1, n):
            if sizes[i] * sizes[j] <= PAIR_MAX:
                pairs.append((i, j, sizes[j], pair_table(rbs[i], rbs[j])))
    # coup d'une direction sur l'état entier : delta[d][i][p] = (T[d][p] - p) * mult[i]
    delta = [[[(rb['T'][d][p] - p) * mult[i] for p in range(sizes[i])] for i, rb in enumerate(rbs)]
             for d in range(4)]
    rng = range(n)

    def H(pos):
        h = 0
        for i in rng:
            v = single[i][pos[i]]
            if v > h: h = v
        for i, j, nbj, D in pairs:
            v = D[pos[i] * nbj + pos[j]]
            if v > h: h = v
        return h

    def decode(s):
        out = []
        for sz in sizes:
            s, p = divmod(s, sz); out.append(p)
        return out

    s0 = 0                                                     # case 0 = départ de chaque robot
    best = {s0: 0}
    h0 = H(decode(s0))
    buckets = {h0: [(s0, 0)]}
    f = h0
    while True:
        bucket = buckets.get(f)
        if not bucket:
            buckets.pop(f, None)
            if not buckets:
                raise ValueError("aucune suite d'instructions ne met tous les robots à l'abri")
            f += 1
            continue
        s, g = bucket.pop()
        if best[s] != g:
            continue
        pos = decode(s)
        if f == g:                                             # h = 0 : tous à l'abri
            return g
        g1 = g + 1
        for d in range(4):
            dd = delta[d]
            ns = s
            for i in rng: ns += dd[i][pos[i]]
            if g1 < best.get(ns, 1 << 30):
                best[ns] = g1
                npos = decode(ns)
                buckets.setdefault(g1 + H(npos), []).append((ns, g1))


def prod(xs):
    r = 1
    for x in xs: r *= x
    return r


def solve(text):
    regions = parse(text)
    return prod(part1_region(r) for r in regions), prod(part2_region(r) for r in regions)


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else 'input.txt'
    text = open(path).read()
    if os.environ.get("AOC_BENCH"):              # calcul seul, fichier déjà en mémoire (bench/bench.py)
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "3"))
        n = int(os.environ.get("AOC_BENCH_N", "10"))
        first = None
        for _ in range(warmup):
            first = solve(text)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            res = solve(text)
            times.append(time.perf_counter_ns() - t0)
            if res != first:
                raise SystemExit("réponse instable")
        print(first[0]); print(first[1])
        print(f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
              f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
              file=sys.stderr)
        return
    a, b = solve(text)
    print(a); print(b)


if __name__ == '__main__':
    main()
