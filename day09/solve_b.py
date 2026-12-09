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
...#..
......
F...F.
L..7..
......
...#..
'''
EXAMPLE2 = '''
F-7#F7
L.....
F..JF.
L..7..
F.....
L-J#LJ
'''                  # exemple propre à la partie 2 (sinon EXAMPLE sert aux deux)
EXPECT = {1: 290521, 2: 662985}
# >>> CODE 1
DV=[(-1,0),(0,1),(1,0),(0,-1)]
SH={'|':(0,2),'-':(1,3),'F':(1,2),'7':(2,3),'L':(0,1),'J':(0,3)}
COST={(0,2):2,(1,3):3,(1,2):5,(2,3):7,(0,1):11,(0,3):13}
def parse(t): return t.strip('\n').split('\n')
def part1(g):
    R=len(g);C=max(map(len,g));g=[l.ljust(C,'#') for l in g]
    ok=lambda r,c:0<=r<R and 0<=c<C and g[r][c]!='#'
    E={}
    def key(r,c,k):
        dr,dc=DV[k];r2,c2=r+dr,c+dc
        return (min((r,c),(r2,c2)),max((r,c),(r2,c2)))
    cells=[(r,c) for r in range(R) for c in range(C) if g[r][c]!='#']
    for r,c in cells:
        for k in range(4):
            dr,dc=DV[k]
            if not ok(r+dr,c+dc): E[key(r,c,k)]=0
        if g[r][c] in SH:
            s=SH[g[r][c]]
            for k in range(4): E[key(r,c,k)]=1 if k in s else 0
    ch=True
    while ch:
        ch=False
        for r,c in cells:
            ks=[key(r,c,k) for k in range(4)]
            vs=[E.get(x) for x in ks]
            t=vs.count(1);f=vs.count(0)
            if t==2 and f<2:
                for x,v in zip(ks,vs):
                    if v is None: E[x]=0;ch=True
            elif f==2 and t<2:
                for x,v in zip(ks,vs):
                    if v is None: E[x]=1;ch=True
    tot=0
    for r,c in cells:
        vs=tuple(k for k in range(4) if E.get(key(r,c,k))==1)
        if len(vs)==2: tot+=COST[vs]*(1+r+1000*c)
    return tot
# <<< CODE 1
# >>> CODE 2
# Phase B : code de la nuit inchangé. Il avait planté (ModuleNotFoundError : scipy absent pour python3) ;
# réparé hors course en installant scipy 1.18.1 (pip --user). Redonne 8752893467 en ~3,7 s, sans z3.
def part2(g):
    import numpy as np
    from scipy.optimize import milp, LinearConstraint, Bounds
    from scipy.sparse import lil_matrix, csr_matrix, vstack
    R=len(g);C=max(map(len,g));g=[l.ljust(C,'#') for l in g]
    ok=lambda r,c:0<=r<R and 0<=c<C and g[r][c]!='#'
    DV=[(-1,0),(0,1),(1,0),(0,-1)]
    SH={'|':(0,2),'-':(1,3),'F':(1,2),'7':(2,3),'L':(0,1),'J':(0,3)}
    COST={(0,2):2,(1,3):3,(1,2):5,(2,3):7,(0,1):11,(0,3):13}
    cells=[(r,c) for r in range(R) for c in range(C) if g[r][c]!='#']
    ci={p:i for i,p in enumerate(cells)}
    E=[];eid={}
    for r,c in cells:
        for dr,dc in ((0,1),(1,0)):
            if ok(r+dr,c+dc): eid[((r,c),(r+dr,c+dc))]=len(E);E.append(((r,c),(r+dr,c+dc)))
    n=len(E);lo=np.zeros(n);hi=np.ones(n)
    def ce(r,c,k):
        dr,dc=DV[k];q=(r+dr,c+dc)
        return eid.get((min((r,c),q),max((r,c),q)))
    for r,c in cells:
        if g[r][c] in SH:
            for k in range(4):
                e=ce(r,c,k)
                if e is None: continue
                if k in SH[g[r][c]]: lo[e]=1
                else: hi[e]=0
    A=lil_matrix((len(cells),n))
    for j,(a,b) in enumerate(E): A[ci[a],j]=1;A[ci[b],j]=1
    cons=[LinearConstraint(csr_matrix(A),2,2)]
    while True:
        res=milp(np.zeros(n),integrality=np.ones(n),bounds=Bounds(lo,hi),constraints=cons)
        x=np.round(res.x).astype(int)
        par=list(range(len(cells)))
        def f(i):
            while par[i]!=i: par[i]=par[par[i]];i=par[i]
            return i
        for j in np.nonzero(x)[0]:
            a,b=E[j];par[f(ci[a])]=f(ci[b])
        roots={}
        for i in range(len(cells)): roots.setdefault(f(i),[]).append(i)
        if len(roots)==1: break
        cut=lil_matrix((len(roots),n))
        for t,(rt,mem) in enumerate(roots.items()):
            for j,(a,b) in enumerate(E):
                if (f(ci[a])==rt)!=(f(ci[b])==rt): cut[t,j]=1
        cons.append(LinearConstraint(csr_matrix(cut),2,np.inf))
    tot=0
    for r,c in cells:
        ks=tuple(k for k in range(4) if ce(r,c,k) is not None and x[ce(r,c,k)])
        tot+=COST[ks]*(1+r+1000*c)
    return tot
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
