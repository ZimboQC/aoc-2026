#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt [ex]
set -e; d=$(dirname "$0"); gcc -O2 -o /tmp/aoc06_c "$d/solve.c" && /tmp/aoc06_c "${1:-$d/../../input.txt}" $2
