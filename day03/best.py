"""AoC 2026 jour 3 — Foggy Forest.

Carte de # (arbres) et . (sol). On compte les carrés dont les 4 coins sont des arbres.
Partie 1 : carrés alignés sur la grille. Partie 2 : carrés à n'importe quelle rotation.

Idée (révision de phase B) : un carré a quatre vecteurs d'arête v, rot(v), −v, −rot(v),
où rot(a, b) = (−b, a) est le quart de tour. Exactement un des quatre tombe dans le quadrant
« canonique » a > 0, b ≥ 0 (a = lignes vers le bas, b = colonnes vers la droite).
Chaque carré a donc UN vecteur canonique v et UN coin p tel que les coins sont
  p, p + v, p + v + rot(v), p + rot(v).
Les carrés alignés sont exactement ceux où b = 0 : la partie 1 tombe de la même boucle.

Au lieu de tester chaque paire d'arbres, on fait la boucle sur les vecteurs v (a + b < taille)
et on compte d'un coup tous les coins p avec un bitset : la carte entière est UN entier Python
(une rangée = W bits + W bits de marge à zéro, pour qu'un décalage de colonne ne déborde pas sur
la rangée voisine). « Arbre en p + d » pour tous les p à la fois = décaler l'entier de d.
Compte(v) = popcount(G & G≫v & G≫(v+r) & G≫r).
"""
import sys


def parse(text):
    rows = [l.strip() for l in text.splitlines() if l.strip()]
    bad = set("".join(rows)) - set("#.")
    if bad:
        raise ValueError(f"caractères inattendus : {sorted(bad)}")
    return rows


def solve(rows):
    H = len(rows)
    W = max((len(r) for r in rows), default=0)
    if H == 0 or W == 0:
        return 0, 0
    S = 2 * W                      # pas d'une rangée (W bits utiles + W bits de marge)
    G = 0
    for i, r in enumerate(rows):
        G |= int(r[::-1].replace("#", "1").replace(".", "0") or "0", 2) << (i * S)

    def sh(d):                     # bits « arbre en p + d » (d peut être négatif)
        return G >> d if d >= 0 else G << -d

    p1 = p2 = 0
    span = max(H, W)
    for a in range(1, span):
        for b in range(0, span - a):        # la boîte englobante fait a + b de côté
            if a + b >= H or a + b >= W:
                break
            v = a * S + b                   # p + v
            r = -b * S + a                  # p + rot(v) = (−b, a)
            m = G & sh(v)
            if not m:
                continue
            m &= sh(r)
            if not m:
                continue
            c = (m & sh(v + r)).bit_count()
            p2 += c
            if b == 0:
                p1 += c
    return p1, p2


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "5"))
        n = int(os.environ.get("AOC_BENCH_N", "20"))
        first = None
        for _ in range(warmup):
            first = solve(parse(text))
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            res = solve(parse(text))
            times.append(time.perf_counter_ns() - t0)
            if res != first:
                raise SystemExit("réponse instable")
        print(first[0]); print(first[1])
        print(
            f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
            f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
            file=sys.stderr,
        )
    else:
        p1, p2 = solve(parse(text))
        print(p1); print(p2)
