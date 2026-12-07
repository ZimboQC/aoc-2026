# AoC 2026 jour 7 — Lava Flows, en awk (mawk ou gawk). Même algorithme que best.py :
# union-find pondéré pour « at » / « from » (origine « @ »), puis Gauss–Jordan sur les « between »
# réécrits sur les racines, modulo P = 94 906 249 : awk ne connaît que les doubles, et P² + 2P < 2^53,
# donc chaque produit a·b + c reste un entier exact. Un lieu non déterminé donne « ? ».
# Usage : awk -f gauss.awk ../input.txt
function find(v) {               # → racine ; FX, FY = décalage (pos(v) = pos(racine) + décalage)
    FX = 0; FY = 0
    if (!(v in par)) { par[v] = v; ox[v] = 0; oy[v] = 0 }
    while (par[v] != v) { FX += ox[v]; FY += oy[v]; v = par[v] }
    return v
}
function unite(a, b, dx, dy,   ra, rb, ax, ay, kx, ky, t) {   # pos(a) − pos(b) = (dx, dy)
    ra = find(a); ax = FX; ay = FY; rb = find(b)
    if (ra == rb) { if (ax - FX != dx || ay - FY != dy) { print "contradiction" > "/dev/stderr"; exit 1 } return }
    kx = dx + FX - ax; ky = dy + FY - ay
    if (ra == "@") { t = ra; ra = rb; rb = t; kx = -kx; ky = -ky }
    par[ra] = rb; ox[ra] = kx; oy[ra] = ky
}
function md(v) { v = v % P; return v < 0 ? v + P : v }
function pw(a, e,   r) { r = 1; a = a % P; while (e > 0) { if (e % 2 == 1) r = (r * a) % P; a = (a * a) % P; e = int(e / 2) } return r }
function answer(t,   q, c, row, k, vx, vy) {
    if (!(t in par)) return "?"
    q = find(t)
    if (q == "@") return FX "," FY
    if (!(q in col)) return "?"
    c = col[q]; if (!(c in piv)) return "?"
    row = piv[c]
    for (k = 0; k < nc; k++) if (k != c && M[row, k] != 0) return "?"
    vx = M[row, nc]; vy = M[row, nc + 1]
    if (vx > P / 2) vx -= P
    if (vy > P / 2) vy -= P
    return (vx + FX) "," (vy + FY)
}
BEGIN { P = 94906249; par["@"] = "@"; ox["@"] = 0; oy["@"] = 0 }
$2 == "is" && $3 == "at"      { split($4, xy, ","); find($1); unite($1, "@", xy[1] + 0, xy[2] + 0); next }
$2 == "is" && $3 == "between" { find($1); find($4); find($6); n++; BN[n] = $1; BA[n] = $4; BB[n] = $6; next }
$2 == "is" && $4 == "from"    { split($3, xy, ","); find($1); find($5); unite($1, $5, xy[1] + 0, xy[2] + 0); next }
END {
    nc = 0
    for (r = 1; r <= n; r++) {
        cx = 0; cy = 0
        for (j = 1; j <= 3; j++) {
            v = (j == 1) ? BN[r] : (j == 2) ? BA[r] : BB[r]; cf = (j == 1) ? 2 : -1
            q = find(v); cx -= cf * FX; cy -= cf * FY
            if (q != "@") { if (!(q in col)) col[q] = nc++; R[r, col[q]] += cf }
        }
        RX[r] = cx; RY[r] = cy
    }
    for (r = 1; r <= n; r++) {
        for (k = 0; k < nc; k++) M[r, k] = ((r, k) in R) ? md(R[r, k]) : 0
        M[r, nc] = md(RX[r]); M[r, nc + 1] = md(RY[r])
    }
    W = nc + 2; pr = 1
    for (c = 0; c < nc && pr <= n; c++) {
        sel = 0
        for (r = pr; r <= n; r++) if (M[r, c] != 0) { sel = r; break }
        if (!sel) continue
        if (sel != pr) for (k = 0; k < W; k++) { t = M[sel, k]; M[sel, k] = M[pr, k]; M[pr, k] = t }
        inv = pw(M[pr, c], P - 2); nz = 0
        for (k = c; k < W; k++) if (M[pr, k] != 0) { M[pr, k] = (M[pr, k] * inv) % P; NZ[++nz] = k }
        for (r = 1; r <= n; r++) {
            if (r == pr || M[r, c] == 0) continue
            f = P - M[r, c]
            for (i = 1; i <= nz; i++) { k = NZ[i]; M[r, k] = (M[r, k] + f * M[pr, k]) % P }
        }
        piv[c] = pr++
    }
    for (r = pr; r <= n; r++) if (M[r, nc] != 0 || M[r, nc + 1] != 0) { print "contradiction" > "/dev/stderr"; exit 1 }
    print answer("SHOVEL"); print answer("X")
}
