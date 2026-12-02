// AoC 2026 jour 2 — Fulminating Farmland, en JavaScript (Node).
// Une passe : partie 1 (distance modulo 6) + compteurs ; partie 2 : glouton par couleurs.
"use strict";
const fs = require("fs");
const COL = new Int8Array(256).fill(-1);
[..."roygbv"].forEach((c, i) => (COL[c.charCodeAt(0)] = i));

function solve(buf) {
  const cnt = [0, 0, 0, 0, 0, 0];
  let pos = 0, tot = 0;
  for (let i = 0; i < buf.length; i++) {
    const t = COL[buf[i]];
    if (t < 0) continue;
    tot += ((t - pos + 5) % 6) + 1;
    pos = t;
    cnt[t]++;
  }
  const p1 = tot;
  pos = 0; tot = 0;
  for (;;) {
    tot += 6 * cnt[pos]; cnt[pos] = 0;
    let moved = false;
    for (let d = 5; d >= 1; d--) {
      const t = (pos + d) % 6;
      if (cnt[t]) { tot += d; cnt[t]--; pos = t; moved = true; break; }
    }
    if (!moved) return [p1, tot];
  }
}

const buf = fs.readFileSync(process.argv[2] || "input.txt");
if (process.env.AOC_BENCH) {
  const warmup = +(process.env.AOC_BENCH_WARMUP || 5000), n = +(process.env.AOC_BENCH_N || 5000);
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
