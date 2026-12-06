# AoC 2026 jour 6 — Obscured Airfield, en awk (mawk ou gawk).
# Tableaux associatifs : nb[u] = degré, v[u,i] = i-ème voisin. Grille dépliée depuis le plus petit
# coin : rangée 0 le long du bord (voisin de degré < 4 qui n'est pas le précédent), puis
# g[r,j] = l'unique voisin de g[r-1,j] qui n'est ni g[r-2,j] ni g[r-1,j±1].
# Partie 1 : g[k/2,k/2]. Partie 2 : 8 matrices, translation par la lumière 1, contrôle par 2 et 3.
# Usage : awk -f unfold.awk ../input.txt        (exemple : awk -v ex=1 -f unfold.awk ../example.txt)
function add(a, b,   i) {
    for (i = 1; i <= nb[a]; i++) if (v[a, i] == b) return
    v[a, ++nb[a]] = b; v[b, ++nb[b]] = a
}
BEGIN { FS = "[-,]" }
NF >= 2 { for (i = 2; i <= NF; i++) add($1 + 0, $i + 0) }
END {
    n = 0; c = ""
    for (u in nb) { n++; if (nb[u] == 2 && (c == "" || u + 0 < c)) c = u + 0 }
    k = int(sqrt(n) + 0.5)
    if (k * k != n || k % 2 == 0 || c == "") { print "pas une grille carrée impaire" > "/dev/stderr"; exit 1 }
    g[0, 0] = c; g[0, 1] = v[c, 1]
    for (j = 2; j < k; j++) {
        p = g[0, j - 2]; q = g[0, j - 1]; cnt = 0
        for (i = 1; i <= nb[q]; i++) { w = v[q, i]; if (w != p && nb[w] < 4) { nx = w; cnt++ } }
        if (cnt != 1) { print "bord ambigu" > "/dev/stderr"; exit 1 }
        g[0, j] = nx
    }
    for (r = 1; r < k; r++) for (j = 0; j < k; j++) {
        up = g[r - 1, j]
        b1 = j > 0 ? g[r - 1, j - 1] : -1; b2 = j + 1 < k ? g[r - 1, j + 1] : -1; b3 = r >= 2 ? g[r - 2, j] : -1
        cnt = 0
        for (i = 1; i <= nb[up]; i++) { w = v[up, i]; if (w != b1 && w != b2 && w != b3) { nx = w; cnt++ } }
        if (cnt != 1) { print "case ambiguë" > "/dev/stderr"; exit 1 }
        g[r, j] = nx; X[nx] = j; Y[nx] = r
    }
    for (j = 0; j < k; j++) { X[g[0, j]] = j; Y[g[0, j]] = 0 }
    print g[int(k / 2), int(k / 2)]
    if (ex) { split("11 20 10 22 12 20", T, " "); t = 7 } else { split("47 30 29 59 56 35", T, " "); t = 2026 }
    split("1 0 0 1 0 -1 1 0 -1 0 0 -1 0 1 -1 0 1 0 0 -1 -1 0 0 1 0 1 1 0 0 -1 -1 0", M, " ")
    sol = ""
    for (m = 0; m < 8; m++) {
        a = M[4*m+1]; b = M[4*m+2]; cc = M[4*m+3]; d = M[4*m+4]
        tx = T[1] - (a * X[1] + b * Y[1]); ty = T[2] - (cc * X[1] + d * Y[1])
        if (a * X[2] + b * Y[2] + tx == T[3] && cc * X[2] + d * Y[2] + ty == T[4] &&
            a * X[3] + b * Y[3] + tx == T[5] && cc * X[3] + d * Y[3] + ty == T[6]) {
            s = (a * X[t] + b * Y[t] + tx) "," (cc * X[t] + d * Y[t] + ty)
            if (sol != "" && sol != s) { print "orientation non unique" > "/dev/stderr"; exit 1 }
            sol = s
        }
    }
    print sol
}
