#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$PWD/input.txt"; f=$(realpath "$f")
cd "$d"; GOCACHE=/tmp/aoc11_gocache go build -o /tmp/aoc11_go solve.go && /tmp/aoc11_go "$f"
