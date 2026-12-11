#!pypy
"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1).
`aoc_fast.py go N L` (code sur stdin) remplace seulement le bloc entre les marqueurs « # >>> CODE L » et « # <<< CODE L », puis lance la course : ne rien écrire hors de ces blocs.
Première ligne `#!pypy` : la course lance python3 ET pypy3 en parallèle (premier fini gagne) ; sans pypy3, ou si le script importe numpy/z3/sympy/scipy/networkx, python3 seul. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse."""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
import os, resource, signal
def _garde_fous():   # OBLIGATOIRE : plafond mémoire (AOC_MEM_GB, défaut 6 Go -> MemoryError en secondes, pas d'OOM à 373 s) + alarme (AOC_ALARM s, défaut 600 ; la course la règle sur --timeout)
    lim = int(float(os.environ.get("AOC_MEM_GB", 6)) * 1024 ** 3)
    try:
        soft, hard = resource.getrlimit(resource.RLIMIT_AS)
        if hard != resource.RLIM_INFINITY: lim = min(lim, hard)
        if soft == resource.RLIM_INFINITY or soft > lim: resource.setrlimit(resource.RLIMIT_AS, (lim, hard))
    except (ValueError, OSError): pass
    secs = int(os.environ.get("AOC_ALARM", 600))
    def _alarme(*_): sys.stderr.write(f"TEMPS LIMITE interne : {secs} s (alarme du gabarit)\n"); sys.stderr.flush(); os._exit(124)
    signal.signal(signal.SIGALRM, _alarme); signal.alarm(secs)
_garde_fous()
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
'''
EXAMPLE2 = '''
412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447,
448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477,
478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507
'''                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: 3545, 2: None}
# >>> CODE 1
# solve_b : approche indépendante. Partie 1 : interpréteur direct, programme lu par expression régulière.
def parse(t):
    prog = []
    for m in re.finditer(r"acc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?", t):
        op = ("+", int(m.group(1))) if m.group(1) is not None else ("-", int(m.group(2)))
        cond = (m.group(3), int(m.group(4))) if m.group(3) else None
        prog.append((op, cond))
    return prog
def part1(d):
    acc = 2026
    for (kind, x), cond in d:
        runs = cond is None or (acc < cond[1] if cond[0] == "<" else acc > cond[1])
        if runs: acc = acc + x if kind == "+" else x - acc
    return acc
# <<< CODE 1
# >>> CODE 2
# solve_b, partie 2 : remontée du programme à l'envers, l'ensemble des valeurs encore possibles étant codé
# par ses BORDS : une liste triée d'événements (position, +1 = début, -1 = juste après la fin).
# Les opérations deviennent des transformations d'événements :
#   décalage de k        : position + k
#   réflexion v -> x - v : position de fin b+1 devient un début x - b = x - (b+1) + 1 ; début a devient une fin x - a + 1
#   restriction à [L, R] : garder les événements dans ]L, R+1], puis ajouter un début en L si l'ensemble
#                          couvre L, et une fin en R+1 s'il couvre R
#   union                : additionner les deltas à position égale, puis rebalayer
# À la fin, le compte est la somme des longueurs entre un +1 et le -1 suivant.
def _norm_events(ev):
    ev.sort()
    out = []
    for p, d in ev:
        if out and out[-1][0] == p:
            out[-1] = (p, out[-1][1] + d)
        else:
            out.append((p, d))
    # ne garder que les transitions : 0 -> couvert (+1) et couvert -> 0 (-1), même si deux ensembles se chevauchent
    res = []; c = 0
    for p, d in out:
        before = c; c += d
        if before <= 0 and c > 0: res.append((p, 1))
        elif before > 0 and c <= 0: res.append((p, -1))
    return res
def _shift(ev, k):
    return [(p + k, d) for p, d in ev]
def _reflect(ev, x):
    out = []
    for p, d in ev:
        if d > 0:      # début a  ->  fin x - a + 1, répétée d fois
            out.append((x - p + 1, -d))
        else:          # fin b+1  ->  début x - b = x - p + 1
            out.append((x - p + 1, -d))
    return out
def _pre_events(ev, kind, x):
    return _shift(ev, -x) if kind == "+" else sorted(_reflect(ev, x))
def _restrict(ev, lo, hi):
    # ev normalisé ; lo/hi peuvent être None (infini)
    cover_lo = False; cover_hi = False
    if lo is not None:
        c = 0
        for p, d in ev:
            if p <= lo: c += d
            else: break
        cover_lo = c > 0
    if hi is not None:
        c = 0
        for p, d in ev:
            if p <= hi: c += d
            else: break
        cover_hi = c > 0
    out = [(p, d) for p, d in ev if (lo is None or p > lo) and (hi is None or p <= hi + 1)]
    if cover_lo: out.append((lo, 1))
    if cover_hi: out.append((hi + 1, -1))
    return _norm_events(out)
def part2(d):
    ev = [(2026, 1), (2027, -1)]
    for (kind, x), cond in reversed(d):
        if cond is None:
            ev = _norm_events(_pre_events(ev, kind, x)); continue
        op, y = cond
        pe = _pre_events(ev, kind, x)
        if op == "<":
            taken = _restrict(pe, None, y - 1); skipped = _restrict(ev, y, None)
        else:
            taken = _restrict(pe, y + 1, None); skipped = _restrict(ev, None, y)
        ev = _norm_events(taken + skipped)
    total = 0; c = 0; start = None
    for p, dd in ev:
        before = c; c += dd
        if before <= 0 and c > 0: start = p
        if before > 0 and c <= 0: total += p - start
    assert c == 0 and start is not None
    return total
# <<< CODE 2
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
