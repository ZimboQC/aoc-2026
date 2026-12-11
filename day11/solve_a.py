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
def parse(t):
    prog = []
    for line in lines(t):
        cond = None
        if " if " in line:
            line, c = line.split(" if ")
            parts = c.split()
            cond = (parts[1], int(parts[2]))
        rhs = line.split("=")[1].split()
        if rhs[0] == "acc":
            op = ("+", int(rhs[2]))
        else:
            op = ("-", int(rhs[0]))
        prog.append((op, cond))
    return prog
def part1(d):
    acc = 2026
    for (kind, x), cond in d:
        if cond is not None:
            op, y = cond
            if op == "<" and not acc < y: continue
            if op == ">" and not acc > y: continue
        acc = acc + x if kind == "+" else x - acc
    return acc
# <<< CODE 1
# >>> CODE 2
NEG = float("-inf"); POS = float("inf")
def _norm(ivs):
    out = []
    for lo, hi in sorted(ivs):
        if lo > hi: continue
        if out and lo <= out[-1][1] + 1: out[-1] = (out[-1][0], max(out[-1][1], hi))
        else: out.append((lo, hi))
    return out
def _inter(ivs, lo, hi):
    return _norm([(max(a, lo), min(b, hi)) for a, b in ivs])
def _pre(ivs, kind, x):
    if kind == "+": return [(a - x, b - x) for a, b in ivs]
    return [(x - b, x - a) for a, b in ivs]
def part2(d):
    S = [(2026, 2026)]
    for (kind, x), cond in reversed(d):
        if cond is None:
            S = _norm(_pre(S, kind, x)); continue
        op, y = cond
        if op == "<": taken_dom, skip_dom = (NEG, y - 1), (y, POS)
        else: taken_dom, skip_dom = (y + 1, POS), (NEG, y)
        S = _norm(_inter(_pre(S, kind, x), *taken_dom) + _inter(S, *skip_dom))
    tot = 0
    for a, b in S:
        assert a != NEG and b != POS, "préimage infinie"
        tot += b - a + 1
    return tot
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
