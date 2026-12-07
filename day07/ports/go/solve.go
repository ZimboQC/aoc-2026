// Jour 7 — Lava Flows, port Go (même algorithme que best.py, arithmétique modulo p = 999 999 937).
// Union-find pondéré pour « at » / « from », Gauss–Jordan modulo p sur les « between ».
// Usage : solve input.txt   (AOC_BENCH=1 : chronomètre le calcul seul, fichier en mémoire)
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const P = int64(999999937)

func md(v int64) int64 { v %= P; if v < 0 { v += P }; return v }
func pw(a, e int64) int64 {
	r := int64(1); a %= P
	for e > 0 { if e&1 == 1 { r = r * a % P }; a = a * a % P; e >>= 1 }
	return r
}
func num(s string) int64 { v, err := strconv.ParseInt(strings.TrimPrefix(s, "+"), 10, 64); if err != nil { panic(err) }; return v }

type uf struct{ par []int; ox, oy []int64 }

func (u *uf) find(v int) (int, int64, int64) {
	var x, y int64
	for u.par[v] != v { x += u.ox[v]; y += u.oy[v]; v = u.par[v] }
	return v, x, y
}
func (u *uf) unite(a, b int, dx, dy int64) {
	ra, ax, ay := u.find(a); rb, bx, by := u.find(b)
	if ra == rb { if ax-bx != dx || ay-by != dy { panic("contradiction") }; return }
	kx, ky := dx+bx-ax, dy+by-ay
	if ra == 0 { ra, rb, kx, ky = rb, ra, -kx, -ky }
	u.par[ra], u.ox[ra], u.oy[ra] = rb, kx, ky
}

func solve(text string) [2]string {
	ids := map[string]int{}
	u := &uf{par: []int{0}, ox: []int64{0}, oy: []int64{0}}
	get := func(s string) int {
		if i, ok := ids[s]; ok { return i }
		i := len(u.par); u.par = append(u.par, i); u.ox = append(u.ox, 0); u.oy = append(u.oy, 0); ids[s] = i; return i
	}
	var bts [][3]int
	for _, line := range strings.Split(text, "\n") {
		line = strings.TrimSpace(line); if line == "" { continue }
		k := strings.Index(line, " is "); n := get(line[:k]); rest := line[k+4:]
		if strings.HasPrefix(rest, "at ") {
			xy := strings.Split(rest[3:], ","); u.unite(n, 0, num(xy[0]), num(xy[1]))
		} else if strings.HasPrefix(rest, "between ") {
			ab := strings.Split(rest[8:], " and "); a := get(ab[0]); b := get(ab[1]); bts = append(bts, [3]int{n, a, b})
		} else {
			ds := strings.Split(rest, " from "); xy := strings.Split(ds[0], ","); s := get(ds[1]); u.unite(n, s, num(xy[0]), num(xy[1]))
		}
	}
	col := make([]int, len(u.par)); for i := range col { col[i] = -1 }
	ncol := 0
	type fr struct{ r int; x, y int64 }
	fb := make([][3]fr, len(bts))
	for i, t := range bts { for j := 0; j < 3; j++ { r, x, y := u.find(t[j]); fb[i][j] = fr{r, x, y}; if r != 0 && col[r] < 0 { col[r] = ncol; ncol++ } } }
	w := ncol + 2; nb := len(bts); m := make([]int64, nb*w)
	cf := [3]int64{2, -1, -1}
	for i, f := range fb {
		var cx, cy int64
		for j := 0; j < 3; j++ { cx -= cf[j] * f[j].x; cy -= cf[j] * f[j].y; if f[j].r != 0 { c := col[f[j].r]; m[i*w+c] = md(m[i*w+c] + cf[j]) } }
		m[i*w+ncol] = md(cx); m[i*w+ncol+1] = md(cy)
	}
	pivrow := make([]int, ncol); for i := range pivrow { pivrow[i] = -1 }
	pr := 0
	for c := 0; c < ncol && pr < nb; c++ {
		sel := -1
		for r := pr; r < nb; r++ { if m[r*w+c] != 0 { sel = r; break } }
		if sel < 0 { continue }
		if sel != pr { for k := 0; k < w; k++ { m[sel*w+k], m[pr*w+k] = m[pr*w+k], m[sel*w+k] } }
		b := m[pr*w : pr*w+w]; inv := pw(b[c], P-2)
		for k := c; k < w; k++ { b[k] = b[k] * inv % P }
		for r := 0; r < nb; r++ {
			if r == pr { continue }
			q := m[r*w : r*w+w]; f := q[c]; if f == 0 { continue }
			for k := c; k < w; k++ { if b[k] != 0 { q[k] = (q[k] + (P-f)*b[k]) % P } }
		}
		pivrow[c] = pr; pr++
	}
	for r := pr; r < nb; r++ { if m[r*w+ncol] != 0 || m[r*w+ncol+1] != 0 { panic("contradiction") } }
	sg := func(v int64) int64 { if v > P/2 { return v - P }; return v }
	out := [2]string{"?", "?"}
	for t, name := range []string{"SHOVEL", "X"} {
		id, ok := ids[name]; if !ok { continue }
		q, fx, fy := u.find(id); var vx, vy int64
		if q != 0 {
			c := col[q]; if c < 0 || pivrow[c] < 0 { continue }
			row := m[pivrow[c]*w : pivrow[c]*w+w]; good := true
			for k := 0; k < ncol; k++ { if k != c && row[k] != 0 { good = false; break } }
			if !good { continue }
			vx, vy = sg(row[ncol]), sg(row[ncol+1])
		}
		out[t] = fmt.Sprintf("%d,%d", vx+fx, vy+fy)
	}
	return out
}

func envInt(k string, d int) int { if v, err := strconv.Atoi(os.Getenv(k)); err == nil { return v }; return d }

func main() {
	path := "input.txt"; if len(os.Args) > 1 { path = os.Args[1] }
	data, err := os.ReadFile(path); if err != nil { panic(err) }
	text := string(data)
	if os.Getenv("AOC_BENCH") != "" {
		wu, n := envInt("AOC_BENCH_WARMUP", 20), envInt("AOC_BENCH_N", 100)
		first := solve(text); for i := 1; i < wu; i++ { first = solve(text) }
		ts := make([]int64, n); var sum int64
		for i := 0; i < n; i++ { t0 := time.Now(); r := solve(text); ts[i] = time.Since(t0).Nanoseconds(); sum += ts[i]; if r != first { panic("réponse instable") } }
		sort.Slice(ts, func(a, b int) bool { return ts[a] < ts[b] })
		fmt.Printf("%s\n%s\n", first[0], first[1])
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n", ts[n/2], ts[0], ts[n-1], sum/int64(n), n, wu)
	} else { r := solve(text); fmt.Printf("%s\n%s\n", r[0], r[1]) }
}
