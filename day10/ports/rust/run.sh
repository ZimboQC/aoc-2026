#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc10_rust "$d/solve.rs" && /tmp/aoc10_rust "${1:-$d/../../input.txt}"
