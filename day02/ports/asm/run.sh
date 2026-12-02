#!/bin/sh
# Assemble + lie dans /tmp (jetable), sans libc : ./run.sh ../../input.txt
set -e; d=$(dirname "$0")
nasm -f elf64 -o /tmp/aoc02_asm.o "$d/solve.asm" && ld -o /tmp/aoc02_asm /tmp/aoc02_asm.o
/tmp/aoc02_asm "${1:-$d/../../input.txt}"
