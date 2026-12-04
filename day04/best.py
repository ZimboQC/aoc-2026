"""AoC 2026 jour 4 — Perilous Pier.

Chaque ligne est un code-barres de couleurs r, o, y, g, b, v ; « ? » = couleur illisible.
L'imprimante répète une liste de p instructions : elle produit s'[i] = ins[i mod p].
Le coût minimal est donc la plus petite période p telle que, pour chaque résidu r mod p,
toutes les couleurs CONNUES aux positions r, r + p, r + 2p, … sont identiques
(les « ? » acceptent n'importe quoi, et une colonne de « ? » seulement aussi).

Partie 1 : somme des périodes minimales des lignes.
Partie 2 : les sauts de ligne sont parasites ; on recolle tout (20 000 caractères ici)
et on cherche la période minimale du long code-barres.

Une seule fonction pour les deux parties. Révision de phase B : la colonne r de la période p,
c'est la tranche s[r::p] (faite en C par Python) ; on enlève les « ? » avec replace, et la
colonne est cohérente si elle est vide ou si sa première couleur y apparaît partout (count).
On s'arrête à la première colonne incohérente : une mauvaise période est presque toujours
rejetée dès la colonne 0. p = n marche toujours (chaque colonne a au plus une case).
"""
import sys

COULEURS = set("roygbv?")


def parse(text):
    lines = text.split()
    bad = set("".join(lines)) - COULEURS
    if bad:
        raise ValueError(f"caractères inattendus : {sorted(bad)}")
    return lines


def period(s):
    n = len(s)
    for p in range(1, n + 1):
        for r in range(p):
            col = s[r::p].replace("?", "")
            if col and col.count(col[0]) != len(col):
                break               # conflit : deux couleurs connues différentes, même colonne
        else:
            return p
    return 0                        # code-barres vide : rien à imprimer


def solve(lines):
    return sum(period(s) for s in lines), period("".join(lines))


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "20"))
        n = int(os.environ.get("AOC_BENCH_N", "100"))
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
