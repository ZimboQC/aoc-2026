#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc10_go solve.go) && /tmp/aoc10_go "${1:-$d/../../input.txt}"
