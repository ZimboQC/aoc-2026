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
'''
EXAMPLE2 = None                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: None, 2: None}      # réponses de l'exemple, ex. {1: 16, 2: 45}
# >>> CODE 1
def parse(t): return lines(t)
def part1(d): return None
# <<< CODE 1
# >>> CODE 2
def part2(d): return None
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
