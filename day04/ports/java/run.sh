#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e
d=$(dirname "$0")
mkdir -p /tmp/aoc04_java
javac -d /tmp/aoc04_java "$d/Solve.java"
java -cp /tmp/aoc04_java Solve "${1:-$d/../../input.txt}"
