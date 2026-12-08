// Jour 8 — Word Pass, port JavaScript (même algorithme que best.py : remontée vers le seed).
// Les nombres JS sont des doubles : exacts jusqu'à 2^53 ≈ 9,0e15. Ici p ≤ ~1e14 et 8q+1 ≤ ~8e14 :
// tout reste exact, pas besoin de BigInt. Usage : node solve.js input.txt   (AOC_BENCH=1 : calcul seul)
"use strict";
const fs = require("fs");
const OFFSET = 100000000000000;

function isqrt(x) {
  let r = Math.floor(Math.sqrt(x));
  while (r * r > x) r--;
  while ((r + 1) * (r + 1) <= x) r++;
  return r;
}
function letter(seed, p) {
  const L0 = seed.length;
  while (p >= L0) {
    const q = p - L0;
    const k = Math.floor((isqrt(8 * q + 1) - 1) / 2) + 1; // T(k-1) <= p < T(k)
    const j = p - (L0 + ((k - 1) * k) / 2);
    p = 2 * k - 2 - j;
  }
  return seed[p];
}
function solve(text) {
  const v = text.split("\n").filter((l) => l.trim()).map((l) => l.slice(l.indexOf(":") + 1).trim());
  const seed = v[0], st = Number(v[1]), n = Number(v[2]);
  const pw = (b) => { let s = ""; for (let i = 0; i < n; i++) s += letter(seed, b + i); return s; };
  return [pw(st - 1), pw(st - 1 + OFFSET)];
}
const text = fs.readFileSync(process.argv[2] || "input.txt", "utf8");
if (process.env.AOC_BENCH) {
  const wu = +(process.env.AOC_BENCH_WARMUP || 20), n = +(process.env.AOC_BENCH_N || 100);
  let first = solve(text);
  for (let i = 0; i < wu; i++) first = solve(text);
  const ts = [];
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint();
    const r = solve(text);
    ts.push(Number(process.hrtime.bigint() - t0));
    if (r[0] !== first[0] || r[1] !== first[1]) { console.error("réponse instable"); process.exit(1); }
  }
  ts.sort((a, b) => a - b);
  console.log(first[0] + "\n" + first[1]);
  console.error(`BENCH median_ns=${ts[n >> 1]} min_ns=${ts[0]} max_ns=${ts[n - 1]} mean_ns=${Math.round(ts.reduce((a, b) => a + b, 0) / n)} n=${n} warmup=${wu}`);
} else {
  const [a, b] = solve(text);
  console.log(a + "\n" + b);
}
