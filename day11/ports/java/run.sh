#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e
d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$d/../../input.txt"
mkdir -p /tmp/aoc11_java
javac -d /tmp/aoc11_java "$d/Solve.java"
java -cp /tmp/aoc11_java Solve "$f"
