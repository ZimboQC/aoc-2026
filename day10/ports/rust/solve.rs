// Jour 10 — Icy Expanse, port Rust (même algorithme que best.py, sans le dédoublonnage des robots).
// P1 : distances BFS robot → abris, affectation de coût minimal par masques.
// P2 : A* sur l'état joint (base mixte, u64), h = max(distances seules, tables de paires exactes
//      quand |Ca|×|Cb| ≤ 1000), file par seaux de f (LIFO), table de hachage ouverte.
use std::time::Instant;

const PAIRMAX: usize = 1000;
const HBITS: u32 = 20;
const HCAP: usize = 1 << HBITS;
const NB: usize = 16384;

struct Robot { t: [Vec<usize>; 4], cells: Vec<usize>, goal: Vec<bool> }

fn bfs(r: &Robot, src: &[usize]) -> Vec<i32> {
    let mut d = vec![-1i32; r.cells.len()];
    let mut q: Vec<usize> = Vec::with_capacity(r.cells.len());
    for &s in src { d[s] = 0; q.push(s); }
    let mut k = 0;
    while k < q.len() {
        let x = q[k]; k += 1;
        for dir in 0..4 { let y = r.t[dir][x]; if d[y] < 0 { d[y] = d[x] + 1; q.push(y); } }
    }
    d
}

fn build(g: &[u8], h: usize, w: usize) -> Vec<Robot> {
    let dr = [-1i64, 1, 0, 0]; let dc = [0i64, 0, -1, 1];
    let mut cmap = vec![usize::MAX; h * w];
    let mut robs = Vec::new();
    for p in 0..h * w {
        if g[p] != b'@' { continue; }
        let mut cells = vec![p]; cmap[p] = 0;
        let mut k = 0;
        while k < cells.len() {
            let (pr, pc) = ((cells[k] / w) as i64, (cells[k] % w) as i64); k += 1;
            for d in 0..4 {
                let (qr, qc) = (pr + dr[d], pc + dc[d]);
                if qr < 0 || qr >= h as i64 || qc < 0 || qc >= w as i64 { continue; }
                let q = qr as usize * w + qc as usize;
                if g[q] != b'#' && cmap[q] == usize::MAX { cmap[q] = cells.len(); cells.push(q); }
            }
        }
        let n = cells.len();
        let mut t: [Vec<usize>; 4] = [vec![0; n], vec![0; n], vec![0; n], vec![0; n]];
        let mut goal = vec![false; n];
        for k in 0..n {
            let (pr, pc) = ((cells[k] / w) as i64, (cells[k] % w) as i64);
            goal[k] = g[cells[k]] == b'S';
            for d in 0..4 {
                let (qr, qc) = (pr + dr[d], pc + dc[d]);
                let mut to = k;
                if qr >= 0 && qr < h as i64 && qc >= 0 && qc < w as i64 && g[qr as usize * w + qc as usize] != b'#' {
                    to = cmap[qr as usize * w + qc as usize];
                }
                t[d][k] = to;
            }
        }
        robs.push(Robot { t, cells, goal });
    }
    robs
}

fn part1(g: &[u8], robs: &[Robot]) -> i64 {
    let mut sid = vec![usize::MAX; g.len()];
    let mut ns = 0;
    for p in 0..g.len() { if g[p] == b'S' { sid[p] = ns; ns += 1; } }
    let mut cost = vec![vec![-1i64; ns]; robs.len()];
    for (i, r) in robs.iter().enumerate() {
        let d = bfs(r, &[0]);
        for k in 0..r.cells.len() { if r.goal[k] { cost[i][sid[r.cells[k]]] = d[k] as i64; } }
    }
    const INF: i64 = 1 << 60;
    let mut dp = vec![INF; 1 << ns];
    dp[0] = 0;
    let mut best = INF;
    for m in 0..(1usize << ns) {
        if dp[m] == INF { continue; }
        let i = m.count_ones() as usize;
        if i == robs.len() { best = best.min(dp[m]); continue; }
        for j in 0..ns {
            if m >> j & 1 == 0 && cost[i][j] >= 0 && dp[m] + cost[i][j] < dp[m | 1 << j] { dp[m | 1 << j] = dp[m] + cost[i][j]; }
        }
    }
    best
}

struct Search { hkey: Vec<u64>, hval: Vec<i32>, head: Vec<i32>, nst: Vec<u64>, ng: Vec<i32>, nnext: Vec<i32> }

impl Search {
    fn new() -> Self { Search { hkey: vec![0; HCAP], hval: vec![0; HCAP], head: vec![-1; NB], nst: Vec::new(), ng: Vec::new(), nnext: Vec::new() } }
    #[inline] fn slot(k: u64) -> usize { (k.wrapping_mul(0x9E3779B97F4A7C15) >> (64 - HBITS)) as usize }
    #[inline] fn get(&self, k: u64) -> i32 {
        let mut h = Self::slot(k); let k1 = k + 1;
        while self.hkey[h] != 0 { if self.hkey[h] == k1 { return self.hval[h]; } h = (h + 1) & (HCAP - 1); }
        1 << 30
    }
    #[inline] fn put(&mut self, k: u64, v: i32) {
        let mut h = Self::slot(k); let k1 = k + 1;
        while self.hkey[h] != 0 && self.hkey[h] != k1 { h = (h + 1) & (HCAP - 1); }
        self.hkey[h] = k1; self.hval[h] = v;
    }
    fn push(&mut self, f: usize, s: u64, g: i32) {
        if f >= NB { return; }     // h infinie (impasse d'une abstraction de paire) : jamais le but, abandonné
        self.nst.push(s); self.ng.push(g); self.nnext.push(self.head[f]); self.head[f] = (self.nst.len() - 1) as i32;
    }
}

fn part2(robs: &[Robot], se: &mut Search) -> i64 {
    let n = robs.len();
    let sz: Vec<usize> = robs.iter().map(|r| r.cells.len()).collect();
    let dsh: Vec<Vec<i32>> = robs.iter().map(|r| {
        let src: Vec<usize> = (0..r.cells.len()).filter(|&k| r.goal[k]).collect(); bfs(r, &src)
    }).collect();
    let mut pairs: Vec<(usize, usize, Vec<i32>)> = Vec::new();
    for a in 0..n {
        for b in a + 1..n {
            let (na, nb) = (sz[a], sz[b]);
            if na * nb > PAIRMAX { continue; }
            let mut d: Vec<i32> = (0..na * nb).map(|x| if robs[a].goal[x / nb] && robs[b].goal[x % nb] { 0 } else { 1 << 29 }).collect();
            let mut ch = true;
            while ch {
                ch = false;
                for x in 0..na * nb {
                    if d[x] == 0 { continue; }
                    let (xa, xb) = (x / nb, x % nb);
                    let mut m = 1 << 29;
                    for dir in 0..4 { m = m.min(d[robs[a].t[dir][xa] * nb + robs[b].t[dir][xb]]); }
                    if m + 1 < d[x] { d[x] = m + 1; ch = true; }
                }
            }
            pairs.push((a, b, d));
        }
    }
    let mut mult = vec![1u64; n];
    for i in 1..n { mult[i] = mult[i - 1] * sz[i - 1] as u64; }
    let heur = |pos: &[usize]| -> i32 {
        let mut h = 0;
        for i in 0..n { h = h.max(dsh[i][pos[i]]); }
        for (a, b, d) in &pairs { h = h.max(d[pos[*a] * sz[*b] + pos[*b]]); }
        h
    };
    se.hkey.iter_mut().for_each(|x| *x = 0);
    se.head.iter_mut().for_each(|x| *x = -1);
    se.nst.clear(); se.ng.clear(); se.nnext.clear();
    let mut pos = vec![0usize; n]; let mut np = vec![0usize; n];
    let mut f = heur(&pos) as usize;
    se.put(0, 0); se.push(f, 0, 0);
    loop {
        if se.head[f] < 0 { f += 1; if f >= NB { return -1; } continue; }
        let nd = se.head[f] as usize; se.head[f] = se.nnext[nd];
        let (s, g) = (se.nst[nd], se.ng[nd]);
        if se.get(s) != g { continue; }
        if g as usize == f { return g as i64; }
        let mut t = s;
        for i in 0..n { pos[i] = (t % sz[i] as u64) as usize; t /= sz[i] as u64; }
        for dir in 0..4 {
            let mut ns = 0u64;
            for i in 0..n { np[i] = robs[i].t[dir][pos[i]]; ns += np[i] as u64 * mult[i]; }
            if g + 1 < se.get(ns) { se.put(ns, g + 1); let h = heur(&np); se.push((g + 1 + h) as usize, ns, g + 1); }
        }
    }
}

fn solve(text: &str, se: &mut Search) -> (i64, i64) {
    let (mut a, mut b) = (1i64, 1i64);
    for block in text.split("\n\n") {
        let lines: Vec<&str> = block.lines().filter(|l| !l.is_empty()).collect();
        if lines.is_empty() { continue; }
        let h = lines.len(); let w = lines.iter().map(|l| l.len()).max().unwrap();
        let mut g = vec![b'#'; h * w];
        for (r, l) in lines.iter().enumerate() { g[r * w..r * w + l.len()].copy_from_slice(l.as_bytes()); }
        let robs = build(&g, h, w);
        a *= part1(&g, &robs);
        b *= part2(&robs, se);
    }
    (a, b)
}

fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let text = std::fs::read_to_string(path).expect("input");
    let mut se = Search::new();
    if std::env::var("AOC_BENCH").is_ok() {
        let wu: usize = std::env::var("AOC_BENCH_WARMUP").ok().and_then(|v| v.parse().ok()).unwrap_or(20);
        let n: usize = std::env::var("AOC_BENCH_N").ok().and_then(|v| v.parse().ok()).unwrap_or(100);
        let mut r = (0, 0);
        for _ in 0..wu { r = solve(&text, &mut se); }
        let mut ts: Vec<u128> = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now(); let x = solve(&text, &mut se); ts.push(t0.elapsed().as_nanos());
            if x != r { eprintln!("réponse instable"); std::process::exit(1); }
        }
        ts.sort();
        let sum: u128 = ts.iter().sum();
        println!("{}\n{}", r.0, r.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}", ts[n / 2], ts[0], ts[n - 1], sum / n as u128, n, wu);
    } else {
        let r = solve(&text, &mut se);
        println!("{}\n{}", r.0, r.1);
    }
}
