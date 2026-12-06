#!/bin/sh
# Compile avec GnuCOBOL dans /tmp (jetable) : ./run.sh ../../input.txt [ex]
set -e; d=$(dirname "$0")
cobc -x -O2 -free -o /tmp/aoc06_cobol "$d/solve.cob" && /tmp/aoc06_cobol "${1:-$d/../../input.txt}" $2
