#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc01_rust "$d/solve.rs" && /tmp/aoc01_rust "${1:-$d/../../input.txt}"
