#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc08_go solve.go) && /tmp/aoc08_go "${1:-$d/../../input.txt}"
