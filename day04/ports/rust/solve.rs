// AoC 2026 jour 4 — Perilous Pier, en Rust.
// Plus petit p tel que chaque colonne r (positions r, r+p, …) n'a qu'une couleur connue.
// Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées.
use std::time::Instant;

fn period(s: &[u8]) -> u64 {
    let n = s.len();
    'p: for p in 1..=n {
        for r in 0..p {
            let mut c0 = 0u8;
            let mut i = r;
            while i < n {
                let ch = s[i];
                if ch != b'?' {
                    if c0 == 0 { c0 = ch; } else if ch != c0 { continue 'p; }
                }
                i += p;
            }
        }
        return p as u64;
    }
    0
}

fn solve(data: &[u8]) -> (u64, u64) {
    let mut all = Vec::with_capacity(data.len());
    let mut p1 = 0;
    for line in data.split(|&c| c == b'\n' || c == b'\r' || c == b' ') {
        if line.is_empty() { continue; }
        p1 += period(line);
        all.extend_from_slice(line);
    }
    (p1, period(&all))
}

fn env_int(k: &str, d: usize) -> usize {
    std::env::var(k).ok().and_then(|v| v.parse().ok()).unwrap_or(d)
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
        let mut times: Vec<u64> = Vec::with_capacity(n);
        for _ in 0..n {
            let t = Instant::now();
            ans = solve(std::hint::black_box(&data));
            times.push(t.elapsed().as_nanos() as u64);
            if ans != first { eprintln!("réponse instable"); std::process::exit(1); }
        }
        times.sort();
        let sum: u64 = times.iter().sum();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
                  times[n / 2], times[0], times[n - 1], sum / n as u64, n, warmup);
        return;
    }
    let (p1, p2) = solve(&data);
    println!("{}\n{}", p1, p2);
}
