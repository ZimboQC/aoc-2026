// Jour 10 — Icy Expanse, port Go (même algorithme que best.py, sans le dédoublonnage des robots).
// P1 : distances BFS robot → abris, affectation de coût minimal par masques.
// P2 : A* sur l'état joint (base mixte, uint64), h = max(distances seules, tables de paires exactes
//
//	quand |Ca|×|Cb| ≤ 1000), file par seaux de f (LIFO), table de hachage ouverte.
package main

import (
	"fmt"
	"math/bits"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const (
	pairMax = 1000
	hBits   = 20
	hCap    = 1 << hBits
	nB      = 16384
)

type robot struct {
	t     [4][]int
	cells []int
	goal  []bool
}

func bfs(r *robot, src []int) []int {
	d := make([]int, len(r.cells))
	for i := range d {
		d[i] = -1
	}
	q := make([]int, 0, len(r.cells))
	for _, s := range src {
		d[s] = 0
		q = append(q, s)
	}
	for k := 0; k < len(q); k++ {
		x := q[k]
		for dir := 0; dir < 4; dir++ {
			y := r.t[dir][x]
			if d[y] < 0 {
				d[y] = d[x] + 1
				q = append(q, y)
			}
		}
	}
	return d
}

var dr = [4]int{-1, 1, 0, 0}
var dc = [4]int{0, 0, -1, 1}

func build(g []byte, h, w int) []*robot {
	cmap := make([]int, h*w)
	for i := range cmap {
		cmap[i] = -1
	}
	var robs []*robot
	for p := 0; p < h*w; p++ {
		if g[p] != '@' {
			continue
		}
		cells := []int{p}
		cmap[p] = 0
		for k := 0; k < len(cells); k++ {
			pr, pc := cells[k]/w, cells[k]%w
			for d := 0; d < 4; d++ {
				qr, qc := pr+dr[d], pc+dc[d]
				if qr < 0 || qr >= h || qc < 0 || qc >= w {
					continue
				}
				q := qr*w + qc
				if g[q] != '#' && cmap[q] < 0 {
					cmap[q] = len(cells)
					cells = append(cells, q)
				}
			}
		}
		n := len(cells)
		r := &robot{cells: cells, goal: make([]bool, n)}
		for d := 0; d < 4; d++ {
			r.t[d] = make([]int, n)
		}
		for k := 0; k < n; k++ {
			pr, pc := cells[k]/w, cells[k]%w
			r.goal[k] = g[cells[k]] == 'S'
			for d := 0; d < 4; d++ {
				qr, qc := pr+dr[d], pc+dc[d]
				to := k
				if qr >= 0 && qr < h && qc >= 0 && qc < w && g[qr*w+qc] != '#' {
					to = cmap[qr*w+qc]
				}
				r.t[d][k] = to
			}
		}
		robs = append(robs, r)
	}
	return robs
}

func part1(g []byte, robs []*robot) int64 {
	sid := make([]int, len(g))
	ns := 0
	for p := range g {
		if g[p] == 'S' {
			sid[p] = ns
			ns++
		}
	}
	cost := make([][]int64, len(robs))
	for i, r := range robs {
		cost[i] = make([]int64, ns)
		for j := range cost[i] {
			cost[i][j] = -1
		}
		d := bfs(r, []int{0})
		for k := range r.cells {
			if r.goal[k] {
				cost[i][sid[r.cells[k]]] = int64(d[k])
			}
		}
	}
	const INF = int64(1) << 60
	dp := make([]int64, 1<<ns)
	for m := range dp {
		dp[m] = INF
	}
	dp[0] = 0
	best := INF
	for m := 0; m < 1<<ns; m++ {
		if dp[m] == INF {
			continue
		}
		i := bits.OnesCount(uint(m))
		if i == len(robs) {
			if dp[m] < best {
				best = dp[m]
			}
			continue
		}
		for j := 0; j < ns; j++ {
			if m>>j&1 == 0 && cost[i][j] >= 0 && dp[m]+cost[i][j] < dp[m|1<<j] {
				dp[m|1<<j] = dp[m] + cost[i][j]
			}
		}
	}
	return best
}

type search struct {
	hkey  []uint64
	hval  []int32
	head  []int32
	nst   []uint64
	ng    []int32
	nnext []int32
}

func slot(k uint64) int { return int((k * 0x9E3779B97F4A7C15) >> (64 - hBits)) }

func (s *search) get(k uint64) int32 {
	h := slot(k)
	k1 := k + 1
	for s.hkey[h] != 0 {
		if s.hkey[h] == k1 {
			return s.hval[h]
		}
		h = (h + 1) & (hCap - 1)
	}
	return 1 << 30
}

func (s *search) put(k uint64, v int32) {
	h := slot(k)
	k1 := k + 1
	for s.hkey[h] != 0 && s.hkey[h] != k1 {
		h = (h + 1) & (hCap - 1)
	}
	s.hkey[h] = k1
	s.hval[h] = v
}

func (s *search) push(f int, st uint64, g int32) {
	if f >= nB { // h infinie (impasse d'une abstraction de paire) : jamais le but, abandonné
		return
	}
	s.nst = append(s.nst, st)
	s.ng = append(s.ng, g)
	s.nnext = append(s.nnext, s.head[f])
	s.head[f] = int32(len(s.nst) - 1)
}

type pair struct {
	a, b int
	d    []int32
}

func part2(robs []*robot, se *search) int64 {
	n := len(robs)
	sz := make([]int, n)
	dsh := make([][]int, n)
	for i, r := range robs {
		sz[i] = len(r.cells)
		var src []int
		for k := range r.cells {
			if r.goal[k] {
				src = append(src, k)
			}
		}
		dsh[i] = bfs(r, src)
	}
	var pairs []pair
	for a := 0; a < n; a++ {
		for b := a + 1; b < n; b++ {
			na, nb := sz[a], sz[b]
			if na*nb > pairMax {
				continue
			}
			d := make([]int32, na*nb)
			for x := range d {
				if robs[a].goal[x/nb] && robs[b].goal[x%nb] {
					d[x] = 0
				} else {
					d[x] = 1 << 29
				}
			}
			for ch := true; ch; {
				ch = false
				for x := range d {
					if d[x] == 0 {
						continue
					}
					xa, xb := x/nb, x%nb
					m := int32(1 << 29)
					for dir := 0; dir < 4; dir++ {
						if v := d[robs[a].t[dir][xa]*nb+robs[b].t[dir][xb]]; v < m {
							m = v
						}
					}
					if m+1 < d[x] {
						d[x] = m + 1
						ch = true
					}
				}
			}
			pairs = append(pairs, pair{a, b, d})
		}
	}
	mult := make([]uint64, n)
	mult[0] = 1
	for i := 1; i < n; i++ {
		mult[i] = mult[i-1] * uint64(sz[i-1])
	}
	heur := func(pos []int) int32 {
		h := 0
		for i := 0; i < n; i++ {
			if v := dsh[i][pos[i]]; v > h {
				h = v
			}
		}
		hh := int32(h)
		for _, p := range pairs {
			if v := p.d[pos[p.a]*sz[p.b]+pos[p.b]]; v > hh {
				hh = v
			}
		}
		return hh
	}
	for i := range se.hkey {
		se.hkey[i] = 0
	}
	for i := range se.head {
		se.head[i] = -1
	}
	se.nst, se.ng, se.nnext = se.nst[:0], se.ng[:0], se.nnext[:0]
	pos := make([]int, n)
	np := make([]int, n)
	f := int(heur(pos))
	se.put(0, 0)
	se.push(f, 0, 0)
	for {
		if se.head[f] < 0 {
			f++
			if f >= nB {
				return -1
			}
			continue
		}
		nd := se.head[f]
		se.head[f] = se.nnext[nd]
		s, g := se.nst[nd], se.ng[nd]
		if se.get(s) != g {
			continue
		}
		if int(g) == f {
			return int64(g)
		}
		t := s
		for i := 0; i < n; i++ {
			pos[i] = int(t % uint64(sz[i]))
			t /= uint64(sz[i])
		}
		for dir := 0; dir < 4; dir++ {
			var ns uint64
			for i := 0; i < n; i++ {
				np[i] = robs[i].t[dir][pos[i]]
				ns += uint64(np[i]) * mult[i]
			}
			if g+1 < se.get(ns) {
				se.put(ns, g+1)
				se.push(int(g+1+heur(np)), ns, g+1)
			}
		}
	}
}

func solve(text string, se *search) (int64, int64) {
	a, b := int64(1), int64(1)
	for _, block := range strings.Split(text, "\n\n") {
		var lines []string
		for _, l := range strings.Split(block, "\n") {
			if l != "" {
				lines = append(lines, l)
			}
		}
		if len(lines) == 0 {
			continue
		}
		h, w := len(lines), 0
		for _, l := range lines {
			if len(l) > w {
				w = len(l)
			}
		}
		g := make([]byte, h*w)
		for i := range g {
			g[i] = '#'
		}
		for r, l := range lines {
			copy(g[r*w:], l)
		}
		robs := build(g, h, w)
		a *= part1(g, robs)
		b *= part2(robs, se)
	}
	return a, b
}

func envInt(k string, d int) int {
	if v, err := strconv.Atoi(os.Getenv(k)); err == nil {
		return v
	}
	return d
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
	text := string(data)
	se := &search{hkey: make([]uint64, hCap), hval: make([]int32, hCap), head: make([]int32, nB)}
	if os.Getenv("AOC_BENCH") != "" {
		wu, n := envInt("AOC_BENCH_WARMUP", 20), envInt("AOC_BENCH_N", 100)
		var r1, r2 int64
		for i := 0; i < wu; i++ {
			r1, r2 = solve(text, se)
		}
		ts := make([]int64, n)
		var sum int64
		for i := 0; i < n; i++ {
			t0 := time.Now()
			x1, x2 := solve(text, se)
			ts[i] = time.Since(t0).Nanoseconds()
			sum += ts[i]
			if x1 != r1 || x2 != r2 {
				fmt.Fprintln(os.Stderr, "réponse instable")
				os.Exit(1)
			}
		}
		sort.Slice(ts, func(i, j int) bool { return ts[i] < ts[j] })
		fmt.Printf("%d\n%d\n", r1, r2)
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n", ts[n/2], ts[0], ts[n-1], sum/int64(n), n, wu)
	} else {
		r1, r2 := solve(text, se)
		fmt.Printf("%d\n%d\n", r1, r2)
	}
}
