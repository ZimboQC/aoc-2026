#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$d/../../input.txt"
cobc -x -O2 -free -o /tmp/aoc11_cobol "$d/solve.cob" && /tmp/aoc11_cobol "$f"
