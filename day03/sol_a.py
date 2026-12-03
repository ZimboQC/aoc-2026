"""AoC 2026 jour 3 — Foggy Forest. Paires d'arbres sur une même rangée → côté du carré."""
import sys
def parse(t): return [l for l in t.strip().splitlines() if l]
def part1(g):
    H=len(g); rows=[[j for j,c in enumerate(r) if c=='#'] for r in g]; n=0
    for i,js in enumerate(rows):
        for a in range(len(js)):
            for b in range(a+1,len(js)):
                d=js[b]-js[a]
                if i+d<H and g[i+d][js[a]]=='#' and g[i+d][js[b]]=='#': n+=1
    return n
def part2(g): return 0
if __name__ == "__main__":
    g = parse(open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read())
    print(part1(g)); print(part2(g))
