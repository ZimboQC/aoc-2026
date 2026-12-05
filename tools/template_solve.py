"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1) :
vérifier d'un coup d'œil ce qui est affiché, puis écrire parse, part1, part2. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse.
Pour lancer solve_b sous pypy3, la première ligne du fichier doit être exactement : #!pypy"""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
'''
EXAMPLE2 = None                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: None, 2: None}      # réponses de l'exemple, ex. {1: 16, 2: 45}
def parse(t): return lines(t)
def part1(d): return None
def part2(d): return None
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
