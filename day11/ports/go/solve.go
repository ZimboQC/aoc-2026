// Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
// Partie 2 : remontée du programme, ensemble des entrées possibles = union d'intervalles fermés triés.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const neg = -(1 << 60)
const pos = 1 << 60

type ins struct {
	kind byte
	x    int64
	cop  byte
	y    int64
}
type iv struct{ lo, hi int64 }

func parse(t string) []ins {
	var prog []ins
	for _, line := range strings.Split(t, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		var in ins
		if i := strings.Index(line, " if acc "); i >= 0 {
			c := strings.Fields(line[i+8:])
			in.cop = c[0][0]
			in.y, _ = strconv.ParseInt(c[1], 10, 64)
			line = line[:i]
		}
		rhs := strings.TrimSpace(strings.SplitN(line, "=", 2)[1])
		if strings.HasPrefix(rhs, "acc +") {
			in.kind = '+'
			in.x, _ = strconv.ParseInt(strings.TrimSpace(rhs[5:]), 10, 64)
		} else {
			in.kind = '-'
			f := strings.Fields(rhs)
			in.x, _ = strconv.ParseInt(f[0], 10, 64)
		}
		prog = append(prog, in)
	}
	return prog
}

func part1(prog []ins) int64 {
	acc := int64(2026)
	for _, in := range prog {
		if in.cop == '<' && !(acc < in.y) {
			continue
		}
		if in.cop == '>' && !(acc > in.y) {
			continue
		}
		if in.kind == '+' {
			acc += in.x
		} else {
			acc = in.x - acc
		}
	}
	return acc
}

func norm(v []iv) []iv {
	w := v[:0]
	for _, p := range v {
		if p.lo <= p.hi {
			w = append(w, p)
		}
	}
	sort.Slice(w, func(i, j int) bool { return w[i].lo < w[j].lo })
	out := make([]iv, 0, len(w))
	for _, p := range w {
		if n := len(out); n > 0 && p.lo <= out[n-1].hi+1 {
			if p.hi > out[n-1].hi {
				out[n-1].hi = p.hi
			}
		} else {
			out = append(out, p)
		}
	}
	return out
}

func min64(a, b int64) int64 { if a < b { return a }; return b }
func max64(a, b int64) int64 { if a > b { return a }; return b }

func part2(prog []ins) int64 {
	s := []iv{{2026, 2026}}
	for i := len(prog) - 1; i >= 0; i-- {
		in := prog[i]
		var tlo, thi, slo, shi int64
		if in.cop == '<' {
			tlo, thi, slo, shi = neg, in.y-1, in.y, pos
		} else {
			tlo, thi, slo, shi = in.y+1, pos, neg, in.y
		}
		next := make([]iv, 0, 2*len(s))
		for _, p := range s {
			var pa, pb int64
			if in.kind == '+' {
				pa, pb = p.lo-in.x, p.hi-in.x
			} else {
				pa, pb = in.x-p.hi, in.x-p.lo
			}
			if in.cop != 0 {
				pa, pb = max64(pa, tlo), min64(pb, thi)
			}
			next = append(next, iv{pa, pb})
		}
		if in.cop != 0 {
			for _, p := range s {
				next = append(next, iv{max64(p.lo, slo), min64(p.hi, shi)})
			}
		}
		s = norm(next)
	}
	var tot int64
	for _, p := range s {
		if p.lo <= neg || p.hi >= pos {
			panic("preimage infinie")
		}
		tot += p.hi - p.lo + 1
	}
	return tot
}

func solve(t string) (int64, int64) { p := parse(t); return part1(p), part2(p) }

func main() {
	path := "input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	data, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	text := string(data)
	p1, p2 := solve(text)
	if b := os.Getenv("AOC_BENCH"); b != "" {
		var warm, n int
		fmt.Sscanf(b, "%d,%d", &warm, &n)
		for i := 0; i < warm; i++ {
			a, c := solve(text)
			if a != p1 || c != p2 {
				panic("instable")
			}
		}
		ts := make([]int64, n)
		var sum int64
		for i := 0; i < n; i++ {
			t0 := time.Now()
			a, c := solve(text)
			ts[i] = time.Since(t0).Nanoseconds()
			if a != p1 || c != p2 {
				panic("instable")
			}
			sum += ts[i]
		}
		sort.Slice(ts, func(i, j int) bool { return ts[i] < ts[j] })
		med := ts[n/2]
		if n%2 == 0 {
			med = (ts[n/2-1] + ts[n/2]) / 2
		}
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n", med, ts[0], ts[n-1], sum/int64(n), n, warm)
	}
	fmt.Printf("%d\n%d\n", p1, p2)
}
