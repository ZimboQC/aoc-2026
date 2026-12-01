// AoC 2026 jour 1 — Dusty Shed, en JavaScript (Node). Tableau typé indexé par ID.
const fs = require("fs");
const MAXID = 100000;
const data = fs.readFileSync(process.argv[2] || "input.txt");
const cnt = new Uint32Array(MAXID);
let v = 0, inn = false, hi = 0;
for (let i = 0; i < data.length; i++) {
  const ch = data[i];
  if (ch >= 48 && ch <= 57) { v = v * 10 + (ch - 48); inn = true; }
  else if (inn) { cnt[v]++; if (v > hi) hi = v; v = 0; inn = false; }
}
if (inn) { cnt[v]++; if (v > hi) hi = v; }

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
console.log(`${pick3(true)}\n${pick3(false)}`);
