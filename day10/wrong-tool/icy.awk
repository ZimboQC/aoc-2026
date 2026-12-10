# AoC 2026 jour 10 — Icy Expanse, les deux parties en awk (mawk ou gawk, sans opérateurs de bits).
# Même algorithme que best.py et ../ports/c/solve.c (sans le dédoublonnage des robots) :
#   P1 : BFS robot → abris, affectation de coût minimal par masques (bits émulés par divisions).
#   P2 : A* sur l'état joint en base mixte (≤ 17^12 ≈ 5,8e14 < 2^53 : exact en double),
#        h = max(distances seules, tables de paires exactes si |Ca|×|Cb| ≤ 1000), seaux de f (LIFO).
# Les clés de tableau sont formatées avec "%.0f" (mawk écrirait 5.8e+14 sinon).
# Usage : awk -f icy.awk ../input.txt     → deux lignes.
BEGIN { P1 = 1; P2 = 1; DR[0] = -1; DR[1] = 1; DC[2] = -1; DC[3] = 1 }
{ sub(/\r$/, "") }
length($0) == 0 { if (H) region(); next }
{ L[H++] = $0; if (length($0) > W) W = length($0) }
END { if (H) region(); printf "%.0f\n%.0f\n", P1, P2 }

function nbr(cell, d,    pr, pc, qr, qc, q) {
  pr = int(cell / W); pc = cell % W; qr = pr + DR[d]; qc = pc + DC[d]
  if (qr < 0 || qr >= H || qc < 0 || qc >= W) return -1
  q = qr * W + qc
  return (G[q] == "#") ? -1 : q
}
function bfs(r, nsrc,    i, qh, qt, x, y, d) {     # sources dans SRC[0..nsrc-1] → DD[]
  for (i = 0; i < SZ[r]; i++) DD[i] = -1
  qt = 0
  for (i = 0; i < nsrc; i++) { DD[SRC[i]] = 0; Q[qt++] = SRC[i] }
  for (qh = 0; qh < qt; qh++) {
    x = Q[qh]
    for (d = 0; d < 4; d++) { y = T[r, d, x]; if (DD[y] < 0) { DD[y] = DD[x] + 1; Q[qt++] = y } }
  }
}
function region(    r, c, p, n, k, d, q, cell, ns, j, m, mm, pc, best, nm, v, i) {
  delete G; delete CM; delete T; delete ISG; delete DSH; delete SZ; delete CA
  for (r = 0; r < H; r++) for (c = 0; c < W; c++) G[r * W + c] = (c < length(L[r])) ? substr(L[r], c + 1, 1) : "#"
  NR = 0
  for (p = 0; p < H * W; p++) {
    if (G[p] != "@") continue
    r = NR++; n = 1; CA[r, 0] = p; CM[p] = 0
    for (k = 0; k < n; k++) {
      cell = CA[r, k]
      for (d = 0; d < 4; d++) { q = nbr(cell, d); if (q >= 0 && !(q in CM)) { CM[q] = n; CA[r, n++] = q } }
    }
    SZ[r] = n
    for (k = 0; k < n; k++) {
      cell = CA[r, k]; ISG[r, k] = (G[cell] == "S")
      for (d = 0; d < 4; d++) { q = nbr(cell, d); T[r, d, k] = (q < 0) ? k : CM[q] }
    }
  }
  # ---- partie 1 : affectation par masques
  delete SID; delete COST; delete DP
  ns = 0
  for (p = 0; p < H * W; p++) if (G[p] == "S") SID[p] = ns++
  for (r = 0; r < NR; r++) {
    SRC[0] = 0; bfs(r, 1)
    for (k = 0; k < SZ[r]; k++) if (ISG[r, k]) COST[r, SID[CA[r, k]]] = DD[k]
  }
  nm = 2 ^ ns; best = -1; DP[0] = 0
  for (m = 0; m < nm; m++) {
    if (!(m in DP)) continue
    pc = 0; mm = m; while (mm) { pc += mm % 2; mm = int(mm / 2) }
    if (pc == NR) { if (best < 0 || DP[m] < best) best = DP[m]; continue }
    for (j = 0; j < ns; j++) {
      if (int(m / 2 ^ j) % 2 || !((pc, j) in COST)) continue
      v = DP[m] + COST[pc, j]; k = m + 2 ^ j
      if (!(k in DP) || v < DP[k]) DP[k] = v
    }
  }
  P1 *= best
  P2 *= part2()
  H = 0; W = 0; delete L
}
function heur(    i, h, k, v) {                     # sur NP[]
  h = 0
  for (i = 0; i < NR; i++) if (DSH[i, NP[i]] > h) h = DSH[i, NP[i]]
  for (k = 0; k < NPAIR; k++) { v = PV[k, NP[PA[k]] * SZ[PB[k]] + NP[PB[k]]]; if (v > h) h = v }
  return h
}
function part2(    r, k, nsrc, a, b, na, nb, x, xa, xb, m, d, ch, y, i, f, s, g, key, ns, t, h, nf) {
  delete PV; delete PA; delete PB; delete BEST; delete BS; delete BG; delete BN; delete MU
  for (r = 0; r < NR; r++) {
    nsrc = 0
    for (k = 0; k < SZ[r]; k++) if (ISG[r, k]) SRC[nsrc++] = k
    bfs(r, nsrc)
    for (k = 0; k < SZ[r]; k++) DSH[r, k] = DD[k]
  }
  NPAIR = 0
  for (a = 0; a < NR; a++) for (b = a + 1; b < NR; b++) {
    na = SZ[a]; nb = SZ[b]
    if (na * nb > 1000) continue
    PA[NPAIR] = a; PB[NPAIR] = b
    for (x = 0; x < na * nb; x++) PV[NPAIR, x] = (ISG[a, int(x / nb)] && ISG[b, x % nb]) ? 0 : 536870912
    for (ch = 1; ch;) {
      ch = 0
      for (x = 0; x < na * nb; x++) {
        if (PV[NPAIR, x] == 0) continue
        xa = int(x / nb); xb = x % nb; m = 536870912
        for (d = 0; d < 4; d++) { y = PV[NPAIR, T[a, d, xa] * nb + T[b, d, xb]]; if (y < m) m = y }
        if (m + 1 < PV[NPAIR, x]) { PV[NPAIR, x] = m + 1; ch = 1 }
      }
    }
    NPAIR++
  }
  MU[0] = 1
  for (i = 1; i < NR; i++) MU[i] = MU[i - 1] * SZ[i - 1]
  for (i = 0; i < NR; i++) NP[i] = 0
  f = heur()
  BEST["0"] = 0; BS[f, 0] = 0; BG[f, 0] = 0; BN[f] = 1
  for (;;) {
    if (!BN[f]) { f++; if (f > 16384) return -1; continue }
    k = --BN[f]; s = BS[f, k]; g = BG[f, k]
    key = sprintf("%.0f", s)
    if (BEST[key] != g) continue
    if (g == f) return g                            # h = 0 : tous à l'abri
    t = s
    for (i = 0; i < NR; i++) { POS[i] = t % SZ[i]; t = (t - POS[i]) / SZ[i] }
    for (d = 0; d < 4; d++) {
      ns = 0
      for (i = 0; i < NR; i++) { NP[i] = T[i, d, POS[i]]; ns += NP[i] * MU[i] }
      key = sprintf("%.0f", ns)
      if (!(key in BEST) || g + 1 < BEST[key]) {
        BEST[key] = g + 1
        nf = g + 1 + heur()
        k = BN[nf] + 0                              # "" + 0 : sinon la 1re clé serait (nf, "")
        BS[nf, k] = ns; BG[nf, k] = g + 1; BN[nf] = k + 1
      }
    }
  }
}
