#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt
set -e
d=$(dirname "$0")
mkdir -p /tmp/aoc02_java
javac -d /tmp/aoc02_java "$d/Solve.java"
java -cp /tmp/aoc02_java Solve "${1:-$d/../../input.txt}"
