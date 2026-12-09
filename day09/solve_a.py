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
D={(-1,0):0,(0,1):1,(1,0):2,(0,-1):3}
SH={'|':5,'-':10,'F':6,'7':12,'L':3,'J':9}
DV=[(-1,0),(0,1),(1,0),(0,-1)]
def parse(t): return [l for l in t.strip('\n').split('\n')]
def part1(g):
    R=len(g);C=max(len(l) for l in g)
    g=[l.ljust(C,'#') for l in g]
    dom={}
    for r in range(R):
        for c in range(C):
            ch=g[r][c]
            if ch=='#': continue
            dom[(r,c)]={SH[ch]} if ch in SH else set(SH.values())
    from collections import deque
    q=deque(dom)
    inq=set(dom)
    while q:
        p=q.popleft();inq.discard(p)
        r,c=p;new=set()
        for s in dom[p]:
            ok=True
            for k,(dr,dc) in enumerate(DV):
                has=(s>>k)&1
                n=(r+dr,c+dc)
                if n not in dom:
                    if has: ok=False;break
                else:
                    o=(k+2)%4
                    if not any(((t>>o)&1)==has for t in dom[n]): ok=False;break
            if ok: new.add(s)
        if new!=dom[p]:
            dom[p]=new
            for dr,dc in DV:
                n=(r+dr,c+dc)
                if n in dom and n not in inq: inq.add(n);q.append(n)
    cost={5:2,10:3,6:5,12:7,3:11,9:13}
    return sum(cost[next(iter(v))]*(1+r+1000*c) for (r,c),v in dom.items() if len(v)==1)
# <<< CODE 1
# >>> CODE 2
def part2(g):
    from z3 import Bool, Solver, PbEq, Or, Not, sat, is_true
    R=len(g);C=max(map(len,g));g=[l.ljust(C,'#') for l in g]
    ok=lambda r,c:0<=r<R and 0<=c<C and g[r][c]!='#'
    DV=[(-1,0),(0,1),(1,0),(0,-1)]
    SH={'|':(0,2),'-':(1,3),'F':(1,2),'7':(2,3),'L':(0,1),'J':(0,3)}
    COST={(0,2):2,(1,3):3,(1,2):5,(2,3):7,(0,1):11,(0,3):13}
    cells=[(r,c) for r in range(R) for c in range(C) if g[r][c]!='#']
    V={}
    def ev(r,c,k):
        dr,dc=DV[k];r2,c2=r+dr,c+dc
        if not ok(r2,c2): return None
        a,b=min((r,c),(r2,c2)),max((r,c),(r2,c2))
        if (a,b) not in V: V[(a,b)]=Bool(f"e{a[0]}_{a[1]}_{b[0]}_{b[1]}")
        return V[(a,b)]
    s=Solver()
    for r,c in cells:
        es=[ev(r,c,k) for k in range(4)]
        s.add(PbEq([(e,1) for e in es if e is not None],2))
        if g[r][c] in SH:
            for k in range(4):
                if es[k] is None: continue
                s.add(es[k] if k in SH[g[r][c]] else Not(es[k]))
    while True:
        assert s.check()==sat
        m=s.model()
        on={k for k,v in V.items() if is_true(m.eval(v,model_completion=True))}
        adj={}
        for a,b in on: adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
        seen=set();comps=[]
        for p in cells:
            if p in seen: continue
            st=[p];seen.add(p);comp=[p]
            while st:
                x=st.pop()
                for y in adj.get(x,[]):
                    if y not in seen: seen.add(y);st.append(y);comp.append(y)
            comps.append(comp)
        if len(comps)==1: break
        for comp in comps:
            S=set(comp);bd=[]
            for r,c in comp:
                for k in range(4):
                    e=ev(r,c,k)
                    if e is None: continue
                    dr,dc=DV[k]
                    if (r+dr,c+dc) not in S: bd.append(e)
            s.add(Or(bd))
    tot=0
    for r,c in cells:
        ks=tuple(k for k in range(4) if (lambda e: e is not None and ((min((r,c),(r+DV[k][0],c+DV[k][1])),max((r,c),(r+DV[k][0],c+DV[k][1]))) in on))(ev(r,c,k)))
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
