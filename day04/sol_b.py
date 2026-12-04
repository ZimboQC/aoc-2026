"""Jour 4 version B : force brute, on construit les instructions et on imprime le code-barres."""
import sys
def per(s):
    n = len(s)
    for p in range(1, n+1):
        ins = ['?']*p; ok = True
        for i,c in enumerate(s):
            if c == '?': continue
            if ins[i%p] == '?': ins[i%p] = c
        ins = [c if c != '?' else 'r' for c in ins]
        out = ''.join(ins[i%p] for i in range(n))
        if all(a == '?' or a == b for a,b in zip(s,out)): return p
print(sum(per(s) for s in open(sys.argv[1]).read().split()))
