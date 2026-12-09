# AoC 2026 jour 9 — Peaceful Parlor, les deux parties en awk (mawk ou gawk).
# Même algorithme que best.py et ../ports/c/solve.c : arêtes 2p = p–(p+1), 2p+1 = p–(p+C),
# st[e] : -1 inconnue, 0 coupée, 1 posée. P1 : règle « exactement 2 sur 4 » jusqu'au point fixe.
# P2 : + anti-boucle prématurée (fin[] = autre bout de chaque chemin) + retour arrière par journal.
# Tous les entiers restent < 2^53 (réponses ≈ 9e9) : exacts en doubles.
# Usage : awk -f parlor.awk ../input.txt     → deux lignes.
{ sub(/\r$/, ""); if (length($0)) { L[R++] = $0; if (length($0) > C) C = length($0) } }
function setv(e, v) { st[e] = v; q[qn++] = e; tr[trn++] = e }
function cell(p,    k, x, on, un, v) {
  if (G[p] == "#") return 1
  on = un = 0
  for (k = 0; k < 4; k++) { x = inc[4*p+k]; if (x >= 0) { if (st[x] == 1) on++; else if (st[x] < 0) un++ } }
  if (on > 2 || on + un < 2) return 0
  if (un && (on == 2 || on + un == 2)) {
    v = (on == 2) ? 0 : 1
    for (k = 0; k < 4; k++) { x = inc[4*p+k]; if (x >= 0 && st[x] < 0) setv(x, v) }
  }
  return 1
}
function setfin(i, v) { fti[ftrn] = i; ftv[ftrn] = fin[i]; ftrn++; fin[i] = v }
function propagate(    e, a, b, ea, eb, d, f) {
  while (qn) {
    e = q[--qn]; a = int(e / 2); b = (e % 2) ? a + C : a + 1
    if (lp && st[e] == 1) {
      non++; ea = fin[a]; eb = fin[b]
      if (ea == b) { if (non != NCELL) { qn = 0; return 0 } }
      else {
        setfin(ea, eb); setfin(eb, ea)
        if (non < NCELL - 1) {
          d = eb - ea
          f = (d == 1) ? 2*ea : (d == -1) ? 2*eb : (d == C) ? 2*ea+1 : (d == -C) ? 2*eb+1 : -1
          if (f >= 0 && st[f] < 0) setv(f, 0)
        }
      }
    }
    if (!cell(a) || !cell(b)) { qn = 0; return 0 }
  }
  return 1
}
function init(    p, k, e, m, w) {
  qn = trn = ftrn = non = 0
  for (e = 0; e < 2*N; e++) st[e] = 0
  for (p = 0; p < N; p++) { fin[p] = p; for (k = 0; k < 4; k++) if (inc[4*p+k] >= 0) st[inc[4*p+k]] = -1 }
  for (p = 0; p < N; p++) if (G[p] == "#") for (k = 0; k < 4; k++) if (inc[4*p+k] >= 0) st[inc[4*p+k]] = 0
  for (p = 0; p < N; p++) {
    if (!(G[p] in SHAPE)) continue
    m = SHAPE[G[p]]
    for (k = 0; k < 4; k++) {
      e = inc[4*p+k]; w = int(m / 2^k) % 2
      if (e < 0) { if (w) return 0 }
      else if (st[e] < 0) st[e] = w; else if (st[e] != w) return 0
    }
  }
  for (p = 0; p < N; p++) for (k = 1; k <= 2; k++) { e = inc[4*p+k]; if (e >= 0 && st[e] >= 0) q[qn++] = e }
  for (p = 0; p < N; p++) if (!cell(p)) return 0
  return 1
}
function score(known,    p, k, x, m, t) {
  t = 0
  for (p = 0; p < N; p++) {
    if (G[p] == "#") continue
    m = 0
    for (k = 0; k < 4; k++) { x = inc[4*p+k]; if (x >= 0 && st[x] == 1) m += 2^k }
    if (m in COST) t += COST[m] * (1 + int(p / C) + 1000 * (p % C))
    else if (!known) return -1
  }
  return t
}
END {
  SHAPE["|"] = 5; SHAPE["-"] = 10; SHAPE["F"] = 6; SHAPE["7"] = 12; SHAPE["L"] = 3; SHAPE["J"] = 9
  COST[5] = 2; COST[10] = 3; COST[6] = 5; COST[12] = 7; COST[3] = 11; COST[9] = 13
  N = R * C; NCELL = 0
  for (r = 0; r < R; r++) for (c = 0; c < C; c++) {
    p = r*C + c; G[p] = (c < length(L[r])) ? substr(L[r], c+1, 1) : "#"; if (G[p] != "#") NCELL++
    inc[4*p]   = r > 0     ? 2*(p-C)+1 : -1
    inc[4*p+1] = c < C-1   ? 2*p       : -1
    inc[4*p+2] = r < R-1   ? 2*p+1     : -1
    inc[4*p+3] = c > 0     ? 2*(p-1)   : -1
  }
  lp = 0
  p1 = (init() && propagate()) ? score(1) : -1
  lp = 1; p2 = -1
  if (init()) {
    ok = propagate(); depth = 0; scan = 0
    for (;;) {
      if (ok) {
        while (scan < 2*N && st[scan] >= 0) scan++
        if (scan == 2*N) { p2 = score(0); break }
        dE[depth] = scan; dV[depth] = 1; dT[depth] = trn; dF[depth] = ftrn; dN[depth] = non; depth++
        setv(scan, 1); ok = propagate()
      } else {
        while (depth && dV[depth-1] == 0) depth--
        if (!depth) break
        d = depth - 1
        while (trn > dT[d]) st[tr[--trn]] = -1
        while (ftrn > dF[d]) { ftrn--; fin[fti[ftrn]] = ftv[ftrn] }
        non = dN[d]; qn = 0; scan = dE[d]
        dV[d] = 0; setv(dE[d], 0); ok = propagate()
      }
    }
  }
  printf "%d\n%d\n", p1, p2
}
