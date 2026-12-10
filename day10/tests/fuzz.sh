#!/bin/bash
# Entrées aléatoires (tests/gen.py) : chaque port et l'awk doivent imprimer exactement ce que donne
# best.py (les deux parties) ; le SQL, la partie 1 (il ne fait pas la partie 2).
# Usage : tests/fuzz.sh [N]      (binaires compilés dans /tmp/aoc10_fuzz, jetables)
cd "$(dirname "$0")/.."; N=${1:-100}; B=/tmp/aoc10_fuzz; mkdir -p $B/java
gcc -O2 -o $B/c ports/c/solve.c -lm && rustc -C opt-level=3 -o $B/rust ports/rust/solve.rs \
 && (cd ports/go && go build -o $B/go solve.go) && javac -d $B/java ports/java/Solve.java \
 && nasm -f elf64 -o $B/asm.o ports/asm/solve.asm && ld -o $B/asm $B/asm.o \
 && cobc -x -O2 -free -o $B/cobol ports/cobol/solve.cob 2>/dev/null || { echo "compilation ratée"; exit 1; }
declare -A CMD=([c]="$B/c" [rust]="$B/rust" [go]="$B/go" [asm]="$B/asm" [cobol]="$B/cobol"
  [java]="java -cp $B/java Solve" [javascript]="node ports/javascript/solve.js"
  [awk]="awk -f wrong-tool/icy.awk")
ko=0; f=$B/in.txt
for ((s = 1; s <= N; s++)); do
  python3 tests/gen.py $s > $f; want=$(python3 best.py $f)
  for l in "${!CMD[@]}"; do
    got=$(${CMD[$l]} $f 2>/dev/null)
    [ "$got" == "$want" ] || { ko=$((ko+1)); echo "✘ $l graine $s : $(echo $got) ≠ $(echo $want)"; }
  done
  got=$(wrong-tool/run-sql.sh $f 2>/dev/null)
  [ "$got" == "$(head -1 <<<"$want")" ] || { ko=$((ko+1)); echo "✘ sql graine $s : $got"; }
done
echo "fuzz : $N entrées × $((${#CMD[@]}+1)) solutions, écarts : $ko"; [ $ko -eq 0 ]
