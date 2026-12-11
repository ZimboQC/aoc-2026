#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); gcc -O2 -o /tmp/aoc11_c "$d/solve.c" && /tmp/aoc11_c "${1:-$d/../../input.txt}"
