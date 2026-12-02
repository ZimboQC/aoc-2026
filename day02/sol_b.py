"""Jour 2, version B : simulation pas à pas sur le ruban infini."""
import sys
C = "roygbv"
def part1(prog):
    i = 0
    for ch in prog:
        i += 1
        while C[i % 6] != ch: i += 1
    return i
if __name__ == "__main__":
    prog = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read().strip()
    print(part1(prog))
