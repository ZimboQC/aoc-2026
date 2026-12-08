#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc08_rust "$d/solve.rs" && /tmp/aoc08_rust "${1:-$d/../../input.txt}"
