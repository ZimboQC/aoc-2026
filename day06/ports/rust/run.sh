#!/bin/sh
set -e; d=$(dirname "$0"); rustc -C opt-level=3 -o /tmp/aoc06_rust "$d/solve.rs" && /tmp/aoc06_rust "${1:-$d/../../input.txt}" $2
