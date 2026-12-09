// Jour 9 — Peaceful Parlor, port Rust de best.py (même algorithme que ../c/solve.c).
// Arêtes : 2p = p–(p+1), 2p+1 = p–(p+C). st : -1 inconnue, 0 coupée, 1 posée.
use std::time::Instant;

const COSTM: [i64; 16] = [0, 0, 0, 11, 0, 2, 5, 0, 0, 13, 3, 0, 7, 0, 0, 0];

struct S { r: usize, c: usize, n: usize, ncell: i32, grid: Vec<u8>, inc: Vec<i32>, st: Vec<i8>,
           fin: Vec<i32>, q: Vec<i32>, tr: Vec<i32>, ftr: Vec<(i32, i32)>, non: i32, lp: bool }

impl S {
    fn new(text: &str) -> S {
        let lines: Vec<&[u8]> = text.split('\n').map(|l| l.trim_end_matches('\r').as_bytes()).filter(|l| !l.is_empty()).collect();
        let r = lines.len(); let c = lines.iter().map(|l| l.len()).max().unwrap_or(0); let n = r * c;
        let mut grid = vec![b'#'; n];
        for (i, l) in lines.iter().enumerate() { grid[i * c..i * c + l.len()].copy_from_slice(l); }
        let mut inc = vec![-1i32; 4 * n];
        for p in 0..n {
            let (rr, cc) = (p / c, p % c); let pi = p as i32; let ci = c as i32;
            if rr > 0 { inc[4 * p] = 2 * (pi - ci) + 1; }
            if cc + 1 < c { inc[4 * p + 1] = 2 * pi; }
            if rr + 1 < r { inc[4 * p + 2] = 2 * pi + 1; }
            if cc > 0 { inc[4 * p + 3] = 2 * (pi - 1); }
        }
        let ncell = grid.iter().filter(|&&g| g != b'#').count() as i32;
        S { r, c, n, ncell, grid, inc, st: vec![0; 2 * n], fin: vec![0; n], q: Vec::new(), tr: Vec::new(), ftr: Vec::new(), non: 0, lp: false }
    }
    fn setv(&mut self, e: i32, v: i8) { self.st[e as usize] = v; self.q.push(e); self.tr.push(e); }
    fn cell(&mut self, p: usize) -> bool {
        let (mut on, mut un) = (0, 0);
        for k in 0..4 { let x = self.inc[4 * p + k]; if x >= 0 { match self.st[x as usize] { 1 => on += 1, -1 => un += 1, _ => {} } } }
        if on > 2 || on + un < 2 { return false; }
        if un > 0 && (on == 2 || on + un == 2) {
            let v = if on == 2 { 0 } else { 1 };
            for k in 0..4 { let x = self.inc[4 * p + k]; if x >= 0 && self.st[x as usize] < 0 { self.setv(x, v); } }
        }
        true
    }
    fn setfin(&mut self, i: i32, v: i32) { self.ftr.push((i, self.fin[i as usize])); self.fin[i as usize] = v; }
    fn propagate(&mut self) -> bool {
        let c = self.c as i32;
        while let Some(e) = self.q.pop() {
            let a = e >> 1; let b = if e & 1 == 1 { a + c } else { a + 1 };
            if self.lp && self.st[e as usize] == 1 {
                self.non += 1;
                let (ea, eb) = (self.fin[a as usize], self.fin[b as usize]);
                if ea == b { if self.non != self.ncell { self.q.clear(); return false; } }
                else {
                    self.setfin(ea, eb); self.setfin(eb, ea);
                    if self.non < self.ncell - 1 {
                        let d = eb - ea;
                        let f = if d == 1 { 2 * ea } else if d == -1 { 2 * eb } else if d == c { 2 * ea + 1 } else if d == -c { 2 * eb + 1 } else { -1 };
                        if f >= 0 && self.st[f as usize] < 0 { self.setv(f, 0); }
                    }
                }
            }
            for p in [a as usize, b as usize] {
                if self.grid[p] != b'#' && !self.cell(p) { self.q.clear(); return false; }
            }
        }
        true
    }
    fn init(&mut self) -> bool {
        self.q.clear(); self.tr.clear(); self.ftr.clear(); self.non = 0;
        for e in self.st.iter_mut() { *e = 0; }
        for p in 0..self.n { self.fin[p] = p as i32; for k in 0..4 { let x = self.inc[4 * p + k]; if x >= 0 { self.st[x as usize] = -1; } } }
        for p in 0..self.n { if self.grid[p] == b'#' { for k in 0..4 { let x = self.inc[4 * p + k]; if x >= 0 { self.st[x as usize] = 0; } } } }
        for p in 0..self.n {
            let m = match self.grid[p] { b'|' => 5, b'-' => 10, b'F' => 6, b'7' => 12, b'L' => 3, b'J' => 9, _ => 0 };
            if m == 0 { continue; }
            for k in 0..4 {
                let e = self.inc[4 * p + k]; let w = ((m >> k) & 1) as i8;
                if e < 0 { if w == 1 { return false; } }
                else if self.st[e as usize] < 0 { self.st[e as usize] = w; } else if self.st[e as usize] != w { return false; }
            }
        }
        for p in 0..self.n { for k in 1..=2 { let e = self.inc[4 * p + k]; if e >= 0 && self.st[e as usize] >= 0 { self.q.push(e); } } }
        for p in 0..self.n { if self.grid[p] != b'#' && !self.cell(p) { return false; } }
        true
    }
    fn score(&self, known_only: bool) -> i64 {
        let mut t = 0i64;
        for p in 0..self.n {
            if self.grid[p] == b'#' { continue; }
            let mut m = 0;
            for k in 0..4 { let x = self.inc[4 * p + k]; if x >= 0 && self.st[x as usize] == 1 { m |= 1 << k; } }
            if COSTM[m] != 0 { t += COSTM[m] * (1 + (p / self.c) as i64 + 1000 * (p % self.c) as i64); }
            else if !known_only { return -1; }
        }
        t
    }
    fn part1(&mut self) -> i64 { self.lp = false; if !self.init() || !self.propagate() { return -1; } self.score(true) }
    fn part2(&mut self) -> i64 {
        self.lp = true;
        if !self.init() { return -1; }
        let mut ok = self.propagate(); let mut scan = 0usize;
        let mut dec: Vec<(usize, i8, usize, usize, i32)> = Vec::new(); // arête, valeur essayée, marques
        loop {
            if ok {
                while scan < 2 * self.n && self.st[scan] >= 0 { scan += 1; }
                if scan == 2 * self.n { return self.score(false); }
                dec.push((scan, 1, self.tr.len(), self.ftr.len(), self.non));
                self.setv(scan as i32, 1); ok = self.propagate();
            } else {
                while let Some(&(_, 0, _, _, _)) = dec.last() { dec.pop(); }
                let Some(d) = dec.last_mut() else { return -1 };
                let (e, _, tm, fm, nn) = *d; d.1 = 0;
                while self.tr.len() > tm { let x = self.tr.pop().unwrap(); self.st[x as usize] = -1; }
                while self.ftr.len() > fm { let (i, v) = self.ftr.pop().unwrap(); self.fin[i as usize] = v; }
                self.non = nn; self.q.clear(); scan = e;
                self.setv(e as i32, 0); ok = self.propagate();
            }
        }
    }
}

fn solve(text: &str) -> (i64, i64) { let mut s = S::new(text); let _ = s.r; (s.part1(), s.part2()) }

fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".to_string());
    let text = std::fs::read_to_string(&path).expect("input");
    if std::env::var("AOC_BENCH").is_ok() {
        let wu: usize = std::env::var("AOC_BENCH_WARMUP").ok().and_then(|v| v.parse().ok()).unwrap_or(20);
        let n: usize = std::env::var("AOC_BENCH_N").ok().and_then(|v| v.parse().ok()).unwrap_or(100);
        let mut first = (0, 0);
        for _ in 0..wu { first = solve(&text); }
        let mut ts: Vec<i64> = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now(); let r = solve(&text); ts.push(t0.elapsed().as_nanos() as i64);
            if r != first { eprintln!("réponse instable"); std::process::exit(1); }
        }
        let sum: i64 = ts.iter().sum(); ts.sort();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}", ts[n / 2], ts[0], ts[n - 1], sum / n as i64, n, wu);
    } else { let (a, b) = solve(&text); println!("{}\n{}", a, b); }
}
