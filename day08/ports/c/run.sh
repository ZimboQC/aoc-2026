#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); gcc -O2 -o /tmp/aoc08_c "$d/solve.c" -lm && /tmp/aoc08_c "${1:-$d/../../input.txt}"
