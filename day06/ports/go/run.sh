#!/bin/sh
set -e; d=$(dirname "$0"); (cd "$d" && go build -o /tmp/aoc06_go solve.go) && /tmp/aoc06_go "${1:-$d/../../input.txt}" $2
