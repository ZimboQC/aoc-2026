# Jour 11 — Sprawling Warehouse, en awk (mauvais outil, bonne réponse).
# Partie 1 : interprétation depuis acc = 2026.
# Partie 2 : remontée du programme ; l'ensemble des entrées possibles est une union d'intervalles fermés.
# Les nombres restent sous 2^53, donc les doubles d'awk sont exacts.
# Usage : awk -f warehouse.awk input.txt   -> deux lignes.
BEGIN { np = 0; NEG = -1e18; POS = 1e18 }
NF > 0 {
    np++
    line = $0
    cop[np] = ""
    i = index(line, " if acc ")
    if (i > 0) {
        c = substr(line, i + 8)
        split(c, cf, " ")
        cop[np] = cf[1]; y[np] = cf[2] + 0
        line = substr(line, 1, i - 1)
    }
    split(line, eq, "=")
    rhs = eq[2]
    sub(/^ +/, "", rhs)
    if (rhs ~ /^acc \+/) { kind[np] = "+"; x[np] = substr(rhs, 6) + 0 }
    else { split(rhs, rf, " "); kind[np] = "-"; x[np] = rf[1] + 0 }
}
END {
    # partie 1
    acc = 2026
    for (k = 1; k <= np; k++) {
        run = 1
        if (cop[k] == "<" && !(acc < y[k])) run = 0
        if (cop[k] == ">" && !(acc > y[k])) run = 0
        if (run) acc = (kind[k] == "+") ? acc + x[k] : x[k] - acc
    }
    p1 = acc
    # partie 2 : intervalles LO[1..n], HI[1..n]
    n = 1; LO[1] = 2026; HI[1] = 2026
    for (k = np; k >= 1; k--) {
        if (cop[k] == "<") { tl = NEG; th = y[k] - 1; sl = y[k]; sh = POS }
        else { tl = y[k] + 1; th = POS; sl = NEG; sh = y[k] }
        m = 0
        for (j = 1; j <= n; j++) {
            if (kind[k] == "+") { pa = LO[j] - x[k]; pb = HI[j] - x[k] }
            else { pa = x[k] - HI[j]; pb = x[k] - LO[j] }
            if (cop[k] != "") { if (pa < tl) pa = tl; if (pb > th) pb = th }
            m++; TL[m] = pa; TH[m] = pb
        }
        if (cop[k] != "") {
            for (j = 1; j <= n; j++) {
                a = LO[j]; b = HI[j]
                if (a < sl) a = sl
                if (b > sh) b = sh
                m++; TL[m] = a; TH[m] = b
            }
        }
        n = norm(m)
    }
    p2 = 0
    for (j = 1; j <= n; j++) {
        if (LO[j] <= NEG || HI[j] >= POS) { print "preimage infinie" > "/dev/stderr"; exit 1 }
        p2 += HI[j] - LO[j] + 1
    }
    printf "%d\n%d\n", p1, p2
}
# retire les vides, trie par borne basse (tri fusion), fusionne ; renvoie le nombre d'intervalles
function norm(m,    w, j, kk) {
    w = 0
    for (j = 1; j <= m; j++) if (TL[j] <= TH[j]) { w++; UL[w] = TL[j]; UH[w] = TH[j] }
    if (w > 1) msort(1, w)
    kk = 0
    for (j = 1; j <= w; j++) {
        if (kk > 0 && UL[j] <= HI[kk] + 1) { if (UH[j] > HI[kk]) HI[kk] = UH[j] }
        else { kk++; LO[kk] = UL[j]; HI[kk] = UH[j] }
    }
    return kk
}
function msort(l, r,    mid) {
    if (l >= r) return
    mid = int((l + r) / 2)
    msort(l, mid); msort(mid + 1, r)
    merge(l, mid, r)
}
function merge(l, mid, r,    i, j, q) {
    i = l; j = mid + 1; q = l
    while (i <= mid && j <= r) {
        if (UL[i] <= UL[j]) { VL[q] = UL[i]; VH[q] = UH[i]; i++ }
        else { VL[q] = UL[j]; VH[q] = UH[j]; j++ }
        q++
    }
    while (i <= mid) { VL[q] = UL[i]; VH[q] = UH[i]; i++; q++ }
    while (j <= r) { VL[q] = UL[j]; VH[q] = UH[j]; j++; q++ }
    for (q = l; q <= r; q++) { UL[q] = VL[q]; UH[q] = VH[q] }
}
