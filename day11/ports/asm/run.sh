#!/bin/sh
# Assemble + lie dans /tmp (jetable), sans libc : ./run.sh ../../input.txt
set -e; d=$(dirname "$0"); f=$1; [ -n "$f" ] || f="$d/../../input.txt"
nasm -f elf64 -o /tmp/aoc11_asm.o "$d/solve.asm" && ld -o /tmp/aoc11_asm /tmp/aoc11_asm.o
/tmp/aoc11_asm "$f"
