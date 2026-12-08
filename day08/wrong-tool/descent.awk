# AoC 2026 jour 8 — Word Pass, en awk (mawk ou gawk).
# Le « mauvais outil » : awk ne connaît que les nombres flottants (doubles). Ici ça passe quand même :
# p ≈ 1e14 et 8q+1 ≈ 8e14 sont < 2^53 ≈ 9,0e15, donc tous les entiers manipulés sont exacts.
# Même remontée que best.py : m = ⌊(√(8q+1) − 1)/2⌋ (corrigé à ±1), k = m+1, p ← 2m − (p − T(m)).
# Usage : awk -f descent.awk input.txt
BEGIN { FS = ":" }
NF >= 2 && $0 ~ /[^ ]/ {
  v = $2; gsub(/^[ \t]+|[ \t\r]+$/, "", v); nl++
  if (nl == 1) seed = v; else if (nl == 2) st = v + 0; else if (nl == 3) n = v + 0
}
function letter(p,   L0, q, m) {
  L0 = length(seed)
  while (p >= L0) {
    q = p - L0
    m = int((sqrt(8 * q + 1) - 1) / 2)
    while (m * (m + 1) / 2 > q) m--
    while ((m + 1) * (m + 2) / 2 <= q) m++
    p = 2 * m - (p - (L0 + m * (m + 1) / 2))
  }
  return substr(seed, p + 1, 1)
}
END {
  for (part = 0; part < 2; part++) {
    s = ""
    for (i = 0; i < n; i++) s = s letter(st - 1 + i + part * 100000000000000)
    print s
  }
}
