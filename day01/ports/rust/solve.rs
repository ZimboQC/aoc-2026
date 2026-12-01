// AoC 2026 jour 1 — Dusty Shed, en Rust. Tableau indexé par ID.
use std::{env, fs, time::Instant};
const MAXID: usize = 100_000;

fn pick3(cnt: &[u32], hi: usize, most: bool) -> u64 {
    let mut used: Vec<usize> = Vec::new();
    let mut prod = 1u64;
    for _ in 0..3 {
        let mut best: Option<usize> = None;
        for id in 0..=hi {
            if cnt[id] == 0 || used.contains(&id) { continue; }
            best = match best {
                None => Some(id),
                Some(b) if (most && cnt[id] > cnt[b]) || (!most && cnt[id] < cnt[b]) => Some(id),
                keep => keep,
            };
        }
        let b = best.expect("moins de 3 IDs");
        used.push(b);
        prod *= b as u64;
    }
    prod
}


fn solve_from(data: &[u8], cnt: &mut [u32], span: &mut usize) -> (u64, u64) {
    for slot in &mut cnt[..*span] { *slot = 0; }
    let (mut v, mut inn, mut hi) = (0usize, false, 0usize);
    for &ch in data {
        if ch.is_ascii_digit() { v = v * 10 + (ch - b'0') as usize; inn = true; }
        else if inn { cnt[v] += 1; hi = hi.max(v); v = 0; inn = false; }
    }
    if inn { cnt[v] += 1; hi = hi.max(v); }
    *span = hi + 1;
    (pick3(cnt, hi, true), pick3(cnt, hi, false))
}

fn env_int(key: &str, def: usize) -> usize {
    env::var(key).ok().and_then(|s| s.parse().ok()).unwrap_or(def)
}

fn bench(data: &[u8]) {
    let warmup = env_int("AOC_BENCH_WARMUP", 5000);
    let n = env_int("AOC_BENCH_N", 5000);
    let mut cnt = vec![0u32; MAXID];
    let mut span = MAXID;
    let mut ans = (0u64, 0u64);
    for _ in 0..warmup { ans = solve_from(data, &mut cnt, &mut span); }
    let (first1, first2) = ans;
    let mut times = Vec::with_capacity(n);
    for _ in 0..n {
        let t0 = Instant::now();
        ans = solve_from(data, &mut cnt, &mut span);
        times.push(t0.elapsed().as_nanos() as u128);
        if ans != (first1, first2) { panic!("réponse instable"); }
    }
    times.sort_unstable();
    let sum: u128 = times.iter().sum();
    println!("{}\n{}", first1, first2);
    eprintln!(
        "BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
        times[n / 2], times[0], times[n - 1], sum / n as u128, n, warmup
    );
}

fn main() {
    let path = env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let data = fs::read(path).expect("lecture");
    if env::var_os("AOC_BENCH").is_some() { bench(&data); return; }
    let mut cnt = vec![0u32; MAXID];
    let (mut v, mut inn, mut hi) = (0usize, false, 0usize);
    for &ch in &data {
        if ch.is_ascii_digit() { v = v * 10 + (ch - b'0') as usize; inn = true; }
        else if inn { cnt[v] += 1; hi = hi.max(v); v = 0; inn = false; }
    }
    if inn { cnt[v] += 1; hi = hi.max(v); }
    println!("{}\n{}", pick3(&cnt, hi, true), pick3(&cnt, hi, false));
}
