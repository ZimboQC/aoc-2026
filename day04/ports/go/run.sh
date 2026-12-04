#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc04_go solve.go) && /tmp/aoc04_go "${1:-$d/../../input.txt}"
