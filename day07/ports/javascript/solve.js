// Jour 7 — Lava Flows, port JavaScript (même algorithme que best.py, arithmétique modulo p = 999 999 937).
// Union-find pondéré pour « at » / « from », Gauss–Jordan modulo p sur les « between ».
// Les produits a·b (jusqu’à 2^60) dépasseraient 2^53 : mul() coupe b en deux moitiés de 16 bits.
// Usage : node solve.js input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
"use strict";
const fs = require("fs");
const P = 999999937;
const md = (v) => ((v % P) + P) % P;
const mul = (a, b) => (((a * (b >>> 16)) % P) * 65536 + a * (b & 65535)) % P;
const pw = (a, e) => { let r = 1; a %= P; while (e > 0) { if (e & 1) r = mul(r, a); a = mul(a, a); e = Math.floor(e / 2); } return r; };

function solve(text) {
  const ids = new Map(); const par = [0], ox = [0], oy = [0];
  const get = (s) => { let i = ids.get(s); if (i === undefined) { i = par.length; par.push(i); ox.push(0); oy.push(0); ids.set(s, i); } return i; };
  const find = (v) => { let x = 0, y = 0; while (par[v] !== v) { x += ox[v]; y += oy[v]; v = par[v]; } return [v, x, y]; };
  const unite = (a, b, dx, dy) => {
    let [ra, ax, ay] = find(a), [rb, bx, by] = find(b);
    if (ra === rb) { if (ax - bx !== dx || ay - by !== dy) throw new Error("contradiction"); return; }
    let kx = dx + bx - ax, ky = dy + by - ay;
    if (ra === 0) { [ra, rb, kx, ky] = [rb, ra, -kx, -ky]; }
    par[ra] = rb; ox[ra] = kx; oy[ra] = ky;
  };
  const bts = [];
  for (let line of text.split("\n")) {
    line = line.trim(); if (!line) continue;
    const k = line.indexOf(" is "); const n = get(line.slice(0, k)); const rest = line.slice(k + 4);
    if (rest.startsWith("at ")) { const [x, y] = rest.slice(3).split(",").map(Number); unite(n, 0, x, y); }
    else if (rest.startsWith("between ")) { const [a, b] = rest.slice(8).split(" and "); bts.push([n, get(a), get(b)]); }
    else { const [d, s] = rest.split(" from "); const [x, y] = d.split(",").map(Number); unite(n, get(s), x, y); }
  }
  const col = new Int32Array(par.length).fill(-1); let ncol = 0;
  const fb = bts.map((t) => t.map((v) => { const f = find(v); if (f[0] !== 0 && col[f[0]] < 0) col[f[0]] = ncol++; return f; }));
  const w = ncol + 2, nb = bts.length, m = new Float64Array(nb * w), cf = [2, -1, -1];
  fb.forEach((f, i) => {
    let cx = 0, cy = 0;
    for (let j = 0; j < 3; j++) { cx -= cf[j] * f[j][1]; cy -= cf[j] * f[j][2]; if (f[j][0] !== 0) { const c = col[f[j][0]]; m[i * w + c] = md(m[i * w + c] + cf[j]); } }
    m[i * w + ncol] = md(cx); m[i * w + ncol + 1] = md(cy);
  });
  const pivrow = new Int32Array(ncol).fill(-1); let pr = 0;
  for (let c = 0; c < ncol && pr < nb; c++) {
    let sel = -1; for (let r = pr; r < nb; r++) if (m[r * w + c] !== 0) { sel = r; break; }
    if (sel < 0) continue;
    if (sel !== pr) for (let k = 0; k < w; k++) { const t = m[sel * w + k]; m[sel * w + k] = m[pr * w + k]; m[pr * w + k] = t; }
    const b = pr * w, inv = pw(m[b + c], P - 2);
    for (let k = c; k < w; k++) m[b + k] = mul(m[b + k], inv);
    for (let r = 0; r < nb; r++) {
      if (r === pr) continue; const q = r * w, f = m[q + c]; if (f === 0) continue; const nf = P - f;
      for (let k = c; k < w; k++) if (m[b + k] !== 0) m[q + k] = (m[q + k] + mul(nf, m[b + k])) % P;
    }
    pivrow[c] = pr++;
  }
  for (let r = pr; r < nb; r++) if (m[r * w + ncol] !== 0 || m[r * w + ncol + 1] !== 0) throw new Error("contradiction");
  const sg = (v) => (v > P / 2 ? v - P : v);
  return ["SHOVEL", "X"].map((name) => {
    const id = ids.get(name); if (id === undefined) return "?";
    const [q, fx, fy] = find(id); let vx = 0, vy = 0;
    if (q !== 0) {
      const c = col[q]; if (c < 0 || pivrow[c] < 0) return "?";
      const row = pivrow[c] * w;
      for (let k = 0; k < ncol; k++) if (k !== c && m[row + k] !== 0) return "?";
      vx = sg(m[row + ncol]); vy = sg(m[row + ncol + 1]);
    }
    return `${vx + fx},${vy + fy}`;
  });
}

const text = fs.readFileSync(process.argv[2] || "input.txt", "utf8");
if (process.env.AOC_BENCH) {
  const wu = parseInt(process.env.AOC_BENCH_WARMUP || "20", 10), n = parseInt(process.env.AOC_BENCH_N || "100", 10);
  let first = solve(text); for (let i = 1; i < wu; i++) first = solve(text);
  const ts = []; let sum = 0n;
  for (let i = 0; i < n; i++) { const t0 = process.hrtime.bigint(); const r = solve(text); const dt = process.hrtime.bigint() - t0; ts.push(dt); sum += dt; if (r.join() !== first.join()) throw new Error("réponse instable"); }
  ts.sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
  console.log(first[0]); console.log(first[1]);
  console.error(`BENCH median_ns=${ts[n >> 1]} min_ns=${ts[0]} max_ns=${ts[n - 1]} mean_ns=${sum / BigInt(n)} n=${n} warmup=${wu}`);
} else { const r = solve(text); console.log(r[0]); console.log(r[1]); }
