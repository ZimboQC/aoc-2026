#!pypy
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False
EXAMPLE = '''[9] [*9] [/2] [1->9] [oct] [bksp]'''
EXAMPLE2 = None
EXPECT = {1: 4268, 2: 35332647}
def parse(t): return re.findall(r"\[([^\]]+)\]", t)
def press(v, b):
    if b == "oct": return int(oct(v)[2:])
    if b == "bksp": return v // 10
    if b[0] == "*": return v * int(b[1:])
    if b[0] == "/": return v // int(b[1:])
    if "->" in b:
        a, c = b.split("->"); s = str(v).replace(a, c); return int(s) if s else 0
    return int(b) if v == 0 else int(str(v) + b)
def part1(d, k=3):
    seen = set()
    def go(v, n):
        seen.add(v)
        if n: 
            for b in d: go(press(v, b), n - 1)
    go(0, k); return sum(seen)
def part2(d):
    reach = [False] * 10000; reach[0] = True; ch = True
    while ch:
        ch = False
        for v in range(10000):
            if reach[v]:
                for b in d:
                    w = press(v, b)
                    if w <= 9999 and not reach[w]: reach[w] = True; ch = True
    return sum(i for i in range(10000) if reach[i])
if __name__ == "__main__":
    f = part1 if L == 1 else part2
    ex = EXAMPLE2 if L == 2 and EXAMPLE2 else EXAMPLE
    if EXPECT.get(L) is None: print("ATTENTION", file=sys.stderr)
    else:
        IS_EX = True
        try: got = f(parse(ex.strip("\n")))
        finally: IS_EX = False
        assert got == EXPECT[L], f"ex {L}: {got} != {EXPECT[L]}"
    print(f(parse(read())))
