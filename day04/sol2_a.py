"""Jour 4 partie 2, version A : test direct de chaque période avec arrêt au premier conflit."""
import sys
def per(s):
    n = len(s)
    for p in range(1, n+1):
        ins = [None]*p; ok = True
        for i,c in enumerate(s):
            if c == '?': continue
            k = i % p; v = ins[k]
            if v is None: ins[k] = c
            elif v != c: ok = False; break
        if ok: return p
print(per(''.join(open(sys.argv[1]).read().split())))
