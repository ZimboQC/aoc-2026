// AoC 2026 jour 1 — Dusty Shed, en Rust. Tableau indexé par ID.
use std::{env, fs};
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

fn main() {
    let path = env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let data = fs::read(path).expect("lecture");
    let mut cnt = vec![0u32; MAXID];
    let (mut v, mut inn, mut hi) = (0usize, false, 0usize);
    for &ch in &data {
        if ch.is_ascii_digit() { v = v * 10 + (ch - b'0') as usize; inn = true; }
        else if inn { cnt[v] += 1; hi = hi.max(v); v = 0; inn = false; }
    }
    if inn { cnt[v] += 1; hi = hi.max(v); }
    println!("{}\n{}", pick3(&cnt, hi, true), pick3(&cnt, hi, false));
}
