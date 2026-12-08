// Jour 8 — Word Pass, port Go (même algorithme que best.py : remontée de la position vers le seed).
// Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
package main

import (
	"fmt"
	"math"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const offset int64 = 100_000_000_000_000

func isqrt(x int64) int64 {
	r := int64(math.Sqrt(float64(x)))
	for r*r > x {
		r--
	}
	for (r+1)*(r+1) <= x {
		r++
	}
	return r
}

func letter(seed string, p int64) byte {
	l0 := int64(len(seed))
	for p >= l0 {
		q := p - l0
		k := (isqrt(8*q+1)-1)/2 + 1 // T(k-1) <= p < T(k)
		j := p - (l0 + (k-1)*k/2)
		p = 2*k - 2 - j
	}
	return seed[p]
}

func solve(text string) (string, string) {
	var v []string
	for _, l := range strings.Split(text, "\n") {
		if strings.TrimSpace(l) != "" {
			v = append(v, strings.TrimSpace(strings.SplitN(l, ":", 2)[1]))
		}
	}
	seed := v[0]
	st, _ := strconv.ParseInt(v[1], 10, 64)
	n, _ := strconv.ParseInt(v[2], 10, 64)
	pw := func(b int64) string {
		out := make([]byte, n)
		for i := int64(0); i < n; i++ {
			out[i] = letter(seed, b+i)
		}
		return string(out)
	}
	return pw(st - 1), pw(st - 1 + offset)
}

func env(k string, d int) int {
	if s := os.Getenv(k); s != "" {
		if v, err := strconv.Atoi(s); err == nil {
			return v
		}
	}
	return d
}

func main() {
	path := "input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	b, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	text := string(b)
	if os.Getenv("AOC_BENCH") != "" {
		wu, n := env("AOC_BENCH_WARMUP", 20), env("AOC_BENCH_N", 100)
		a0, b0 := solve(text)
		for i := 0; i < wu; i++ {
			a0, b0 = solve(text)
		}
		ts := make([]int64, n)
		var sum int64
		for i := 0; i < n; i++ {
			t0 := time.Now()
			a, bb := solve(text)
			ts[i] = time.Since(t0).Nanoseconds()
			sum += ts[i]
			if a != a0 || bb != b0 {
				fmt.Fprintln(os.Stderr, "réponse instable")
				os.Exit(1)
			}
		}
		sort.Slice(ts, func(i, j int) bool { return ts[i] < ts[j] })
		fmt.Printf("%s\n%s\n", a0, b0)
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n",
			ts[n/2], ts[0], ts[n-1], sum/int64(n), n, wu)
	} else {
		a, bb := solve(text)
		fmt.Printf("%s\n%s\n", a, bb)
	}
}
