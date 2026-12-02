// AoC 2026 jour 2 — Fulminating Farmland, en Rust.
// Une passe : partie 1 (distance modulo 6) + compteurs ; partie 2 : glouton par couleurs.
use std::time::Instant;

fn col(b: u8) -> Option<usize> {
    match b {
        b'r' => Some(0), b'o' => Some(1), b'y' => Some(2),
        b'g' => Some(3), b'b' => Some(4), b'v' => Some(5),
        _ => None,
    }
}

fn solve(data: &[u8]) -> (i64, i64) {
    let mut cnt = [0i64; 6];
    let (mut pos, mut tot) = (0usize, 0i64);
    for &b in data {
        if let Some(t) = col(b) {
            tot += ((t + 6 - pos - 1) % 6 + 1) as i64;
            pos = t;
            cnt[t] += 1;
        }
    }
    let p1 = tot;
    let (mut pos, mut tot) = (0usize, 0i64);
    loop {
        tot += 6 * cnt[pos];
        cnt[pos] = 0;
        let mut moved = false;
        for d in (1..=5).rev() {
            let t = (pos + d) % 6;
            if cnt[t] > 0 {
                tot += d as i64; cnt[t] -= 1; pos = t; moved = true;
                break;
            }
        }
        if !moved { break; }
    }
    (p1, tot)
}

fn env_int(k: &str, def: usize) -> usize {
    std::env::var(k).ok().and_then(|s| s.parse().ok()).unwrap_or(def)
}

fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let data = std::fs::read(&path).expect("lecture");
    if std::env::var_os("AOC_BENCH").is_some() {
        let warmup = env_int("AOC_BENCH_WARMUP", 5000);
        let n = env_int("AOC_BENCH_N", 5000);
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
