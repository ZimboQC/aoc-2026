// AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en JavaScript (Node).
// Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un chiffre chacun), [oct], [bksp],
// calculés en entier, chiffre par chiffre. Partie 1 : valeurs distinctes en ≤ 3 pressions
// (BFS par couches, sans plafond). Partie 2 : BFS sur 0..9999, un bouton qui dépasserait
// 9999 ne fait rien. Les valeurs restent bien sous 2^53 : des Number suffisent.
"use strict";
const fs = require("fs");
const APP = 0, MUL = 1, DIV = 2, REP = 3, OCT = 4, BKSP = 5;

function parse(s) {
  return [...s.matchAll(/\[([^\]]+)\]/g)].map(([, t]) => {
    if (t === "oct") return [OCT, 0, 0];
    if (t === "bksp") return [BKSP, 0, 0];
    if (t[0] === "*") return [MUL, +t.slice(1), 0];
    if (t[0] === "/") return [DIV, +t.slice(1), 0];
    if (t.includes("->")) {
      if (t.length !== 4) throw new Error("remplacement à un chiffre seulement");
      return [REP, +t[0], +t[3]];
    }
    if (!/^\d+$/.test(t)) throw new Error("bouton inattendu : " + t);
    return [APP, +t, 10 ** t.length];
  });
}

function press(v, b) {
  let r = 0, place = 1;
  switch (b[0]) {
    case APP: return v === 0 ? b[1] : v * b[2] + b[1];
    case MUL: return v * b[1];
    case DIV: return Math.floor(v / b[1]);
    case BKSP: return Math.floor(v / 10);
    case OCT: do { r += (v % 8) * place; place *= 10; v = Math.floor(v / 8); } while (v); return r;
    default: do { let d = v % 10; if (d === b[1]) d = b[2]; r += d * place; place *= 10; v = Math.floor(v / 10); } while (v); return r;
  }
}

function solve(text) {
  const bt = parse(text);
  const seen = [0]; let lo = 0;
  for (let k = 0; k < 3; k++) {
    const hi = seen.length;
    for (let i = lo; i < hi; i++)
      for (const b of bt) { const w = press(seen[i], b); if (!seen.includes(w)) seen.push(w); }
    lo = hi;
  }
  const p1 = seen.reduce((a, b) => a + b, 0);
  const vis = new Uint8Array(10000), q = new Int32Array(10000);
  let qh = 0, qt = 0, p2 = 0; q[qt++] = 0; vis[0] = 1;
  while (qh < qt) {
    const v = q[qh++]; p2 += v;
    for (const b of bt) { const w = press(v, b); if (w <= 9999 && !vis[w]) { vis[w] = 1; q[qt++] = w; } }
  }
  return [p1, p2];
}

const text = fs.readFileSync(process.argv[2] || "input.txt", "utf8");
if (process.env.AOC_BENCH) {
  const warmup = +(process.env.AOC_BENCH_WARMUP || 50), n = +(process.env.AOC_BENCH_N || 200);
  let ans;
  for (let i = 0; i < warmup; i++) ans = solve(text);
  const first = ans, times = new Array(n);
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint();
    ans = solve(text);
    times[i] = Number(process.hrtime.bigint() - t0);
    if (ans[0] !== first[0] || ans[1] !== first[1]) throw new Error("réponse instable");
  }
  times.sort((a, b) => a - b);
  const sum = times.reduce((a, b) => a + b, 0);
  console.log(first[0] + "\n" + first[1]);
  console.error(`BENCH median_ns=${times[n >> 1]} min_ns=${times[0]} max_ns=${times[n - 1]} mean_ns=${Math.floor(sum / n)} n=${n} warmup=${warmup}`);
} else {
  const [p1, p2] = solve(text);
  console.log(p1 + "\n" + p2);
}
