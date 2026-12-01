// AoC 2026 jour 1 — Dusty Shed, en Go. Tableau indexé par ID.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"time"
)

const maxID = 100000

var cnt [maxID]uint32
var hi int // plus grand ID vu

func pick3(most bool) int64 {
	used := []int{-1, -1, -1}
	var prod int64 = 1
	for k := 0; k < 3; k++ {
		best := -1
		for id := 0; id <= hi; id++ {
			if cnt[id] == 0 || id == used[0] || id == used[1] {
				continue
			}
			if best < 0 || (most && cnt[id] > cnt[best]) || (!most && cnt[id] < cnt[best]) {
				best = id
			}
		}
		used[k] = best
		prod *= int64(best)
	}
	return prod
}


var span = maxID

func solveFrom(data []byte) (int64, int64) {
	for i := 0; i < span; i++ {
		cnt[i] = 0
	}
	hi = 0
	v, in := 0, false
	for _, ch := range data {
		if ch >= '0' && ch <= '9' {
			v = v*10 + int(ch-'0')
			in = true
		} else if in {
			cnt[v]++
			if v > hi {
				hi = v
			}
			v, in = 0, false
		}
	}
	if in {
		cnt[v]++
		if v > hi {
			hi = v
		}
	}
	span = hi + 1
	return pick3(true), pick3(false)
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
		p1, p2 = solveFrom(data)
	}
	first1, first2 := p1, p2
	times := make([]int64, n)
	for i := 0; i < n; i++ {
		t0 := time.Now()
		p1, p2 = solveFrom(data)
		times[i] = time.Since(t0).Nanoseconds()
		if p1 != first1 || p2 != first2 {
			panic("réponse instable")
		}
	}
	sort.Slice(times, func(i, j int) bool { return times[i] < times[j] })
	var sum int64
	for _, t := range times {
		sum += t
	}
	fmt.Printf("%d\n%d\n", first1, first2)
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
	v, in := 0, false
	for _, ch := range data {
		if ch >= '0' && ch <= '9' {
			v = v*10 + int(ch-'0')
			in = true
		} else if in {
			cnt[v]++
			if v > hi {
				hi = v
			}
			v, in = 0, false
		}
	}
	if in {
		cnt[v]++
		if v > hi {
			hi = v
		}
	}
	fmt.Printf("%d\n%d\n", pick3(true), pick3(false))
}
