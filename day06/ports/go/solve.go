// Jour 6 — Obscured Airfield, en Go (port de best.py).
// Usage : solve FICHIER [ex]   (2e argument = paramètres de l'exemple pour la partie 2)
// Grille dépliée une fois depuis un coin, centre = (k/2, k/2), puis 8 orientations.
// AOC_BENCH=1 : calcul seul (lecture des lignes comprise), réchauffé, médiane sur stderr.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"time"
)

var mats = [8][4]int{{1, 0, 0, 1}, {0, -1, 1, 0}, {-1, 0, 0, -1}, {0, 1, -1, 0},
	{1, 0, 0, -1}, {-1, 0, 0, 1}, {0, 1, 1, 0}, {0, -1, -1, 0}}

func die(m string) { fmt.Fprintln(os.Stderr, m); os.Exit(1) }

func solve(s []byte, ex bool) (int, string) {
	var edges [][2]int
	maxid := 0
	i, n := 0, len(s)
	num := func() int {
		v := 0
		for i < n && s[i] >= '0' && s[i] <= '9' {
			v = v*10 + int(s[i]-'0')
			i++
		}
		return v
	}
	for i < n {
		for i < n && (s[i] < '0' || s[i] > '9') {
			i++
		}
		if i >= n {
			break
		}
		a := num()
		if i >= n || s[i] != '-' {
			die("tiret attendu")
		}
		i++
		for {
			b := num()
			edges = append(edges, [2]int{a, b})
			if a > maxid {
				maxid = a
			}
			if b > maxid {
				maxid = b
			}
			if i < n && s[i] == ',' {
				i++
				continue
			}
			break
		}
	}
	m := maxid + 1
	adj := make([][4]int, m)
	deg := make([]int, m)
	present := make([]bool, m)
	nodes := 0
	for _, e := range edges {
		a, b := e[0], e[1]
		for _, u := range [2]int{a, b} {
			if !present[u] {
				present[u] = true
				nodes++
			}
		}
		dup := false
		for t := 0; t < deg[a]; t++ {
			if adj[a][t] == b {
				dup = true
			}
		}
		if dup {
			continue
		}
		if deg[a] == 4 || deg[b] == 4 {
			die("degré > 4")
		}
		adj[a][deg[a]] = b
		deg[a]++
		adj[b][deg[b]] = a
		deg[b]++
	}
	k := 0
	for (k+1)*(k+1) <= nodes {
		k++
	}
	if k*k != nodes || k < 2 {
		die("pas un carré")
	}
	c := -1
	for u := 0; u < m; u++ {
		if present[u] && deg[u] == 2 {
			c = u
			break
		}
	}
	if c < 0 {
		die("pas de coin")
	}
	grid := make([]int, k*k)
	grid[0], grid[1] = c, adj[c][0]
	for j := 2; j < k; j++ {
		prev, cur, nx, cnt := grid[j-2], grid[j-1], -1, 0
		for t := 0; t < deg[cur]; t++ {
			if v := adj[cur][t]; v != prev && deg[v] < 4 {
				nx = v
				cnt++
			}
		}
		if cnt != 1 {
			die("bord ambigu")
		}
		grid[j] = nx
	}
	for r := 1; r < k; r++ {
		for j := 0; j < k; j++ {
			up := grid[(r-1)*k+j]
			b1, b2, b3 := -1, -1, -1
			if j > 0 {
				b1 = grid[(r-1)*k+j-1]
			}
			if j+1 < k {
				b2 = grid[(r-1)*k+j+1]
			}
			if r >= 2 {
				b3 = grid[(r-2)*k+j]
			}
			nx, cnt := -1, 0
			for t := 0; t < deg[up]; t++ {
				if v := adj[up][t]; v != b1 && v != b2 && v != b3 {
					nx = v
					cnt++
				}
			}
			if cnt != 1 {
				die("case ambiguë")
			}
			grid[r*k+j] = nx
		}
	}
	if k%2 == 0 {
		die("côté pair")
	}
	p1 := grid[(k/2)*k+k/2]
	px := make([]int, m)
	py := make([]int, m)
	for r := 0; r < k; r++ {
		for j := 0; j < k; j++ {
			px[grid[r*k+j]], py[grid[r*k+j]] = j, r
		}
	}
	T := [3][2]int{{47, 30}, {29, 59}, {56, 35}}
	target := 2026
	if ex {
		T = [3][2]int{{11, 20}, {10, 22}, {12, 20}}
		target = 7
	}
	if target >= m || !present[target] || !present[1] || !present[2] || !present[3] {
		die("lumière manquante")
	}
	found, ox, oy := false, 0, 0
	for _, M := range mats {
		a, b, cc, d := M[0], M[1], M[2], M[3]
		tx := T[0][0] - (a*px[1] + b*py[1])
		ty := T[0][1] - (cc*px[1] + d*py[1])
		ok := true
		for i := 2; i <= 3; i++ {
			if a*px[i]+b*py[i]+tx != T[i-1][0] || cc*px[i]+d*py[i]+ty != T[i-1][1] {
				ok = false
			}
		}
		if ok {
			x, y := a*px[target]+b*py[target]+tx, cc*px[target]+d*py[target]+ty
			if found && (x != ox || y != oy) {
				die("orientation non unique")
			}
			found, ox, oy = true, x, y
		}
	}
	if !found {
		die("aucune orientation")
	}
	return p1, strconv.Itoa(ox) + "," + strconv.Itoa(oy)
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
	ex := len(os.Args) > 2
	s, err := os.ReadFile(path)
	if err != nil {
		die(err.Error())
	}
	if os.Getenv("AOC_BENCH") != "" {
		warm, N := envInt("AOC_BENCH_WARMUP", 200), envInt("AOC_BENCH_N", 500)
		var f1 int
		var f2 string
		for i := 0; i < warm; i++ {
			f1, f2 = solve(s, ex)
		}
		ts := make([]int64, N)
		var sum int64
		for i := 0; i < N; i++ {
			t0 := time.Now()
			a, b := solve(s, ex)
			ts[i] = time.Since(t0).Nanoseconds()
			sum += ts[i]
			if a != f1 || b != f2 {
				die("réponse instable")
			}
		}
		sort.Slice(ts, func(a, b int) bool { return ts[a] < ts[b] })
		fmt.Printf("%d\n%s\n", f1, f2)
		fmt.Fprintf(os.Stderr, "BENCH median_ns=%d min_ns=%d max_ns=%d mean_ns=%d n=%d warmup=%d\n",
			ts[N/2], ts[0], ts[N-1], sum/int64(N), N, warm)
		return
	}
	a, b := solve(s, ex)
	fmt.Printf("%d\n%s\n", a, b)
}
