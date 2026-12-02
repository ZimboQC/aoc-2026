"""Jour 2 partie 2, version B : force brute, à chaque pas on essaie chaque instruction restante sur le ruban."""
import sys
C = "roygbv"
def dist(i, ch):
    j = i + 1
    while C[j % 6] != ch: j += 1
    return j
def part2(prog):
    rest = list(prog); i = 0
    while rest:
        best = max(range(len(rest)), key=lambda k: dist(i, rest[k]) - i)
        i = dist(i, rest.pop(best))
    return i
if __name__ == "__main__":
    print(part2(open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read().strip()))
