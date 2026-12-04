#!/usr/bin/awk -f
# AoC 2026 jour 4 — Perilous Pier en awk.
# per(s) : plus petit p tel que chaque colonne r (caractères r, r+p, …) n'a qu'une couleur
# connue ; on passe au p suivant au premier conflit. Partie 1 : chaque ligne ; partie 2 : tout recollé.
function per(s,   n, p, r, i, c, c0, ok) {
  n = length(s)
  for (p = 1; p <= n; p++) {
    ok = 1
    for (r = 1; r <= p && ok; r++) {
      c0 = ""
      for (i = r; i <= n; i += p) {
        c = substr(s, i, 1)
        if (c == "?") continue
        if (c0 == "") c0 = c; else if (c != c0) { ok = 0; break }
      }
    }
    if (ok) return p
  }
  return 0
}
{ gsub(/[ \r]/, ""); if ($0 != "") { t += per($0); all = all $0 } }
END { print t + 0; print per(all) }
