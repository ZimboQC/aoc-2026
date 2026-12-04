"""Jour 4 version A : plus petite période p telle que chaque classe i mod p n'a qu'une couleur connue."""
import sys
def per(s):
    for p in range(1, len(s)+1):
        if all(len({c for c in s[r::p] if c != '?'}) <= 1 for r in range(p)): return p
def part1(L): return sum(per(s) for s in L)
if __name__ == "__main__":
    L = open(sys.argv[1]).read().split()
    print(part1(L))
