// AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en Go.
// Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un chiffre chacun), [oct], [bksp],
// calculés en entier, chiffre par chiffre. Partie 1 : valeurs distinctes en ≤ 3 pressions
// (BFS par couches, sans plafond). Partie 2 : BFS sur 0..9999, un bouton qui dépasserait
// 9999 ne fait rien.
package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const (
	APP = iota
	MUL
	DIV
	REP
	OCT
	BKSP
)

type btn struct {
	kind int
	a, b int64
}

func parse(s string) []btn {
	var v []btn
	for _, tok := range strings.Split(s, "[")[1:] {
		t := strings.SplitN(tok, "]", 2)[0]
		switch {
		case t == "oct":
			v = append(v, btn{OCT, 0, 0})
		case t == "bksp":
			v = append(v, btn{BKSP, 0, 0})
		case t[0] == '*':
			a, _ := strconv.ParseInt(t[1:], 10, 64)
			v = append(v, btn{MUL, a, 0})
		case t[0] == '/':
			a, _ := strconv.ParseInt(t[1:], 10, 64)
			v = append(v, btn{DIV, a, 0})
		case strings.Contains(t, "->"):
			p := strings.Split(t, "->")
			if len(p[0]) != 1 || len(p[1]) != 1 {
				panic("remplacement à un chiffre seulement")
			}
			v = append(v, btn{REP, int64(p[0][0] - '0'), int64(p[1][0] - '0')})
		default:
			a, err := strconv.ParseInt(t, 10, 64)
			if err != nil {
				panic("bouton inattendu : " + t)
			}
			k := int64(1)
			for range t {
				k *= 10
			}
			v = append(v, btn{APP, a, k})
		}
	}
	return v
}

func press(v int64, b btn) int64 {
	var r, place int64 = 0, 1
	switch b.kind {
	case APP:
		if v == 0 {
			return b.a
		}
		return v*b.b + b.a
	case MUL:
		return v * b.a
	case DIV:
		return v / b.a
	case BKSP:
		return v / 10
	case OCT:
		for {
			r += (v % 8) * place
			place *= 10
			v /= 8
			if v == 0 {
				return r
			}
		}
	}
	for {
		d := v % 10
		if d == b.a {
			d = b.b
		}
		r += d * place
		place *= 10
		v /= 10
		if v == 0 {
			return r
		}
	}
}

func solve(s string) (int64, int64) {
	bt := parse(s)
	seen := []int64{0}
	lo := 0
	for k := 0; k < 3; k++ {
		hi := len(seen)
		for i := lo; i < hi; i++ {
			for _, b := range bt {
				w := press(seen[i], b)
				f := false
				for _, x := range seen {
					if x == w {
						f = true
						break
					}
				}
				if !f {
					seen = append(seen, w)
				}
			}
		}
		lo = hi
	}
	var p1, p2 int64
	for _, x := range seen {
		p1 += x
	}
	var vis [10000]bool
	q := make([]int64, 1, 10000)
	vis[0] = true
	for h := 0; h < len(q); h++ {
		v := q[h]
		p2 += v
		for _, b := range bt {
			w := press(v, b)
			if w <= 9999 && !vis[w] {
				vis[w] = true
				q = append(q, w)
			}
		}
	}
	return p1, p2
}

func envInt(k string, d int) int {
	if n, err := strconv.Atoi(os.Getenv(k)); err == nil {
		return n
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
		panic(err)
	}
	text := string(data)
	if os.Getenv("AOC_BENCH") != "" {
		warmup, n := envInt("AOC_BENCH_WARMUP", 50), envInt("AOC_BENCH_N", 200)
		var f1, f2 int64
		for i := 0; i < warmup; i++ {
			f1, f2 = solve(text)
		}
		times := make([]int64, n)
		for i := 0; i < n; i++ {
			t0 := time.Now()
			a, b := solve(text)
			times[i] = time.Since(t0).Nanoseconds()
			if a != f1 || b != f2 {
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
		return
	}
	a, b := solve(text)
	fmt.Printf("%d\n%d\n", a, b)
}
