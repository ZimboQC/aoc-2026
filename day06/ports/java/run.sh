#!/bin/sh
# Compile dans /tmp (jetable) puis exécute : ./run.sh ../../input.txt [ex]
set -e
d=$(dirname "$0")
mkdir -p /tmp/aoc06_java
javac -d /tmp/aoc06_java "$d/Solve.java"
java -cp /tmp/aoc06_java Solve "${1:-$d/../../input.txt}" $2
