// AoC 2026 jour 1 — Dusty Shed, en JavaScript (Node). Tableau typé indexé par ID.
const fs = require("fs");
const MAXID = 100000;

const cnt = new Uint32Array(MAXID);
let span = MAXID;

function solve(data) {
  cnt.fill(0, 0, span);
  let v = 0, inn = false, hi = 0;
  for (let i = 0; i < data.length; i++) {
    const ch = data[i];
    if (ch >= 48 && ch <= 57) { v = v * 10 + (ch - 48); inn = true; }
    else if (inn) { cnt[v]++; if (v > hi) hi = v; v = 0; inn = false; }
  }
  if (inn) { cnt[v]++; if (v > hi) hi = v; }
  span = hi + 1;

  function pick3(most) {
    const used = [];
    let prod = 1n;
    for (let k = 0; k < 3; k++) {
      let best = -1;
      for (let id = 0; id <= hi; id++) {
        if (!cnt[id] || used.includes(id)) continue;
        if (best < 0 || (most ? cnt[id] > cnt[best] : cnt[id] < cnt[best])) best = id;
      }
      used.push(best);
      prod *= BigInt(best);
    }
    return prod;
  }
  return [pick3(true), pick3(false)];
}

function envInt(key, def) {
  const s = process.env[key];
  return s ? parseInt(s, 10) : def;
}

const data = fs.readFileSync(process.argv[2] || "input.txt");
if (process.env.AOC_BENCH) {
  const warmup = envInt("AOC_BENCH_WARMUP", 5000);
  const n = envInt("AOC_BENCH_N", 5000);
  let ans;
  for (let i = 0; i < warmup; i++) ans = solve(data);
  const first = [ans[0], ans[1]];
  const times = new Array(n);
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint();
    ans = solve(data);
    times[i] = Number(process.hrtime.bigint() - t0);
    if (ans[0] !== first[0] || ans[1] !== first[1]) throw new Error("réponse instable");
  }
  times.sort((a, b) => a - b);
  const sum = times.reduce((s, x) => s + x, 0);
  console.log(`${first[0]}\n${first[1]}`);
  console.error(
    `BENCH median_ns=${times[Math.floor(n / 2)]} min_ns=${times[0]} max_ns=${times[n - 1]} mean_ns=${Math.trunc(sum / n)} n=${n} warmup=${warmup}`
  );
} else {
  const ans = solve(data);
  console.log(`${ans[0]}\n${ans[1]}`);
}
