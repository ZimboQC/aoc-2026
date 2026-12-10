#!pypy
"""Gabarit. `aoc_fast.py wait N` le copie lui-même dans dayNN/solve_a.py avec EXAMPLE et EXPECT[1] déjà extraits de l'énoncé (la partie 2 ajoute EXPECT[2] / EXAMPLE2 sans toucher à part1).
`aoc_fast.py go N L` (code sur stdin) remplace seulement le bloc entre les marqueurs « # >>> CODE L » et « # <<< CODE L », puis lance la course : ne rien écrire hors de ces blocs.
Première ligne `#!pypy` : la course lance python3 ET pypy3 en parallèle (premier fini gagne) ; sans pypy3, ou si le script importe numpy/z3/sympy/scipy/networkx, python3 seul. (À la main : cp tools/template_solve.py dayNN/solve_a.py.)
Usage : python3 solve_a.py L   (L = 1 ou 2) ; lit input.txt dans le dossier courant ; la dernière ligne imprimée = la réponse."""
import sys; sys.path[:0] = ["/workspace/aoc-2026/tools"]
from aoclib import *
L = int(sys.argv[1]) if len(sys.argv) > 1 else 1
IS_EX = False                    # vrai pendant l'assertion sur l'exemple : K = 10 if IS_EX else 1000 (paramètre différent exemple/entrée)
EXAMPLE = '''
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
'''
EXAMPLE2 = '''
Initial state:
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 1 (right):
###################
#@#...#.@...#.@...#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 2 (right):
###################
#@#...#..@..#..@..#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 3 (right):
###################
#@#...#...@.#...@.#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 4 (right):
###################
#@#...#....@#....@#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 5 (down):
###################
#.#...#.....#....@#
#@#.#.#.###@#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 6 (left):
###################
#.#...#.....#...@.#
#@#.#.#.###@#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 7 (left):
###################
#.#...#.....#..@..#
#@#.#.#.###@#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 8 (left):
###################
#.#...#.....#.@...#
#@#.#.#.###@#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 9 (left):
###################
#.#...#.....#@....#
#@#.#.#.###@#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 10 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#@#####
#@..#.#.#.#@#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

After instruction 11 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#@#...#
#@#####.#.#@#.#.#.#
#....S#...#S#...#S#
###################

After instruction 12 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#@#.#.#
#@...S#...#@#...#S#
###################

After instruction 13 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#@...S#...#@#@..#S#
###################

After instruction 14 (right):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#.@..S#...#@#.@.#S#
###################

After instruction 15 (right):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#..@.S#...#@#..@#S#
###################

After instruction 16 (up):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#@#.#@#.#
#..@.S#...#S#...#S#
###################

After instruction 17 (up):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#@#.#@..#
#.#####.#.#.#.#.#.#
#..@.S#...#S#...#S#
###################

After instruction 18 (right):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#@#.#.@.#
#.#####.#.#.#.#.#.#
#...@S#...#S#...#S#
###################

After instruction 19 (right):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#@#.#..@#
#.#####.#.#.#.#.#.#
#....@#...#S#...#S#
###################

After instruction 20 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#@#.#.#@#
#....@#...#S#...#S#
###################

After instruction 21 (down):
###################
#.#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....@#...#@#...#@#
###################
'''                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: 48384, 2: 34}
# >>> CODE 1
def parse(t): return paras(t)
def solve_region(g):
    H=len(g); W=max(len(r) for r in g)
    R=[(r,c) for r in range(H) for c in range(len(g[r])) if g[r][c]=='@']
    S=[(r,c) for r in range(H) for c in range(len(g[r])) if g[r][c]=='S']
    def nb(p):
        r,c=p
        for dr,dc in N4:
            q=(r+dr,c+dc)
            if 0<=q[0]<H and 0<=q[1]<len(g[q[0]]) and g[q[0]][q[1]]!='#': yield q
    D=[]
    for p in R:
        d=bfs(p,nb)
        D.append([d.get(s,10**9) for s in S])
    dp={0:0}
    for i in range(len(R)):
        nd={}
        for m,v in dp.items():
            for j in range(len(S)):
                if not m>>j&1:
                    k=m|1<<j; w=v+D[i][j]
                    if w<nd.get(k,1<<60): nd[k]=w
        dp=nd
    return min(dp.values())
def part1(d): return prod(solve_region(g) for g in d)
# <<< CODE 1
# >>> CODE 2
EXAMPLE2 = None
EXPECT = {1: 48384, 2: 11424}

def reg2(g):
    G={(r,c):ch for r,row in enumerate(g) for c,ch in enumerate(row)}
    seenc=set(); robs=[]
    for p,ch in G.items():
        if ch=='@':
            cs=sorted(flood([p],lambda q:G.get(q,'#')!='#'))
            ix={q:i for i,q in enumerate(cs)}
            T=[[ix.get((q[0]+dr,q[1]+dc),i) for i,q in enumerate(cs)] for dr,dc in N4]
            gl=[i for i,q in enumerate(cs) if G[q]=='S']
            robs.append((len(cs),T,gl,ix[p]))
    assert len({id(0)})
    n=len(robs); K=min(3,n)
    from itertools import combinations as CB
    pdbs=[]
    for tri in CB(range(n),K):
        sz=[robs[i][0] for i in tri]
        # predecessor lists per robot per dir
        P=[[[[] for _ in range(robs[i][0])] for _ in range(4)] for i in tri]
        for a,i in enumerate(tri):
            for d in range(4):
                for x,y in enumerate(robs[i][1][d]): P[a][d][y].append(x)
        mult=[1]*K
        for a in range(1,K): mult[a]=mult[a-1]*sz[a-1]
        tot=mult[-1]*sz[-1]
        D=[-1]*tot
        q=[]
        for combo in product(*[robs[i][2] for i in tri]):
            c=sum(v*m for v,m in zip(combo,mult)); D[c]=0; q.append(combo)
        h=0
        while q:
            nq=[]
            for st in q:
                for d in range(4):
                    for pre in product(*[P[a][d][st[a]] for a in range(K)]):
                        c=sum(v*m for v,m in zip(pre,mult))
                        if D[c]<0: D[c]=h+1; nq.append(pre)
            q=nq; h+=1
        pdbs.append((tri,mult,D))
    def H(s):
        b=0
        for tri,mult,D in pdbs:
            c=0
            for a,i in enumerate(tri): c+=s[i]*mult[a]
            v=D[c]
            if v<0: return 10**9
            if v>b: b=v
        return b
    s0=tuple(r[3] for r in robs)
    goal=[set(r[2]) for r in robs]
    Ts=[r[1] for r in robs]
    gs={s0:0}; pq=[(H(s0),0,s0)]
    while pq:
        f,gc,s=heappop(pq)
        if gc>gs[s]: continue
        if all(s[i] in goal[i] for i in range(n)): return gc
        for d in range(4):
            ns=tuple(Ts[i][d][s[i]] for i in range(n))
            if gc+1<gs.get(ns,1<<30):
                gs[ns]=gc+1; heappush(pq,(gc+1+H(ns),gc+1,ns))
def part2(d): return prod(reg2(g) for g in d)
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
