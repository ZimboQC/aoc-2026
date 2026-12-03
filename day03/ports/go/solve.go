// AoC 2026 jour 3 — Foggy Forest, en Go.
// Paires d'arbres (p, q) avec v = q − p = (a, b), a > 0, b ≥ 0 : vecteur d'arête canonique.
// Coins p, q, q + rot(v), p + rot(v), rot(a, b) = (−b, a). Partie 1 : b = 0 ; partie 2 : tous.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"time"
)

func solve(data []byte) (int64, int64) {
	h, w, cur := 0, 0, 0
	for _, ch := range data {
		if ch == '\n' {
			if cur > 0 {
				if cur > w {
					w = cur
				}
				h++
			}
			cur = 0
		} else if ch != '\r' {
			cur++
		}
	}
	if cur > 0 {
		if cur > w {
			w = cur
		}
		h++
	}
	grid := make([]bool, h*w)
	tr := make([]int, 0, 2048)
	tc := make([]int, 0, 2048)
	r, c := 0, 0
	for _, ch := range data {
		switch ch {
		case '\n':
			if c > 0 {
				r++
			}
			c = 0
			continue
		case '\r':
			continue
		case '#':
			grid[r*w+c] = true
			tr = append(tr, r)
			tc = append(tc, c)
		}
		c++
	}
	tree := func(r, c int) bool { return r >= 0 && r < h && c >= 0 && c < w && grid[r*w+c] }
	var p1, p2 int64
	for x := range tr {
		pr, pc := tr[x], tc[x]
		for y := x + 1; y < len(tr); y++ {
			a, b := tr[y]-pr, tc[y]-pc
			if a <= 0 || b < 0 {
				continue
			}
			if tree(tr[y]-b, tc[y]+a) && tree(pr-b, pc+a) {
				p2++
				if b == 0 {
					p1++
				}
			}
		}
	}
	return p1, p2
}

func envInt(k string, def int) int {
	if v, err := strconv.Atoi(os.Getenv(k)); err == nil {
		return v
	}
	return def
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
		t0 := time.Now()
		p1, p2 = solve(data)
		times[i] = time.Since(t0).Nanoseconds()
		if p1 != f1 || p2 != f2 {
			panic("réponse instable")
		}
	}
	sort.Slice(times, func(i, j int) bool { return times[i] < times[j] })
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
		panic(err)
	}
	if os.Getenv("AOC_BENCH") != "" {
		bench(data)
		return
	}
	p1, p2 := solve(data)
	fmt.Printf("%d\n%d\n", p1, p2)
}
