"""AoC 2026 jour 2 — Fulminating Farmland. Arithmétique modulo 6."""
import sys
C = "roygbv"
def part1(prog):
    pos = 0; tot = 0
    for ch in prog:
        t = C.index(ch); d = (t - pos - 1) % 6 + 1
        tot += d; pos = t
    return tot
def part2(prog):
    cnt = [prog.count(c) for c in C]; pos = 0; tot = 0
    for _ in range(len(prog)):
        for d in range(6, 0, -1):
            t = (pos + d) % 6
            if cnt[t]:
                cnt[t] -= 1; tot += d; pos = t; break
    return tot
if __name__ == "__main__":
    prog = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read().strip()
    print(part1(prog)); print(part2(prog))
