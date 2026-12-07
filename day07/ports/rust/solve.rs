// Jour 7 — Lava Flows, port Rust (même algorithme que best.py, arithmétique modulo p = 999 999 937).
// Union-find pondéré pour « at » / « from », Gauss–Jordan modulo p sur les « between ».
// Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
use std::collections::HashMap;
const P: i64 = 999999937;

fn md(v: i64) -> i64 { let r = v % P; if r < 0 { r + P } else { r } }
fn pw(mut a: i64, mut e: i64) -> i64 { let mut r = 1; a %= P; while e > 0 { if e & 1 == 1 { r = r * a % P; } a = a * a % P; e >>= 1; } r }

struct Uf { par: Vec<usize>, ox: Vec<i64>, oy: Vec<i64> }
impl Uf {
    fn find(&self, mut v: usize) -> (usize, i64, i64) {
        let (mut x, mut y) = (0, 0);
        while self.par[v] != v { x += self.ox[v]; y += self.oy[v]; v = self.par[v]; }
        (v, x, y)
    }
    fn unite(&mut self, a: usize, b: usize, dx: i64, dy: i64) {
        let (mut ra, ax, ay) = self.find(a); let (mut rb, bx, by) = self.find(b);
        if ra == rb { assert!(ax - bx == dx && ay - by == dy, "contradiction"); return; }
        let (mut kx, mut ky) = (dx + bx - ax, dy + by - ay);
        if ra == 0 { std::mem::swap(&mut ra, &mut rb); kx = -kx; ky = -ky; }
        self.par[ra] = rb; self.ox[ra] = kx; self.oy[ra] = ky;
    }
}

fn num(s: &str) -> i64 { s.trim_start_matches('+').parse().unwrap() }

fn solve(text: &str) -> [String; 2] {
    let mut ids: HashMap<&str, usize> = HashMap::new();
    let mut uf = Uf { par: vec![0], ox: vec![0], oy: vec![0] };
    let mut bts: Vec<[usize; 3]> = Vec::new();
    fn get<'a>(s: &'a str, uf: &mut Uf, ids: &mut HashMap<&'a str, usize>) -> usize {
        if let Some(&i) = ids.get(s) { return i; }
        let i = uf.par.len(); uf.par.push(i); uf.ox.push(0); uf.oy.push(0); ids.insert(s, i); i
    }
    for line in text.lines() {
        let line = line.trim(); if line.is_empty() { continue; }
        let (n, rest) = line.split_once(" is ").unwrap();
        let n = get(n, &mut uf, &mut ids);
        if let Some(r) = rest.strip_prefix("at ") {
            let (x, y) = r.split_once(',').unwrap(); uf.unite(n, 0, num(x), num(y));
        } else if let Some(r) = rest.strip_prefix("between ") {
            let (a, b) = r.split_once(" and ").unwrap();
            let a = get(a, &mut uf, &mut ids); let b = get(b, &mut uf, &mut ids); bts.push([n, a, b]);
        } else {
            let (d, s) = rest.split_once(" from ").unwrap(); let (x, y) = d.split_once(',').unwrap();
            let s = get(s, &mut uf, &mut ids); uf.unite(n, s, num(x), num(y));
        }
    }
    let mut col = vec![usize::MAX; uf.par.len()]; let mut ncol = 0;
    let fb: Vec<[(usize, i64, i64); 3]> = bts.iter().map(|t| [uf.find(t[0]), uf.find(t[1]), uf.find(t[2])]).collect();
    for f in &fb { for &(r, _, _) in f { if r != 0 && col[r] == usize::MAX { col[r] = ncol; ncol += 1; } } }
    let w = ncol + 2; let nb = fb.len(); let mut m = vec![0i64; nb * w];
    const CF: [i64; 3] = [2, -1, -1];
    for (i, f) in fb.iter().enumerate() {
        let (mut cx, mut cy) = (0, 0);
        for j in 0..3 { let (r, x, y) = f[j]; cx -= CF[j] * x; cy -= CF[j] * y;
            if r != 0 { let c = col[r]; m[i * w + c] = md(m[i * w + c] + CF[j]); } }
        m[i * w + ncol] = md(cx); m[i * w + ncol + 1] = md(cy);
    }
    let mut pivrow = vec![usize::MAX; ncol]; let mut pr = 0;
    for c in 0..ncol {
        if pr >= nb { break; }
        let sel = match (pr..nb).find(|&r| m[r * w + c] != 0) { Some(s) => s, None => continue };
        if sel != pr { for k in 0..w { m.swap(sel * w + k, pr * w + k); } }
        let inv = pw(m[pr * w + c], P - 2);
        for k in c..w { m[pr * w + k] = m[pr * w + k] * inv % P; }
        let (head, tail) = m.split_at_mut(pr * w); let (b, tail2) = tail.split_at_mut(w);
        for q in head.chunks_mut(w).chain(tail2.chunks_mut(w)) {
            let f = q[c]; if f == 0 { continue; }
            for k in c..w { if b[k] != 0 { q[k] = (q[k] + (P - f) * b[k]) % P; } }
        }
        pivrow[c] = pr; pr += 1;
    }
    for r in pr..nb { assert!(m[r * w + ncol] == 0 && m[r * w + ncol + 1] == 0, "contradiction"); }
    let sg = |v: i64| if v > P / 2 { v - P } else { v };
    let mut out = [String::from("?"), String::from("?")];
    for (t, name) in ["SHOVEL", "X"].iter().enumerate() {
        let Some(&id) = ids.get(name) else { continue };
        let (q, fx, fy) = uf.find(id); let (mut vx, mut vy) = (0, 0);
        if q != 0 {
            let c = col[q]; if c == usize::MAX || pivrow[c] == usize::MAX { continue; }
            let row = &m[pivrow[c] * w..pivrow[c] * w + w];
            if (0..ncol).any(|k| k != c && row[k] != 0) { continue; }
            vx = sg(row[ncol]); vy = sg(row[ncol + 1]);
        }
        out[t] = format!("{},{}", vx + fx, vy + fy);
    }
    out
}

fn main() {
    let path = std::env::args().nth(1).unwrap_or("input.txt".into());
    let text = std::fs::read_to_string(path).expect("input");
    if std::env::var("AOC_BENCH").is_ok() {
        let wu: usize = std::env::var("AOC_BENCH_WARMUP").ok().and_then(|v| v.parse().ok()).unwrap_or(20);
        let n: usize = std::env::var("AOC_BENCH_N").ok().and_then(|v| v.parse().ok()).unwrap_or(100);
        let mut first = solve(&text); for _ in 1..wu { first = solve(&text); }
        let mut ts = Vec::with_capacity(n);
        for _ in 0..n { let t0 = std::time::Instant::now(); let r = std::hint::black_box(solve(&text)); ts.push(t0.elapsed().as_nanos() as u64); assert!(r == first, "réponse instable"); }
        ts.sort(); let sum: u64 = ts.iter().sum();
        println!("{}\n{}", first[0], first[1]);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}", ts[n / 2], ts[0], ts[n - 1], sum / n as u64, n, wu);
    } else { let r = solve(&text); println!("{}\n{}", r[0], r[1]); }
}
