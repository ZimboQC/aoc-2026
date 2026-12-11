#!/bin/sh
# Exécute : ./run.sh ../../input.txt
d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$d/../../input.txt"
node "$d/solve.js" "$f"
