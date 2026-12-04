// AoC 2026 jour 4 — Perilous Pier, en Go.
// Plus petit p tel que chaque colonne r (positions r, r+p, …) n'a qu'une couleur connue.
// Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"time"
)

func period(s []byte) int64 {
	n := len(s)
next:
	for p := 1; p <= n; p++ {
		for r := 0; r < p; r++ {
			var c0 byte
			for i := r; i < n; i += p {
				ch := s[i]
				if ch == '?' {
					continue
				}
				if c0 == 0 {
					c0 = ch
				} else if ch != c0 {
					continue next
				}
			}
		}
		return int64(p)
	}
	return 0
}

func solve(data []byte) (int64, int64) {
	all := make([]byte, 0, len(data))
	var p1 int64
	start := 0
	for i := 0; i <= len(data); i++ {
		if i == len(data) || data[i] == '\n' || data[i] == '\r' || data[i] == ' ' {
			if len(all) > start {
				p1 += period(all[start:])
			}
			start = len(all)
		} else {
			all = append(all, data[i])
		}
	}
	return p1, period(all)
}

func envInt(k string, d int) int {
	if v, err := strconv.Atoi(os.Getenv(k)); err == nil {
		return v
	}
	return d
}

func bench(data []byte) {
	warmup := envInt("AOC_BENCH_WARMUP", 50)
	n := envInt("AOC_BENCH_N", 200)
	var p1, p2 int64
	for i := 0; i < warmup; i++ {
		p1, p2 = solve(data)
	}
	f1, f2 := p1, p2
	times := make([]int64, n)
	for i := 0; i < n; i++ {
		t := time.Now()
		p1, p2 = solve(data)
		times[i] = time.Since(t).Nanoseconds()
		if p1 != f1 || p2 != f2 {
			fmt.Fprintln(os.Stderr, "réponse instable")
			os.Exit(1)
		}
	}
	sort.Slice(times, func(a, b int) bool { return times[a] < times[b] })
	var sum int64
	for _, t := range times {
		sum += t
	}
	fmt.Printf("%d\n%d\n", f1, f2)
	fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n",
		times[n/2], times[0], times[n-1], sum/int64(n), n, warmup)
}

func main() {
	path := "input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	data, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if os.Getenv("AOC_BENCH") != "" {
		bench(data)
		return
	}
	p1, p2 := solve(data)
	fmt.Printf("%d\n%d\n", p1, p2)
}
