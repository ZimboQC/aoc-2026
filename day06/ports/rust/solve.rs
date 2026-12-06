// Jour 6 — Obscured Airfield, en Rust (port de best.py).
// Usage : solve FICHIER [ex]   (2e argument = paramètres de l'exemple pour la partie 2)
// Grille dépliée une fois depuis un coin, centre = (k/2, k/2), puis 8 orientations.
// AOC_BENCH=1 : calcul seul (lecture des lignes comprise), réchauffé, médiane sur stderr.
use std::time::Instant;

const MATS: [[i64; 4]; 8] = [[1,0,0,1],[0,-1,1,0],[-1,0,0,-1],[0,1,-1,0],
                             [1,0,0,-1],[-1,0,0,1],[0,1,1,0],[0,-1,-1,0]];

fn solve(text: &str, ex: bool) -> (usize, String) {
    // lecture : liste d'arêtes, puis tableaux de voisins (au plus 4)
    let mut edges: Vec<(usize, usize)> = Vec::new();
    let mut maxid = 0usize;
    for line in text.split_ascii_whitespace() {
        let (a, rest) = line.split_once('-').expect("tiret");
        let a: usize = a.parse().unwrap();
        maxid = maxid.max(a);
        for b in rest.split(',') {
            let b: usize = b.parse().unwrap();
            maxid = maxid.max(b);
            edges.push((a, b));
        }
    }
    let m = maxid + 1;
    let mut adj = vec![[0usize; 4]; m];
    let mut deg = vec![0u8; m];
    let mut present = vec![false; m];
    let mut nodes = 0usize;
    for &(a, b) in &edges {
        for u in [a, b] { if !present[u] { present[u] = true; nodes += 1; } }
        if adj[a][..deg[a] as usize].contains(&b) { continue; }
        assert!(deg[a] < 4 && deg[b] < 4, "degré > 4");
        adj[a][deg[a] as usize] = b; deg[a] += 1;
        adj[b][deg[b] as usize] = a; deg[b] += 1;
    }
    let mut k = 0usize; while (k + 1) * (k + 1) <= nodes { k += 1; }
    assert!(k * k == nodes && k >= 2, "pas un carré");
    let c = (0..m).find(|&u| present[u] && deg[u] == 2).expect("coin");
    let mut grid = vec![0usize; k * k];
    grid[0] = c; grid[1] = adj[c][0];
    for j in 2..k {
        let (prev, cur) = (grid[j - 2], grid[j - 1]);
        let mut it = adj[cur][..deg[cur] as usize].iter().filter(|&&v| v != prev && deg[v] < 4);
        let nx = *it.next().expect("bord");
        assert!(it.next().is_none(), "bord ambigu");
        grid[j] = nx;
    }
    for r in 1..k {
        for j in 0..k {
            let up = grid[(r - 1) * k + j];
            let b1 = if j > 0 { grid[(r - 1) * k + j - 1] } else { usize::MAX };
            let b2 = if j + 1 < k { grid[(r - 1) * k + j + 1] } else { usize::MAX };
            let b3 = if r >= 2 { grid[(r - 2) * k + j] } else { usize::MAX };
            let mut it = adj[up][..deg[up] as usize].iter().filter(|&&v| v != b1 && v != b2 && v != b3);
            let nx = *it.next().expect("case");
            assert!(it.next().is_none(), "case ambiguë");
            grid[r * k + j] = nx;
        }
    }
    assert!(k % 2 == 1, "côté pair");
    let p1 = grid[(k / 2) * k + k / 2];
    let mut px = vec![0i64; m];
    let mut py = vec![0i64; m];
    for r in 0..k { for j in 0..k { px[grid[r * k + j]] = j as i64; py[grid[r * k + j]] = r as i64; } }
    let (t, target): ([(i64, i64); 3], usize) = if ex { ([(11, 20), (10, 22), (12, 20)], 7) }
                                                 else { ([(47, 30), (29, 59), (56, 35)], 2026) };
    assert!(target < m && present[target] && present[1] && present[2] && present[3], "lumière manquante");
    let mut sol: Option<(i64, i64)> = None;
    for &[a, b, cc, d] in &MATS {
        let tx = t[0].0 - (a * px[1] + b * py[1]);
        let ty = t[0].1 - (cc * px[1] + d * py[1]);
        if (2..=3).all(|i| a * px[i] + b * py[i] + tx == t[i - 1].0 && cc * px[i] + d * py[i] + ty == t[i - 1].1) {
            let p = (a * px[target] + b * py[target] + tx, cc * px[target] + d * py[target] + ty);
            assert!(sol.is_none() || sol == Some(p), "orientation non unique");
            sol = Some(p);
        }
    }
    let (x, y) = sol.expect("aucune orientation");
    (p1, format!("{},{}", x, y))
}

fn env_usize(k: &str, d: usize) -> usize {
    std::env::var(k).ok().and_then(|v| v.parse().ok()).unwrap_or(d)
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let path = args.get(1).cloned().unwrap_or_else(|| "input.txt".into());
    let ex = args.len() > 2;
    let text = std::fs::read_to_string(path).expect("lecture");
    if std::env::var_os("AOC_BENCH").is_some() {
        let warmup = env_usize("AOC_BENCH_WARMUP", 200); let n = env_usize("AOC_BENCH_N", 500);
        let mut first = (0, String::new());
        for _ in 0..warmup { first = solve(std::hint::black_box(&text), ex); }
        let mut times: Vec<u128> = Vec::with_capacity(n);
        for _ in 0..n {
            let t0 = Instant::now();
            let r = solve(std::hint::black_box(&text), ex);
            times.push(t0.elapsed().as_nanos());
            if r != first { panic!("réponse instable"); }
        }
        times.sort();
        let sum: u128 = times.iter().sum();
        println!("{}\n{}", first.0, first.1);
        eprintln!("BENCH median_ns={} min_ns={} max_ns={} mean_ns={} n={} warmup={}",
            times[n / 2], times[0], times[n - 1], sum / n as u128, n, warmup);
    } else {
        let (a, b) = solve(&text, ex);
        println!("{}\n{}", a, b);
    }
}
