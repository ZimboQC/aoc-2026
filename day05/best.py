"""AoC 2026 jour 5 — Rhythmic Factory (le micro-ondes « fancy »).

L'écran part de 0. Chaque bouton est une fonction valeur → valeur :
  [A]     ajoute les chiffres de A à droite (si l'écran montre 0, il devient A)
  [*A]    multiplie par A        [/A]  divise par A, arrondi vers le bas
  [A->B]  remplace chaque A par B dans les chiffres affichés
  [oct]   l'écran affiche les chiffres de sa valeur en octal
  [bksp]  efface le chiffre de droite (un seul chiffre → 0)

Partie 1 : somme des valeurs DISTINCTES atteignables en au plus 3 pressions (sans plafond).
Partie 2 : somme de toutes les valeurs atteignables ; l'écran a au plus 4 chiffres, et un bouton
qui ferait dépasser 9999 ne fait rien. L'état, c'est juste la valeur affichée (0..9999) :
un parcours en largeur (BFS) sur au plus 10 000 sommets × nombre de boutons arêtes.

Révision de phase B : les boutons sont « compilés » une fois en fonctions (fermetures), au lieu
de redécouper la chaîne du bouton à chaque pression. Partie 1 : BFS par couches avec un ensemble
(les couches restent petites). Partie 2 : BFS avec un bytearray de 10 000 cases et une liste
qui sert de file. Les zéros de tête : on lit l'écran comme un entier (int), donc « 02 » vaut 2 ;
avec notre input, aucun remplacement n'écrit de 0, la question ne se pose pas (voir notes.md).
"""
import re
import sys

CAP = 9999


def make(b):
    if b == "oct":
        return lambda v: int(f"{v:o}")
    if b == "bksp":
        return lambda v: v // 10
    if b[0] == "*":
        a = int(b[1:]); return lambda v: v * a
    if b[0] == "/":
        a = int(b[1:]); return lambda v: v // a
    if "->" in b:
        a, c = b.split("->")
        if not (a.isdigit() and c.isdigit()):
            raise ValueError(f"bouton inattendu : [{b}]")
        return lambda v: int(str(v).replace(a, c) or "0")
    if b.isdigit():
        a = int(b); k = 10 ** len(b)
        return lambda v: a if v == 0 else v * k + a
    raise ValueError(f"bouton inattendu : [{b}]")


def parse(text):
    return [make(b) for b in re.findall(r"\[([^\]]+)\]", text)]


def part1(fs, k=3):
    seen = cur = {0}
    for _ in range(k):
        cur = {f(v) for v in cur for f in fs} - seen
        seen = seen | cur
    return sum(seen)


def part2(fs):
    seen = bytearray(CAP + 1); seen[0] = 1
    q = [0]
    for v in q:                       # la liste grandit pendant le parcours : c'est la file
        for f in fs:
            w = f(v)
            if w <= CAP and not seen[w]:
                seen[w] = 1; q.append(w)
    return sum(q)


def solve(text):
    fs = parse(text)
    return part1(fs), part2(fs)


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "20"))
        n = int(os.environ.get("AOC_BENCH_N", "100"))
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
        print(
            f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
            f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
            file=sys.stderr,
        )
    else:
        p1, p2 = solve(text)
        print(p1); print(p2)
