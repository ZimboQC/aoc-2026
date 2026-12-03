// AoC 2026 jour 3 — Foggy Forest, en Rust.
// Paires d'arbres (p, q) avec v = q − p = (a, b), a > 0, b ≥ 0 : vecteur d'arête canonique.
// Coins p, q, q + rot(v), p + rot(v), rot(a, b) = (−b, a). Partie 1 : b = 0 ; partie 2 : tous.
use std::time::Instant;

fn solve(data: &[u8]) -> (i64, i64) {
    let lines: Vec<&[u8]> = data
        .split(|&c| c == b'\n')
        .map(|l| if l.last() == Some(&b'\r') { &l[..l.len() - 1] } else { l })
        .filter(|l| !l.is_empty())
        .collect();
    let h = lines.len() as i32;
    let w = lines.iter().map(|l| l.len()).max().unwrap_or(0) as i32;
    let mut grid = vec![false; (h * w) as usize];
    let mut trees: Vec<(i32, i32)> = Vec::new();
    for (r, l) in lines.iter().enumerate() {
        for (c, &ch) in l.iter().enumerate() {
            if ch == b'#' {
                grid[r * w as usize + c] = true;
                trees.push((r as i32, c as i32));
            }
        }
    }
    let tree = |r: i32, c: i32| r >= 0 && r < h && c >= 0 && c < w && grid[(r * w + c) as usize];
    let (mut p1, mut p2) = (0i64, 0i64);
    for x in 0..trees.len() {
        let (pr, pc) = trees[x];
        for &(qr, qc) in &trees[x + 1..] {
            let (a, b) = (qr - pr, qc - pc);
            if a <= 0 || b < 0 { continue; }
            if tree(qr - b, qc + a) && tree(pr - b, pc + a) {
                p2 += 1;
                if b == 0 { p1 += 1; }
            }
        }
    }
    (p1, p2)
}

fn env_int(k: &str, def: usize) -> usize {
    std::env::var(k).ok().and_then(|s| s.parse().ok()).unwrap_or(def)
}

fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let data = std::fs::read(&path).expect("lecture");
    if std::env::var_os("AOC_BENCH").is_some() {
        let warmup = env_int("AOC_BENCH_WARMUP", 50);
        let n = env_int("AOC_BENCH_N", 200);
        let mut ans = (0, 0);
        for _ in 0..warmup { ans = solve(std::hint::black_box(&data)); }
        let first = ans;
        let mut times = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now();
            ans = solve(std::hint::black_box(&data));
            times.push(t0.elapsed().as_nanos() as u64);
            if ans != first { panic!("réponse instable"); }
        }
        times.sort_unstable();
        let sum: u64 = times.iter().sum();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
                  times[n / 2], times[0], times[n - 1], sum / n as u64, n, warmup);
        return;
    }
    let (p1, p2) = solve(&data);
    println!("{}\n{}", p1, p2);
}
