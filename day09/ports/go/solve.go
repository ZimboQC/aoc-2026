// Jour 9 — Peaceful Parlor, port Go de best.py (même algorithme que ../c/solve.c).
// Arêtes : 2p = p–(p+1), 2p+1 = p–(p+C). st : -1 inconnue, 0 coupée, 1 posée.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

var costm = [16]int64{0, 0, 0, 11, 0, 2, 5, 0, 0, 13, 3, 0, 7, 0, 0, 0}

type S struct {
	c, n, ncell, non int
	grid             []byte
	inc, fin, q, tr  []int
	ftr              [][2]int
	st               []int8
	lp               bool
}

func newS(text string) *S {
	var lines []string
	for _, l := range strings.Split(text, "\n") {
		l = strings.TrimRight(l, "\r")
		if l != "" {
			lines = append(lines, l)
		}
	}
	r, c := len(lines), 0
	for _, l := range lines {
		if len(l) > c {
			c = len(l)
		}
	}
	n := r * c
	s := &S{c: c, n: n, grid: make([]byte, n), inc: make([]int, 4*n), fin: make([]int, n), st: make([]int8, 2*n)}
	for i := range s.grid {
		s.grid[i] = '#'
	}
	for i, l := range lines {
		copy(s.grid[i*c:], l)
	}
	for p := 0; p < n; p++ {
		rr, cc := p/c, p%c
		s.inc[4*p], s.inc[4*p+1], s.inc[4*p+2], s.inc[4*p+3] = -1, -1, -1, -1
		if rr > 0 {
			s.inc[4*p] = 2*(p-c) + 1
		}
		if cc < c-1 {
			s.inc[4*p+1] = 2 * p
		}
		if rr < r-1 {
			s.inc[4*p+2] = 2*p + 1
		}
		if cc > 0 {
			s.inc[4*p+3] = 2 * (p - 1)
		}
		if s.grid[p] != '#' {
			s.ncell++
		}
	}
	return s
}

func (s *S) setv(e int, v int8) { s.st[e] = v; s.q = append(s.q, e); s.tr = append(s.tr, e) }

func (s *S) cell(p int) bool {
	on, un := 0, 0
	for k := 0; k < 4; k++ {
		if x := s.inc[4*p+k]; x >= 0 {
			if s.st[x] == 1 {
				on++
			} else if s.st[x] < 0 {
				un++
			}
		}
	}
	if on > 2 || on+un < 2 {
		return false
	}
	if un > 0 && (on == 2 || on+un == 2) {
		v := int8(1)
		if on == 2 {
			v = 0
		}
		for k := 0; k < 4; k++ {
			if x := s.inc[4*p+k]; x >= 0 && s.st[x] < 0 {
				s.setv(x, v)
			}
		}
	}
	return true
}

func (s *S) setfin(i, v int) { s.ftr = append(s.ftr, [2]int{i, s.fin[i]}); s.fin[i] = v }

func (s *S) propagate() bool {
	c := s.c
	for len(s.q) > 0 {
		e := s.q[len(s.q)-1]
		s.q = s.q[:len(s.q)-1]
		a := e >> 1
		b := a + 1
		if e&1 == 1 {
			b = a + c
		}
		if s.lp && s.st[e] == 1 {
			s.non++
			ea, eb := s.fin[a], s.fin[b]
			if ea == b {
				if s.non != s.ncell {
					s.q = s.q[:0]
					return false
				}
			} else {
				s.setfin(ea, eb)
				s.setfin(eb, ea)
				if s.non < s.ncell-1 {
					d, f := eb-ea, -1
					switch d {
					case 1:
						f = 2 * ea
					case -1:
						f = 2 * eb
					case c:
						f = 2*ea + 1
					case -c:
						f = 2*eb + 1
					}
					if f >= 0 && s.st[f] < 0 {
						s.setv(f, 0)
					}
				}
			}
		}
		if (s.grid[a] != '#' && !s.cell(a)) || (s.grid[b] != '#' && !s.cell(b)) {
			s.q = s.q[:0]
			return false
		}
	}
	return true
}

func (s *S) init() bool {
	s.q, s.tr, s.ftr, s.non = s.q[:0], s.tr[:0], s.ftr[:0], 0
	for e := range s.st {
		s.st[e] = 0
	}
	for p := 0; p < s.n; p++ {
		s.fin[p] = p
		for k := 0; k < 4; k++ {
			if x := s.inc[4*p+k]; x >= 0 {
				s.st[x] = -1
			}
		}
	}
	for p := 0; p < s.n; p++ {
		if s.grid[p] == '#' {
			for k := 0; k < 4; k++ {
				if x := s.inc[4*p+k]; x >= 0 {
					s.st[x] = 0
				}
			}
		}
	}
	shape := map[byte]int{'|': 5, '-': 10, 'F': 6, '7': 12, 'L': 3, 'J': 9}
	for p := 0; p < s.n; p++ {
		m := shape[s.grid[p]]
		if m == 0 {
			continue
		}
		for k := 0; k < 4; k++ {
			e, w := s.inc[4*p+k], int8((m>>k)&1)
			if e < 0 {
				if w == 1 {
					return false
				}
			} else if s.st[e] < 0 {
				s.st[e] = w
			} else if s.st[e] != w {
				return false
			}
		}
	}
	for p := 0; p < s.n; p++ {
		for k := 1; k <= 2; k++ {
			if e := s.inc[4*p+k]; e >= 0 && s.st[e] >= 0 {
				s.q = append(s.q, e)
			}
		}
	}
	for p := 0; p < s.n; p++ {
		if s.grid[p] != '#' && !s.cell(p) {
			return false
		}
	}
	return true
}

func (s *S) score(knownOnly bool) int64 {
	var t int64
	for p := 0; p < s.n; p++ {
		if s.grid[p] == '#' {
			continue
		}
		m := 0
		for k := 0; k < 4; k++ {
			if x := s.inc[4*p+k]; x >= 0 && s.st[x] == 1 {
				m |= 1 << k
			}
		}
		if costm[m] != 0 {
			t += costm[m] * int64(1+p/s.c+1000*(p%s.c))
		} else if !knownOnly {
			return -1
		}
	}
	return t
}

func (s *S) part1() int64 {
	s.lp = false
	if !s.init() || !s.propagate() {
		return -1
	}
	return s.score(true)
}

type dec struct{ e, v, tm, fm, non int }

func (s *S) part2() int64 {
	s.lp = true
	if !s.init() {
		return -1
	}
	ok, scan := s.propagate(), 0
	var ds []dec
	for {
		if ok {
			for scan < 2*s.n && s.st[scan] >= 0 {
				scan++
			}
			if scan == 2*s.n {
				return s.score(false)
			}
			ds = append(ds, dec{scan, 1, len(s.tr), len(s.ftr), s.non})
			s.setv(scan, 1)
			ok = s.propagate()
		} else {
			for len(ds) > 0 && ds[len(ds)-1].v == 0 {
				ds = ds[:len(ds)-1]
			}
			if len(ds) == 0 {
				return -1
			}
			d := &ds[len(ds)-1]
			d.v = 0
			for len(s.tr) > d.tm {
				s.st[s.tr[len(s.tr)-1]] = -1
				s.tr = s.tr[:len(s.tr)-1]
			}
			for len(s.ftr) > d.fm {
				f := s.ftr[len(s.ftr)-1]
				s.fin[f[0]] = f[1]
				s.ftr = s.ftr[:len(s.ftr)-1]
			}
			s.non, s.q, scan = d.non, s.q[:0], d.e
			s.setv(d.e, 0)
			ok = s.propagate()
		}
	}
}

func solve(text string) [2]int64 { s := newS(text); return [2]int64{s.part1(), s.part2()} }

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
	if os.Getenv("AOC_BENCH") != "" {
		wu, n := envInt("AOC_BENCH_WARMUP", 20), envInt("AOC_BENCH_N", 100)
		var first [2]int64
		for i := 0; i < wu; i++ {
			first = solve(text)
		}
		ts := make([]int64, n)
		var sum int64
		for i := 0; i < n; i++ {
			t0 := time.Now()
			r := solve(text)
			ts[i] = time.Since(t0).Nanoseconds()
			sum += ts[i]
			if r != first {
				fmt.Fprintln(os.Stderr, "réponse instable")
				os.Exit(1)
			}
		}
		sort.Slice(ts, func(i, j int) bool { return ts[i] < ts[j] })
		fmt.Printf("%d\n%d\n", first[0], first[1])
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n", ts[n/2], ts[0], ts[n-1], sum/int64(n), n, wu)
	} else {
		r := solve(text)
		fmt.Printf("%d\n%d\n", r[0], r[1])
	}
}
