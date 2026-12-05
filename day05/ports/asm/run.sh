#!/bin/sh
# Assemble + lie dans /tmp (jetable), sans libc : ./run.sh ../../input.txt
set -e; d=$(dirname "$0")
nasm -f elf64 -o /tmp/aoc05_asm.o "$d/solve.asm" && ld -o /tmp/aoc05_asm /tmp/aoc05_asm.o
/tmp/aoc05_asm "${1:-$d/../../input.txt}"
