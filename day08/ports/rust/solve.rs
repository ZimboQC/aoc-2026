// Jour 8 — Word Pass, port Rust (même algorithme que best.py : remontée de la position vers le seed).
// Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
use std::time::Instant;
const OFFSET: i64 = 100_000_000_000_000;

fn isqrt(x: i64) -> i64 {
    let mut r = (x as f64).sqrt() as i64;
    while r * r > x { r -= 1; }
    while (r + 1) * (r + 1) <= x { r += 1; }
    r
}
fn letter(seed: &[u8], mut p: i64) -> u8 {
    let l0 = seed.len() as i64;
    while p >= l0 {
        let q = p - l0;
        let k = (isqrt(8 * q + 1) - 1) / 2 + 1; // T(k-1) <= p < T(k)
        let j = p - (l0 + (k - 1) * k / 2);
        p = 2 * k - 2 - j;
    }
    seed[p as usize]
}
fn solve(text: &str) -> (String, String) {
    let v: Vec<&str> = text.lines().filter(|l| !l.trim().is_empty())
        .map(|l| l.splitn(2, ':').nth(1).unwrap().trim()).collect();
    let seed = v[0].as_bytes();
    let st: i64 = v[1].parse().unwrap();
    let n: i64 = v[2].parse().unwrap();
    let pw = |b: i64| (0..n).map(|i| letter(seed, b + i) as char).collect::<String>();
    (pw(st - 1), pw(st - 1 + OFFSET))
}
fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let text = std::fs::read_to_string(path).expect("input");
    if std::env::var("AOC_BENCH").is_ok() {
        let wu: usize = std::env::var("AOC_BENCH_WARMUP").ok().and_then(|s| s.parse().ok()).unwrap_or(20);
        let n: usize = std::env::var("AOC_BENCH_N").ok().and_then(|s| s.parse().ok()).unwrap_or(100);
        let mut first = solve(&text);
        for _ in 0..wu { first = solve(std::hint::black_box(&text)); }
        let mut ts: Vec<u128> = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now();
            let r = solve(std::hint::black_box(&text));
            ts.push(t0.elapsed().as_nanos());
            if r != first { eprintln!("réponse instable"); std::process::exit(1); }
        }
        ts.sort();
        let sum: u128 = ts.iter().sum();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
                  ts[n / 2], ts[0], ts[n - 1], sum / n as u128, n, wu);
    } else {
        let (a, b) = solve(&text);
        println!("{}\n{}", a, b);
    }
}
