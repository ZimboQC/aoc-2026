#!/bin/sh
# Assemble + lie dans /tmp (jetable), sans libc : ./run.sh ../../input.txt [ex]
set -e; d=$(dirname "$0")
nasm -f elf64 -o /tmp/aoc06_asm.o "$d/solve.asm" && ld -o /tmp/aoc06_asm /tmp/aoc06_asm.o
/tmp/aoc06_asm "${1:-$d/../../input.txt}" $2
