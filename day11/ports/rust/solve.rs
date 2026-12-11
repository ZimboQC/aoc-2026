// Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
// Partie 2 : remontée du programme, ensemble des entrées possibles = union d'intervalles fermés triés.
use std::env;
use std::fs;
use std::time::Instant;

const NEG: i64 = -(1 << 60);
const POS: i64 = 1 << 60;

#[derive(Clone, Copy)]
struct Ins { kind: u8, x: i64, cop: u8, y: i64 }

fn parse(t: &str) -> Vec<Ins> {
    let mut prog = Vec::new();
    for line in t.lines() {
        if line.trim().is_empty() { continue; }
        let (body, cond) = match line.find(" if acc ") {
            Some(i) => (&line[..i], Some(&line[i + 8..])),
            None => (line, None),
        };
        let (cop, y) = match cond {
            Some(c) => { let c = c.trim(); (c.as_bytes()[0], c[1..].trim().parse::<i64>().unwrap()) }
            None => (0, 0),
        };
        let rhs = body.split('=').nth(1).unwrap().trim();
        let (kind, x) = if let Some(rest) = rhs.strip_prefix("acc +") { (b'+', rest.trim().parse::<i64>().unwrap()) }
                        else { (b'-', rhs.split(" - ").next().unwrap().trim().parse::<i64>().unwrap()) };
        prog.push(Ins { kind, x, cop, y });
    }
    prog
}

fn part1(prog: &[Ins]) -> i64 {
    let mut acc: i64 = 2026;
    for i in prog {
        if i.cop == b'<' && !(acc < i.y) { continue; }
        if i.cop == b'>' && !(acc > i.y) { continue; }
        acc = if i.kind == b'+' { acc + i.x } else { i.x - acc };
    }
    acc
}

fn norm(mut v: Vec<(i64, i64)>) -> Vec<(i64, i64)> {
    v.retain(|p| p.0 <= p.1);
    v.sort_unstable();
    let mut out: Vec<(i64, i64)> = Vec::with_capacity(v.len());
    for (lo, hi) in v {
        if let Some(last) = out.last_mut() {
            if lo <= last.1 + 1 { if hi > last.1 { last.1 = hi; } continue; }
        }
        out.push((lo, hi));
    }
    out
}

fn part2(prog: &[Ins]) -> i64 {
    let mut s: Vec<(i64, i64)> = vec![(2026, 2026)];
    for i in prog.iter().rev() {
        let mut next: Vec<(i64, i64)> = Vec::with_capacity(2 * s.len());
        let (tlo, thi, slo, shi) = if i.cop == b'<' { (NEG, i.y - 1, i.y, POS) } else { (i.y + 1, POS, NEG, i.y) };
        for &(a, b) in &s {
            let (mut pa, mut pb) = if i.kind == b'+' { (a - i.x, b - i.x) } else { (i.x - b, i.x - a) };
            if i.cop != 0 { pa = pa.max(tlo); pb = pb.min(thi); }
            next.push((pa, pb));
        }
        if i.cop != 0 {
            for &(a, b) in &s { next.push((a.max(slo), b.min(shi))); }
        }
        s = norm(next);
    }
    let mut tot = 0i64;
    for (a, b) in s {
        if a <= NEG || b >= POS { panic!("preimage infinie"); }
        tot += b - a + 1;
    }
    tot
}

fn solve(t: &str) -> (i64, i64) { let p = parse(t); (part1(&p), part2(&p)) }

fn main() {
    let path = env::args().nth(1).unwrap_or_else(|| "input.txt".to_string());
    let text = fs::read_to_string(&path).expect("lecture");
    let (p1, p2) = solve(&text);
    if let Ok(b) = env::var("AOC_BENCH") {
        let nums: Vec<usize> = b.split(',').map(|v| v.trim().parse().unwrap()).collect();
        let (warm, n) = (nums[0], nums[1]);
        for _ in 0..warm { assert_eq!(solve(&text), (p1, p2)); }
        let mut ts = Vec::new();
        for _ in 0..n {
            let t0 = Instant::now();
            let r = solve(&text);
            ts.push(t0.elapsed().as_nanos() as u64);
            assert_eq!(r, (p1, p2));
        }
        ts.sort_unstable();
        let med = if n % 2 == 1 { ts[n / 2] } else { (ts[n / 2 - 1] + ts[n / 2]) / 2 };
        let mean = ts.iter().sum::<u64>() / n as u64;
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}", med, ts[0], ts[n - 1], mean, n, warm);
    }
    println!("{}\n{}", p1, p2);
}
