// AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en Rust.
// Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un chiffre chacun), [oct], [bksp],
// calculés en entier, chiffre par chiffre. Partie 1 : valeurs distinctes en ≤ 3 pressions
// (BFS par couches, sans plafond). Partie 2 : BFS sur 0..9999, un bouton qui dépasserait
// 9999 ne fait rien.
use std::time::Instant;

#[derive(Clone, Copy)]
enum Btn { App(i64, i64), Mul(i64), Div(i64), Rep(i64, i64), Oct, Bksp }

fn parse(s: &str) -> Vec<Btn> {
    let mut v = Vec::new();
    for tok in s.split('[').skip(1) {
        let t = tok.split(']').next().unwrap();
        v.push(if t == "oct" { Btn::Oct } else if t == "bksp" { Btn::Bksp }
            else if let Some(a) = t.strip_prefix('*') { Btn::Mul(a.parse().unwrap()) }
            else if let Some(a) = t.strip_prefix('/') { Btn::Div(a.parse().unwrap()) }
            else if let Some((a, b)) = t.split_once("->") {
                assert!(a.len() == 1 && b.len() == 1, "remplacement à un chiffre seulement");
                Btn::Rep(a.parse().unwrap(), b.parse().unwrap())
            } else { Btn::App(t.parse().unwrap(), 10i64.pow(t.len() as u32)) });
    }
    v
}

#[inline]
fn press(mut v: i64, b: Btn) -> i64 {
    let (mut r, mut place) = (0i64, 1i64);
    match b {
        Btn::App(a, k) => if v == 0 { a } else { v * k + a },
        Btn::Mul(a) => v * a,
        Btn::Div(a) => v / a,
        Btn::Bksp => v / 10,
        Btn::Oct => { loop { r += (v % 8) * place; place *= 10; v /= 8; if v == 0 { break r; } } }
        Btn::Rep(a, c) => { loop { let mut d = v % 10; if d == a { d = c; } r += d * place; place *= 10; v /= 10; if v == 0 { break r; } } }
    }
}

fn solve(s: &str) -> (i64, i64) {
    let bt = parse(s);
    let mut seen: Vec<i64> = vec![0];
    let mut lo = 0;
    for _ in 0..3 {
        let hi = seen.len();
        for i in lo..hi {
            for &b in &bt {
                let w = press(seen[i], b);
                if !seen.contains(&w) { seen.push(w); }
            }
        }
        lo = hi;
    }
    let p1: i64 = seen.iter().sum();
    let mut vis = [false; 10000];
    let mut q: Vec<usize> = Vec::with_capacity(10000);
    q.push(0); vis[0] = true;
    let mut h = 0;
    while h < q.len() {
        let v = q[h]; h += 1;
        for &b in &bt {
            let w = press(v as i64, b);
            if w <= 9999 && !vis[w as usize] { vis[w as usize] = true; q.push(w as usize); }
        }
    }
    (p1, q.iter().map(|&x| x as i64).sum())
}

fn env_usize(k: &str, d: usize) -> usize { std::env::var(k).ok().and_then(|s| s.parse().ok()).unwrap_or(d) }

fn main() {
    let path = std::env::args().nth(1).unwrap_or_else(|| "input.txt".into());
    let text = std::fs::read_to_string(path).expect("lecture");
    if std::env::var_os("AOC_BENCH").is_some() {
        let warmup = env_usize("AOC_BENCH_WARMUP", 50); let n = env_usize("AOC_BENCH_N", 200);
        let mut first = (0, 0);
        for _ in 0..warmup { first = solve(std::hint::black_box(&text)); }
        let mut times: Vec<u128> = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now();
            let r = solve(std::hint::black_box(&text));
            times.push(t0.elapsed().as_nanos());
            if r != first { panic!("réponse instable"); }
        }
        times.sort();
        let sum: u128 = times.iter().sum();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
            times[n / 2], times[0], times[n - 1], sum / n as u128, n, warmup);
    } else {
        let (a, b) = solve(&text);
        println!("{}\n{}", a, b);
    }
}
