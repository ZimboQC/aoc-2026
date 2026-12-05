#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc05_go solve.go) && /tmp/aoc05_go "${1:-$d/../../input.txt}"
