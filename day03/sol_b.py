"""Force brute : chaque coin haut-gauche × chaque taille."""
import sys
g=[l for l in open(sys.argv[1] if len(sys.argv)>1 else "input.txt").read().split() if l]
H=len(g); W=len(g[0]); n=0
for i in range(H):
    for j in range(W):
        if g[i][j]!='#': continue
        for d in range(1,min(H-i,W-j)):
            if g[i][j+d]=='#' and g[i+d][j]=='#' and g[i+d][j+d]=='#': n+=1
print(n)
