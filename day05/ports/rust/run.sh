#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc05_rust "$d/solve.rs" && /tmp/aoc05_rust "${1:-$d/../../input.txt}"
