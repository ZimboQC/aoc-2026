#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc03_go solve.go) && /tmp/aoc03_go "${1:-$d/../../input.txt}"
