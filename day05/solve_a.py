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
    cur = {0}; seen = {0}
    for _ in range(k):
        cur = {press(v, b) for v in cur for b in d}; seen |= cur
    return sum(seen)
def part2(d):
    seen = {0}; q = deque([0])
    while q:
        v = q.popleft()
        for b in d:
            w = press(v, b)
            if w > 9999: w = v
            if w not in seen: seen.add(w); q.append(w)
    return sum(seen)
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
