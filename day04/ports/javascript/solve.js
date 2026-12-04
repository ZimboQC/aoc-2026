// AoC 2026 jour 4 — Perilous Pier, en JavaScript (Node).
// Plus petit p tel que chaque colonne r (positions r, r+p, …) n'a qu'une couleur connue.
// Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées.
"use strict";
const fs = require("fs");
const Q = 63; // '?'

function period(s, a, b) { // s[a..b)
  const n = b - a;
  next: for (let p = 1; p <= n; p++) {
    for (let r = 0; r < p; r++) {
      let c0 = 0;
      for (let i = a + r; i < b; i += p) {
        const ch = s[i];
        if (ch === Q) continue;
        if (c0 === 0) c0 = ch;
        else if (ch !== c0) continue next;
      }
    }
    return p;
  }
  return 0;
}

function solve(buf) {
  const all = new Uint8Array(buf.length);
  let m = 0, start = 0, p1 = 0;
  for (let i = 0; i <= buf.length; i++) {
    const ch = i < buf.length ? buf[i] : 10;
    if (ch === 10 || ch === 13 || ch === 32) {
      if (m > start) p1 += period(all, start, m);
      start = m;
    } else all[m++] = ch;
  }
  return [p1, period(all, 0, m)];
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
