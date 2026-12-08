#!pypy
"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1).
`aoc_fast.py go N L` (code sur stdin) remplace seulement le bloc entre les marqueurs « # >>> CODE L » et « # <<< CODE L », puis lance la course : ne rien écrire hors de ces blocs.
Première ligne `#!pypy` : la course lance python3 ET pypy3 en parallèle (premier fini gagne) ; sans pypy3, ou si le script importe numpy/z3/sympy/scipy/networkx, python3 seul. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse."""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
Seed: abcde
Password start: 60
Password length: 8
'''
EXAMPLE2 = None                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: 'dceacbed', 2: 'edebcaac'}
# >>> CODE 1
def parse(t):
    l = lines(t)
    return l[0].split(": ")[1].strip(), ints(l[1])[0], ints(l[2])[0]
def part1(d):
    s, st, n = d
    s = list(s); k = 1
    while len(s) < st - 1 + n:
        s += s[k-1:2*k-1][::-1]; k += 1
    return "".join(s[st-1:st-1+n])
# <<< CODE 1
# >>> CODE 2
def part2(d):
    s, st, n = d
    L0 = len(s); st += 100000000000000
    def ch(p):
        while p >= L0:
            q = p - L0
            k = (isqrt(8*q+1)-1)//2
            while k*(k+1)//2 > q: k -= 1
            while (k+1)*(k+2)//2 <= q: k += 1
            k += 1
            j = p - (L0 + (k-1)*k//2)
            p = 2*k-2-j
        return s[p]
    return "".join(ch(st-1+i) for i in range(n))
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
