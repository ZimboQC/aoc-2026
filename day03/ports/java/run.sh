#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e
d=$(dirname "$0")
mkdir -p /tmp/aoc03_java
javac -d /tmp/aoc03_java "$d/Solve.java"
java -cp /tmp/aoc03_java Solve "${1:-$d/../../input.txt}"
