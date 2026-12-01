"""AoC 2026 jour 1 — Dusty Shed. Comptage des IDs (Counter), O(n + k log k)."""
import sys
from collections import Counter
from math import prod

def counts(text):
    return Counter(int(x) for x in text.split())

def part1(c):  # produit des 3 IDs les plus fréquents
    return prod(v for v, _ in sorted(c.items(), key=lambda kv: -kv[1])[:3])

def part2(c):  # produit des 3 IDs les moins fréquents
    return prod(v for v, _ in sorted(c.items(), key=lambda kv: kv[1])[:3])

if __name__ == "__main__":
    c = counts(open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read())
    print(part1(c)); print(part2(c))
