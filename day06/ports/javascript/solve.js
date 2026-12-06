// Jour 6 — Obscured Airfield, en JavaScript / Node (port de best.py).
// Usage : node solve.js FICHIER [ex]   (2e argument = paramètres de l'exemple pour la partie 2)
// Grille dépliée une fois depuis un coin, centre = (k/2, k/2), puis 8 orientations.
// AOC_BENCH=1 : calcul seul (lecture des lignes comprise), réchauffé, médiane sur stderr.
"use strict";
const fs = require("fs");
const MATS = [[1,0,0,1],[0,-1,1,0],[-1,0,0,-1],[0,1,-1,0],[1,0,0,-1],[-1,0,0,1],[0,1,1,0],[0,-1,-1,0]];

function die(m) { throw new Error(m); }

function solve(text, ex) {
  const edges = []; let maxid = 0;
  for (const line of text.split(/\s+/)) {
    if (!line) continue;
    const [a0, rest] = line.split("-");
    const a = +a0; if (a > maxid) maxid = a;
    for (const b0 of rest.split(",")) { const b = +b0; if (b > maxid) maxid = b; edges.push(a, b); }
  }
  const m = maxid + 1;
  const adj = new Int32Array(m * 4), deg = new Uint8Array(m), present = new Uint8Array(m);
  let nodes = 0;
  for (let e = 0; e < edges.length; e += 2) {
    const a = edges[e], b = edges[e + 1];
    if (!present[a]) { present[a] = 1; nodes++; }
    if (!present[b]) { present[b] = 1; nodes++; }
    let dup = false;
    for (let t = 0; t < deg[a]; t++) if (adj[a * 4 + t] === b) dup = true;
    if (dup) continue;
    if (deg[a] === 4 || deg[b] === 4) die("degré > 4");
    adj[a * 4 + deg[a]++] = b; adj[b * 4 + deg[b]++] = a;
  }
  let k = 0; while ((k + 1) * (k + 1) <= nodes) k++;
  if (k * k !== nodes || k < 2) die("pas un carré");
  let c = -1;
  for (let u = 0; u < m; u++) if (present[u] && deg[u] === 2) { c = u; break; }
  if (c < 0) die("pas de coin");
  const grid = new Int32Array(k * k);
  grid[0] = c; grid[1] = adj[c * 4];
  for (let j = 2; j < k; j++) {
    const prev = grid[j - 2], cur = grid[j - 1]; let nx = -1, cnt = 0;
    for (let t = 0; t < deg[cur]; t++) { const v = adj[cur * 4 + t]; if (v !== prev && deg[v] < 4) { nx = v; cnt++; } }
    if (cnt !== 1) die("bord ambigu");
    grid[j] = nx;
  }
  for (let r = 1; r < k; r++) for (let j = 0; j < k; j++) {
    const up = grid[(r - 1) * k + j];
    const b1 = j > 0 ? grid[(r - 1) * k + j - 1] : -1;
    const b2 = j + 1 < k ? grid[(r - 1) * k + j + 1] : -1;
    const b3 = r >= 2 ? grid[(r - 2) * k + j] : -1;
    let nx = -1, cnt = 0;
    for (let t = 0; t < deg[up]; t++) { const v = adj[up * 4 + t]; if (v !== b1 && v !== b2 && v !== b3) { nx = v; cnt++; } }
    if (cnt !== 1) die("case ambiguë");
    grid[r * k + j] = nx;
  }
  if (k % 2 === 0) die("côté pair");
  const p1 = grid[(k >> 1) * k + (k >> 1)];
  const px = new Int32Array(m), py = new Int32Array(m);
  for (let r = 0; r < k; r++) for (let j = 0; j < k; j++) { px[grid[r * k + j]] = j; py[grid[r * k + j]] = r; }
  const T = ex ? [[11, 20], [10, 22], [12, 20]] : [[47, 30], [29, 59], [56, 35]];
  const target = ex ? 7 : 2026;
  if (target >= m || !present[target] || !present[1] || !present[2] || !present[3]) die("lumière manquante");
  let sol = null;
  for (const [a, b, cc, d] of MATS) {
    const tx = T[0][0] - (a * px[1] + b * py[1]), ty = T[0][1] - (cc * px[1] + d * py[1]);
    let ok = true;
    for (let i = 2; i <= 3; i++)
      if (a * px[i] + b * py[i] + tx !== T[i - 1][0] || cc * px[i] + d * py[i] + ty !== T[i - 1][1]) ok = false;
    if (ok) {
      const s = `${a * px[target] + b * py[target] + tx},${cc * px[target] + d * py[target] + ty}`;
      if (sol !== null && sol !== s) die("orientation non unique");
      sol = s;
    }
  }
  if (sol === null) die("aucune orientation");
  return [p1, sol];
}

const text = fs.readFileSync(process.argv[2] || "input.txt", "utf8");
const ex = process.argv.length > 3;
if (process.env.AOC_BENCH) {
  const warm = +(process.env.AOC_BENCH_WARMUP || 200), N = +(process.env.AOC_BENCH_N || 500);
  let first = null;
  for (let i = 0; i < warm; i++) first = solve(text, ex);
  const ts = [];
  for (let i = 0; i < N; i++) {
    const t0 = process.hrtime.bigint();
    const r = solve(text, ex);
    ts.push(Number(process.hrtime.bigint() - t0));
    if (r[0] !== first[0] || r[1] !== first[1]) die("réponse instable");
  }
  ts.sort((a, b) => a - b);
  const mean = Math.round(ts.reduce((a, b) => a + b, 0) / N);
  console.log(`${first[0]}\n${first[1]}`);
  console.error(`BENCH median_ns=${ts[N >> 1]} min_ns=${ts[0]} max_ns=${ts[N - 1]} mean_ns=${mean} n=${N} warmup=${warm}`);
} else {
  const [a, b] = solve(text, ex);
  console.log(`${a}\n${b}`);
}
