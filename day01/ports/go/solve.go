// AoC 2026 jour 1 — Dusty Shed, en Go. Tableau indexé par ID.
package main

import (
	"fmt"
	"os"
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

func main() {
	path := "input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	data, err := os.ReadFile(path)
	if err != nil {
		panic(err)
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
