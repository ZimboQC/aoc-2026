// AoC 2026 jour 3 — Foggy Forest, en JavaScript (Node).
// Paires d'arbres (p, q) avec v = q − p = (a, b), a > 0, b ≥ 0 : vecteur d'arête canonique.
// Coins p, q, q + rot(v), p + rot(v), rot(a, b) = (−b, a). Partie 1 : b = 0 ; partie 2 : tous.
"use strict";
const fs = require("fs");

function solve(buf) {
  const lines = buf.toString("latin1").split("\n").map((l) => l.replace(/\r$/, "")).filter((l) => l.length);
  const h = lines.length, w = Math.max(0, ...lines.map((l) => l.length));
  const grid = new Uint8Array(h * w), tr = [], tc = [];
  for (let r = 0; r < h; r++)
    for (let c = 0; c < lines[r].length; c++)
      if (lines[r].charCodeAt(c) === 35) { grid[r * w + c] = 1; tr.push(r); tc.push(c); }
  const tree = (r, c) => r >= 0 && r < h && c >= 0 && c < w && grid[r * w + c] === 1;
  let p1 = 0, p2 = 0;
  for (let x = 0; x < tr.length; x++) {
    const pr = tr[x], pc = tc[x];
    for (let y = x + 1; y < tr.length; y++) {
      const a = tr[y] - pr, b = tc[y] - pc;
      if (a <= 0 || b < 0) continue;
      if (tree(tr[y] - b, tc[y] + a) && tree(pr - b, pc + a)) { p2++; if (b === 0) p1++; }
    }
  }
  return [p1, p2];
}

const buf = fs.readFileSync(process.argv[2] || "input.txt");
if (process.env.AOC_BENCH) {
  const warmup = +(process.env.AOC_BENCH_WARMUP || 50), n = +(process.env.AOC_BENCH_N || 200);
  let ans;
  for (let i = 0; i < warmup; i++) ans = solve(buf);
  const first = ans, times = new Array(n);
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint();
    ans = solve(buf);
    times[i] = Number(process.hrtime.bigint() - t0);
    if (ans[0] !== first[0] || ans[1] !== first[1]) throw new Error("réponse instable");
  }
  times.sort((a, b) => a - b);
  const sum = times.reduce((a, b) => a + b, 0);
  console.log(first[0] + "\n" + first[1]);
  console.error(`BENCH median_ns=${times[n >> 1]} min_ns=${times[0]} max_ns=${times[n - 1]} mean_ns=${Math.floor(sum / n)} n=${n} warmup=${warmup}`);
} else {
  const [p1, p2] = solve(buf);
  console.log(p1 + "\n" + p2);
}
