#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc09_rust "$d/solve.rs" && /tmp/aoc09_rust "${1:-$d/../../input.txt}"
