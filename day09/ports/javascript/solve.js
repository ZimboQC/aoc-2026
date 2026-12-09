// Jour 9 — Peaceful Parlor, port JavaScript de best.py (même algorithme que ../c/solve.c).
// Arêtes : 2p = p–(p+1), 2p+1 = p–(p+C). st : -1 inconnue, 0 coupée, 1 posée.
"use strict";
const fs = require("fs");
const COSTM = [0, 0, 0, 11, 0, 2, 5, 0, 0, 13, 3, 0, 7, 0, 0, 0];
const SHAPE = { "|": 5, "-": 10, F: 6, "7": 12, L: 3, J: 9 };

function solve(text) {
  const lines = text.split("\n").map((l) => l.replace(/\r$/, "")).filter((l) => l.length);
  const R = lines.length, C = Math.max(...lines.map((l) => l.length)), N = R * C;
  const grid = new Uint8Array(N).fill(35);
  lines.forEach((l, i) => { for (let j = 0; j < l.length; j++) grid[i * C + j] = l.charCodeAt(j); });
  let NCELL = 0; for (let p = 0; p < N; p++) if (grid[p] !== 35) NCELL++;
  const inc = new Int32Array(4 * N);
  for (let p = 0; p < N; p++) {
    const r = (p / C) | 0, c = p % C;
    inc[4 * p] = r > 0 ? 2 * (p - C) + 1 : -1; inc[4 * p + 1] = c < C - 1 ? 2 * p : -1;
    inc[4 * p + 2] = r < R - 1 ? 2 * p + 1 : -1; inc[4 * p + 3] = c > 0 ? 2 * (p - 1) : -1;
  }
  const st = new Int8Array(2 * N), fin = new Int32Array(N), q = new Int32Array(2 * N + 8), tr = new Int32Array(2 * N + 8);
  const ftr = new Int32Array(4 * N + 8);
  let qn = 0, trn = 0, ftrn = 0, non = 0, lp = false;
  const setv = (e, v) => { st[e] = v; q[qn++] = e; tr[trn++] = e; };
  const cell = (p) => {
    let on = 0, un = 0;
    for (let k = 0; k < 4; k++) { const x = inc[4 * p + k]; if (x >= 0) { if (st[x] === 1) on++; else if (st[x] < 0) un++; } }
    if (on > 2 || on + un < 2) return false;
    if (un && (on === 2 || on + un === 2)) {
      const v = on === 2 ? 0 : 1;
      for (let k = 0; k < 4; k++) { const x = inc[4 * p + k]; if (x >= 0 && st[x] < 0) setv(x, v); }
    }
    return true;
  };
  const setfin = (i, v) => { ftr[2 * ftrn] = i; ftr[2 * ftrn + 1] = fin[i]; ftrn++; fin[i] = v; };
  const propagate = () => {
    while (qn) {
      const e = q[--qn], a = e >> 1, b = e & 1 ? a + C : a + 1;
      if (lp && st[e] === 1) {
        non++;
        const ea = fin[a], eb = fin[b];
        if (ea === b) { if (non !== NCELL) { qn = 0; return false; } }
        else {
          setfin(ea, eb); setfin(eb, ea);
          if (non < NCELL - 1) {
            const d = eb - ea, f = d === 1 ? 2 * ea : d === -1 ? 2 * eb : d === C ? 2 * ea + 1 : d === -C ? 2 * eb + 1 : -1;
            if (f >= 0 && st[f] < 0) setv(f, 0);
          }
        }
      }
      if ((grid[a] !== 35 && !cell(a)) || (grid[b] !== 35 && !cell(b))) { qn = 0; return false; }
    }
    return true;
  };
  const init = () => {
    qn = trn = ftrn = non = 0; st.fill(0);
    for (let p = 0; p < N; p++) { fin[p] = p; for (let k = 0; k < 4; k++) if (inc[4 * p + k] >= 0) st[inc[4 * p + k]] = -1; }
    for (let p = 0; p < N; p++) if (grid[p] === 35) for (let k = 0; k < 4; k++) if (inc[4 * p + k] >= 0) st[inc[4 * p + k]] = 0;
    for (let p = 0; p < N; p++) {
      const m = SHAPE[String.fromCharCode(grid[p])]; if (!m) continue;
      for (let k = 0; k < 4; k++) {
        const e = inc[4 * p + k], w = (m >> k) & 1;
        if (e < 0) { if (w) return false; } else if (st[e] < 0) st[e] = w; else if (st[e] !== w) return false;
      }
    }
    for (let p = 0; p < N; p++) for (let k = 1; k <= 2; k++) { const e = inc[4 * p + k]; if (e >= 0 && st[e] >= 0) q[qn++] = e; }
    for (let p = 0; p < N; p++) if (grid[p] !== 35 && !cell(p)) return false;
    return true;
  };
  const score = (knownOnly) => {
    let t = 0; // < 2^53 : exact en double
    for (let p = 0; p < N; p++) {
      if (grid[p] === 35) continue;
      let m = 0;
      for (let k = 0; k < 4; k++) { const x = inc[4 * p + k]; if (x >= 0 && st[x] === 1) m |= 1 << k; }
      if (COSTM[m]) t += COSTM[m] * (1 + ((p / C) | 0) + 1000 * (p % C));
      else if (!knownOnly) return -1;
    }
    return t;
  };
  lp = false;
  const p1 = init() && propagate() ? score(true) : -1;
  lp = true;
  let p2 = -1;
  if (init()) {
    let ok = propagate(), scan = 0;
    const ds = []; // [arête, valeur essayée, marque trail, marque fin, non]
    for (;;) {
      if (ok) {
        while (scan < 2 * N && st[scan] >= 0) scan++;
        if (scan === 2 * N) { p2 = score(false); break; }
        ds.push([scan, 1, trn, ftrn, non]); setv(scan, 1); ok = propagate();
      } else {
        while (ds.length && ds[ds.length - 1][1] === 0) ds.pop();
        if (!ds.length) break;
        const d = ds[ds.length - 1]; d[1] = 0;
        while (trn > d[2]) st[tr[--trn]] = -1;
        while (ftrn > d[3]) { ftrn--; fin[ftr[2 * ftrn]] = ftr[2 * ftrn + 1]; }
        non = d[4]; qn = 0; scan = d[0];
        setv(d[0], 0); ok = propagate();
      }
    }
  }
  return [p1, p2];
}

const text = fs.readFileSync(process.argv[2] || "input.txt", "utf8");
if (process.env.AOC_BENCH) {
  const wu = +(process.env.AOC_BENCH_WARMUP || 20), n = +(process.env.AOC_BENCH_N || 100);
  let first;
  for (let i = 0; i < wu; i++) first = solve(text);
  const ts = [];
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint(); const r = solve(text); ts.push(Number(process.hrtime.bigint() - t0));
    if (r[0] !== first[0] || r[1] !== first[1]) { console.error("réponse instable"); process.exit(1); }
  }
  const sum = ts.reduce((a, b) => a + b, 0); ts.sort((a, b) => a - b);
  console.log(first[0] + "\n" + first[1]);
  console.error(`BENCH median_ns=${ts[n >> 1]} min_ns=${ts[0]} max_ns=${ts[n - 1]} mean_ns=${Math.floor(sum / n)} n=${n} warmup=${wu}`);
} else { const r = solve(text); console.log(r[0] + "\n" + r[1]); }
