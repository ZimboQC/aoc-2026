#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc07_go solve.go) && /tmp/aoc07_go "${1:-$d/../../input.txt}"
