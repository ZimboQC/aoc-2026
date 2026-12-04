"""Jour 4 partie 2, version B : différences « interdites » par corrélation FFT, puis plus petit p sans multiple interdit."""
import sys, numpy as np
s = ''.join(open(sys.argv[1]).read().split()); n = len(s)
cols = 'roygbv'; M = 1 << (2*n).bit_length()
F = {c: np.fft.rfft(np.array([ch == c for ch in s], float), M) for c in cols}
bad = np.zeros(n, bool)
for a in cols:
    for b in cols:
        if a == b: continue
        corr = np.fft.irfft(np.conj(F[a]) * F[b], M)[:n]  # corr[d] = #i : s[i]=a, s[i+d]=b
        bad |= corr > 0.5
for p in range(1, n+1):
    if not bad[p::p].any(): print(p); break
