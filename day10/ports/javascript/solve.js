// Jour 10 — Icy Expanse, port JavaScript (même algorithme que best.py, sans le dédoublonnage des robots).
// P1 : distances BFS robot → abris, affectation de coût minimal par masques.
// P2 : A* sur l'état joint (base mixte : ≤ 17¹² ≈ 5,8e14 < 2⁵³, un Number suffit), h = max(distances
//      seules, tables de paires exactes quand |Ca|×|Cb| ≤ 1000), file par seaux de f (LIFO), Map g.
'use strict';
const fs = require('fs');
const PAIRMAX = 1000, NB = 16384;
const DR = [-1, 1, 0, 0], DC = [0, 0, -1, 1];

function bfs(r, src) {
  const n = r.cells.length, d = new Int32Array(n).fill(-1), q = new Int32Array(n);
  let qt = 0;
  for (const s of src) { d[s] = 0; q[qt++] = s; }
  for (let k = 0; k < qt; k++) { const x = q[k]; for (let dir = 0; dir < 4; dir++) { const y = r.t[dir][x]; if (d[y] < 0) { d[y] = d[x] + 1; q[qt++] = y; } } }
  return d;
}

function build(g, h, w) {
  const cmap = new Int32Array(h * w).fill(-1), robs = [];
  for (let p = 0; p < h * w; p++) {
    if (g[p] !== '@') continue;
    const cells = [p]; cmap[p] = 0;
    for (let k = 0; k < cells.length; k++) {
      const pr = Math.floor(cells[k] / w), pc = cells[k] % w;
      for (let d = 0; d < 4; d++) {
        const qr = pr + DR[d], qc = pc + DC[d];
        if (qr < 0 || qr >= h || qc < 0 || qc >= w) continue;
        const q = qr * w + qc;
        if (g[q] !== '#' && cmap[q] < 0) { cmap[q] = cells.length; cells.push(q); }
      }
    }
    const n = cells.length, t = [0, 1, 2, 3].map(() => new Int32Array(n)), goal = new Uint8Array(n);
    for (let k = 0; k < n; k++) {
      const pr = Math.floor(cells[k] / w), pc = cells[k] % w;
      goal[k] = g[cells[k]] === 'S' ? 1 : 0;
      for (let d = 0; d < 4; d++) {
        const qr = pr + DR[d], qc = pc + DC[d];
        let to = k;
        if (qr >= 0 && qr < h && qc >= 0 && qc < w && g[qr * w + qc] !== '#') to = cmap[qr * w + qc];
        t[d][k] = to;
      }
    }
    robs.push({ t, cells, goal });
  }
  return robs;
}

function popcount(m) { let c = 0; while (m) { m &= m - 1; c++; } return c; }

function part1(g, robs) {
  const sid = new Int32Array(g.length); let ns = 0;
  for (let p = 0; p < g.length; p++) if (g[p] === 'S') sid[p] = ns++;
  const cost = robs.map(r => {
    const row = new Array(ns).fill(-1), d = bfs(r, [0]);
    for (let k = 0; k < r.cells.length; k++) if (r.goal[k]) row[sid[r.cells[k]]] = d[k];
    return row;
  });
  const INF = Number.MAX_SAFE_INTEGER, dp = new Float64Array(1 << ns).fill(INF);
  dp[0] = 0; let best = INF;
  for (let m = 0; m < 1 << ns; m++) {
    if (dp[m] === INF) continue;
    const i = popcount(m);
    if (i === robs.length) { if (dp[m] < best) best = dp[m]; continue; }
    for (let j = 0; j < ns; j++)
      if (!(m >> j & 1) && cost[i][j] >= 0 && dp[m] + cost[i][j] < dp[m | 1 << j]) dp[m | 1 << j] = dp[m] + cost[i][j];
  }
  return best;
}

function part2(robs) {
  const n = robs.length, sz = robs.map(r => r.cells.length);
  const dsh = robs.map(r => { const src = []; for (let k = 0; k < r.cells.length; k++) if (r.goal[k]) src.push(k); return bfs(r, src); });
  const PA = [], PB = [], PD = [];
  for (let a = 0; a < n; a++)
    for (let b = a + 1; b < n; b++) {
      const na = sz[a], nb = sz[b];
      if (na * nb > PAIRMAX) continue;
      const d = new Int32Array(na * nb);
      for (let x = 0; x < na * nb; x++) d[x] = (robs[a].goal[Math.floor(x / nb)] && robs[b].goal[x % nb]) ? 0 : 1 << 29;
      for (let ch = true; ch;) {
        ch = false;
        for (let x = 0; x < na * nb; x++) {
          if (d[x] === 0) continue;
          const xa = Math.floor(x / nb), xb = x % nb;
          let m = 1 << 29;
          for (let dir = 0; dir < 4; dir++) { const v = d[robs[a].t[dir][xa] * nb + robs[b].t[dir][xb]]; if (v < m) m = v; }
          if (m + 1 < d[x]) { d[x] = m + 1; ch = true; }
        }
      }
      PA.push(a); PB.push(b); PD.push(d);
    }
  const mult = new Array(n).fill(1);
  for (let i = 1; i < n; i++) mult[i] = mult[i - 1] * sz[i - 1];
  const heur = pos => {
    let h = 0;
    for (let i = 0; i < n; i++) { const v = dsh[i][pos[i]]; if (v > h) h = v; }
    for (let k = 0; k < PD.length; k++) { const v = PD[k][pos[PA[k]] * sz[PB[k]] + pos[PB[k]]]; if (v > h) h = v; }
    return h;
  };
  const best = new Map(), buckets = [];
  const pos = new Int32Array(n), np = new Int32Array(n);
  let f = heur(pos);
  best.set(0, 0); buckets[f] = [0, 0];               // seau = pile plate [état, g, état, g, ...]
  for (;;) {
    const bk = buckets[f];
    if (!bk || bk.length === 0) { if (++f >= NB) return -1; continue; }
    const g = bk.pop(), s = bk.pop();
    if (best.get(s) !== g) continue;
    if (g === f) return g;
    let t = s;
    for (let i = 0; i < n; i++) { pos[i] = t % sz[i]; t = Math.floor(t / sz[i]); }
    for (let dir = 0; dir < 4; dir++) {
      let ns = 0;
      for (let i = 0; i < n; i++) { np[i] = robs[i].t[dir][pos[i]]; ns += np[i] * mult[i]; }
      const old = best.get(ns);
      if (old === undefined || g + 1 < old) {
        best.set(ns, g + 1);
        const nf = g + 1 + heur(np);
        if (nf >= NB) continue;   // h infinie (impasse d'une abstraction de paire) : jamais le but, abandonné
        (buckets[nf] || (buckets[nf] = [])).push(ns, g + 1);
      }
    }
  }
}

function solve(text) {
  let a = 1, b = 1;
  for (const block of text.split('\n\n')) {
    const lines = block.split('\n').filter(l => l.length);
    if (!lines.length) continue;
    const h = lines.length, w = Math.max(...lines.map(l => l.length));
    const g = new Array(h * w).fill('#');
    lines.forEach((l, r) => { for (let c = 0; c < l.length; c++) g[r * w + c] = l[c]; });
    const robs = build(g, h, w);
    a *= part1(g, robs);
    b *= part2(robs);
  }
  return [a, b];
}

const text = fs.readFileSync(process.argv[2] || 'input.txt', 'utf8');
if (process.env.AOC_BENCH) {
  const wu = +(process.env.AOC_BENCH_WARMUP || 20), n = +(process.env.AOC_BENCH_N || 100);
  let r;
  for (let i = 0; i < wu; i++) r = solve(text);
  const ts = [];
  for (let i = 0; i < n; i++) {
    const t0 = process.hrtime.bigint(); const x = solve(text); ts.push(Number(process.hrtime.bigint() - t0));
    if (x[0] !== r[0] || x[1] !== r[1]) { console.error('réponse instable'); process.exit(1); }
  }
  ts.sort((x, y) => x - y);
  console.log(r[0] + '\n' + r[1]);
  console.error(`BENCH median_ns=${ts[n >> 1]} min_ns=${ts[0]} max_ns=${ts[n - 1]} mean_ns=${Math.floor(ts.reduce((s, v) => s + v, 0) / n)} n=${n} warmup=${wu}`);
} else {
  const r = solve(text);
  console.log(r[0] + '\n' + r[1]);
}
