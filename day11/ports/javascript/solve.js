// Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
// Partie 2 : remontée du programme, ensemble des entrées possibles = union d'intervalles fermés triés.
// Les valeurs restent sous 2^53, donc les nombres JS (doubles) sont exacts.
"use strict";
const fs = require("fs");
const NEG = -(2 ** 60), POS = 2 ** 60;

function parse(t) {
  const prog = [];
  for (const line of t.split("\n")) {
    if (!line.trim()) continue;
    let body = line, cop = "", y = 0;
    const i = line.indexOf(" if acc ");
    if (i >= 0) {
      body = line.slice(0, i);
      const c = line.slice(i + 8).trim().split(/\s+/);
      cop = c[0]; y = Number(c[1]);
    }
    const rhs = body.split("=")[1].trim();
    let kind, x;
    if (rhs.startsWith("acc +")) { kind = "+"; x = Number(rhs.slice(5).trim()); }
    else { kind = "-"; x = Number(rhs.split(/\s+/)[0]); }
    prog.push({ kind, x, cop, y });
  }
  return prog;
}

function part1(prog) {
  let acc = 2026;
  for (const { kind, x, cop, y } of prog) {
    if (cop === "<" && !(acc < y)) continue;
    if (cop === ">" && !(acc > y)) continue;
    acc = kind === "+" ? acc + x : x - acc;
  }
  return acc;
}

function norm(v) {
  v = v.filter(p => p[0] <= p[1]);
  v.sort((a, b) => a[0] - b[0]);
  const out = [];
  for (const [lo, hi] of v) {
    const last = out[out.length - 1];
    if (last && lo <= last[1] + 1) { if (hi > last[1]) last[1] = hi; }
    else out.push([lo, hi]);
  }
  return out;
}

function part2(prog) {
  let s = [[2026, 2026]];
  for (let i = prog.length - 1; i >= 0; i--) {
    const { kind, x, cop, y } = prog[i];
    let tl, th, sl, sh;
    if (cop === "<") { tl = NEG; th = y - 1; sl = y; sh = POS; }
    else { tl = y + 1; th = POS; sl = NEG; sh = y; }
    const next = [];
    for (const [a, b] of s) {
      let pa, pb;
      if (kind === "+") { pa = a - x; pb = b - x; } else { pa = x - b; pb = x - a; }
      if (cop) { pa = Math.max(pa, tl); pb = Math.min(pb, th); }
      next.push([pa, pb]);
    }
    if (cop) for (const [a, b] of s) next.push([Math.max(a, sl), Math.min(b, sh)]);
    s = norm(next);
  }
  let tot = 0;
  for (const [a, b] of s) {
    if (a <= NEG || b >= POS) throw new Error("preimage infinie");
    tot += b - a + 1;
  }
  return tot;
}

function solve(t) { const p = parse(t); return [part1(p), part2(p)]; }

const path = process.argv[2] || "input.txt";
const text = fs.readFileSync(path, "utf8");
const [p1, p2] = solve(text);
if (process.env.AOC_BENCH) {
  const [warm, n] = process.env.AOC_BENCH.split(",").map(Number);
  for (let i = 0; i < warm; i++) { const r = solve(text); if (r[0] !== p1 || r[1] !== p2) process.exit(1); }
  const ts = [];
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint();
    const r = solve(text);
    ts.push(Number(process.hrtime.bigint() - t0));
    if (r[0] !== p1 || r[1] !== p2) process.exit(1);
  }
  ts.sort((a, b) => a - b);
  const med = n % 2 ? ts[(n - 1) / 2] : Math.floor((ts[n / 2 - 1] + ts[n / 2]) / 2);
  const mean = Math.floor(ts.reduce((a, b) => a + b, 0) / n);
  console.error("BENCH median_ns=" + med + " min_ns=" + ts[0] + " max_ns=" + ts[n - 1] + " mean_ns=" + mean + " n=" + n + " warmup=" + warm);
}
console.log(p1);
console.log(p2);
