"""Partie 2 : arête canonique v=(a,b), a>0, b>=0 ; coins p, p+v, p+v+rot(v), p+rot(v)."""
import sys
g=[l for l in open(sys.argv[1] if len(sys.argv)>1 else "input.txt").read().split() if l]
P=[(i,j) for i,r in enumerate(g) for j,c in enumerate(r) if c=='#']; S=set(P); n=0
for (i,j) in P:
    for (k,l) in P:
        a=k-i; b=l-j
        if a>0 and b>=0:
            if (k-b,l+a) in S and (i-b,j+a) in S: n+=1
print(n)
