#!/usr/bin/awk -f
# AoC 2026 jour 2 — le robot en awk : une passe pour la partie 1 et les compteurs,
# puis le glouton (vider la couleur courante, sauter le plus loin) dans END.
BEGIN { for (i = 0; i < 6; i++) C[substr("roygbv", i + 1, 1)] = i }
{ n = length($0)
  for (i = 1; i <= n; i++) {
    ch = substr($0, i, 1); if (!(ch in C)) continue
    t = C[ch]; p1 += (t - pos + 5) % 6 + 1; pos = t; c[t]++
  } }
END {
  print p1
  pos = 0
  for (;;) {
    p2 += 6 * c[pos]; c[pos] = 0
    for (d = 5; d >= 1 && !c[(pos + d) % 6]; d--) ;
    if (!d) break
    t = (pos + d) % 6; p2 += d; c[t]--; pos = t
  }
  print p2
}
