"""Partie 2, autre approche : par diagonales (chaque carré compté deux fois)."""
import sys
g=[l for l in open(sys.argv[1] if len(sys.argv)>1 else "input.txt").read().split() if l]
P=[(i,j) for i,r in enumerate(g) for j,c in enumerate(r) if c=='#']; S=set(P); n=0
for x in range(len(P)):
    i1,j1=P[x]
    for y in range(x+1,len(P)):
        i2,j2=P[y]
        si=i1+i2; sj=j1+j2; di=i2-i1; dj=j2-j1
        # centre (si/2,sj/2), demi-diagonale tournée (-dj/2, di/2)
        if (si-dj)%2: continue
        a=((si-dj)//2,(sj+di)//2); b=((si+dj)//2,(sj-di)//2)
        if a in S and b in S: n+=1
print(n//2)
