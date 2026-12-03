#!/usr/bin/awk -f
# AoC 2026 jour 3 — les carrés de la forêt en awk.
# Chaque ligne : on note les arbres (tableau associatif g["r,c"]) et leur liste en ordre de lecture.
# Dans END : pour chaque paire (p, q) avec v = q − p = (a, b), a > 0, b ≥ 0, on cherche les coins
# q + (−b, a) et p + (−b, a). Partie 1 = b = 0 ; partie 2 = tous.
BEGIN { h = t = 0 }          # h vide donnerait la clé ",c" au lieu de "0,c"
{ sub(/\r$/, "") }
length($0) {
  n = length($0)
  for (c = 1; c <= n; c++) if (substr($0, c, 1) == "#") { g[h "," c - 1]; R[t] = h; C[t++] = c - 1 }
  h++
}
END {
  for (x = 0; x < t; x++) {
    pr = R[x]; pc = C[x]
    for (y = x + 1; y < t; y++) {
      a = R[y] - pr; if (a <= 0) continue
      b = C[y] - pc; if (b < 0) continue
      if (((R[y] - b) "," (C[y] + a)) in g && ((pr - b) "," (pc + a)) in g) { p2++; if (!b) p1++ }
    }
  }
  print p1 + 0; print p2 + 0
}
