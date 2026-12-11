#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$d/../../input.txt"
rustc -C opt-level=3 -o /tmp/aoc11_rust "$d/solve.rs" 2>/dev/null && /tmp/aoc11_rust "$f"
