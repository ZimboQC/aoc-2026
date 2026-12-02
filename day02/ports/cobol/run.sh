#!/bin/sh
# Compile avec GnuCOBOL dans /tmp (jetable) : ./run.sh ../../input.txt
set -e; d=$(dirname "$0")
cobc -x -O2 -free -o /tmp/aoc02_cobol "$d/solve.cob" && /tmp/aoc02_cobol "${1:-$d/../../input.txt}"
