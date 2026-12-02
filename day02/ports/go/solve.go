// AoC 2026 jour 2 — Fulminating Farmland, en Go.
// Une passe : partie 1 (distance modulo 6) + compteurs ; partie 2 : glouton par couleurs.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"time"
)

var col [256]int8

func init() {
	for i := range col {
		col[i] = -1
	}
	for i, c := range "roygbv" {
		col[c] = int8(i)
	}
}

func solve(data []byte) (int64, int64) {
	var cnt [6]int64
	pos, tot := 0, int64(0)
	for _, b := range data {
		t := int(col[b])
		if t < 0 {
			continue
		}
		tot += int64((t-pos+5)%6 + 1)
		pos = t
		cnt[t]++
	}
	p1 := tot
	pos, tot = 0, 0
	for {
		tot += 6 * cnt[pos]
		cnt[pos] = 0
		moved := false
		for d := 5; d >= 1; d-- {
			t := (pos + d) % 6
			if cnt[t] > 0 {
				tot += int64(d)
				cnt[t]--
				pos = t
				moved = true
				break
			}
		}
		if !moved {
			return p1, tot
		}
	}
}

func envInt(key string, def int) int {
	if s := os.Getenv(key); s != "" {
		if n, err := strconv.Atoi(s); err == nil {
			return n
		}
	}
	return def
}

func bench(data []byte) {
	warmup := envInt("AOC_BENCH_WARMUP", 5000)
	n := envInt("AOC_BENCH_N", 5000)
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
