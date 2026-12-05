#!/usr/bin/awk -f
# AoC 2026 jour 5 — Rhythmic Factory en awk.
# Les boutons sont des chaînes ; press() fait tout en texte, comme l'énoncé :
# ajout = concaténation, [A->B] = gsub, [oct] = sprintf("%o"), puis +0 (« 02 » vaut 2).
# Partie 1 : trois couches. Partie 2 : parcours en largeur, tableau associatif « vu », file.
function press(v, b,   s, p) {
    if (b == "oct") return sprintf("%o", v) + 0
    if (b == "bksp") return int(v / 10)
    if (b ~ /^\*/) return v * substr(b, 2)
    if (b ~ /^\//) return int(v / substr(b, 2))
    if ((p = index(b, "->")) > 0) { s = v ""; gsub(substr(b, 1, p - 1), substr(b, p + 2), s); return s + 0 }
    return v == 0 ? b + 0 : (v b) + 0
}
{ while (match($0, /\[[^]]+\]/)) { bt[++nb] = substr($0, RSTART + 1, RLENGTH - 2); $0 = substr($0, RSTART + RLENGTH) } }
END {
    vu[0] = 1; cur[0] = 1; s1 = 0
    for (k = 1; k <= 3; k++) {
        split("", nx)
        for (v in cur) for (j = 1; j <= nb; j++) { w = press(v + 0, bt[j]); if (!(w in vu)) { vu[w] = 1; nx[w] = 1 } }
        split("", cur); for (w in nx) cur[w] = 1
    }
    for (v in vu) s1 += v
    split("", vu); vu[0] = 1; q[1] = 0; h = 1; t = 1; s2 = 0
    while (h <= t) {
        v = q[h++]; s2 += v
        for (j = 1; j <= nb; j++) { w = press(v, bt[j]); if (w <= 9999 && !(w in vu)) { vu[w] = 1; q[++t] = w } }
    }
    printf "%d\n%d\n", s1, s2
}
