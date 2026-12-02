#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc02_go solve.go) && /tmp/aoc02_go "${1:-$d/../../input.txt}"
