#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc01_go solve.go) && /tmp/aoc01_go "${1:-$d/../../input.txt}"
