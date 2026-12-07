#!/bin/bash
# Compare best.py, le juge solve_b (élimination complète, « ? » si indéterminé) et les commandes
# données en arguments sur N fichiers aléatoires ; une valeur déterminée doit être la vraie.
# Usage : tests/fuzz.sh N "cmd1" "cmd2" ...   (chaque cmd reçoit le chemin du fichier)
cd "$(dirname "$0")/.."; N=$1; shift; bad=0; det=0
for s in $(seq 1 $N); do
  f=/tmp/aoc07_fuzz_$s.txt; truth=$(python3 tests/gen.py $s $f)
  ref=$(python3 best.py $f | paste -sd' ')
  judge=$(python3 -c "
import sys; sys.argv=['x','2']; sys.path[:0]=['.','../tools']; import solve_b as B
t=B.lines(open('$f').read()); o=[]
for g in ('SHOVEL','X'):
  try: o.append(f'{B.solve(t,0,g)},{B.solve(t,1,g)}')
  except Exception: o.append('?')
print(*o)")
  [ "$ref" != "$judge" ] && { echo "seed $s : best=$ref juge=$judge"; bad=1; }
  read t1 t2 <<<"$truth"; read r1 r2 <<<"$ref"
  [ "$r1" != "?" ] && [ "$r1" != "$t1" ] && { echo "seed $s : SHOVEL faux"; bad=1; }
  [ "$r2" != "?" ] && [ "$r2" != "$t2" ] && { echo "seed $s : X faux"; bad=1; }
  [ "$r2" != "?" ] && det=$((det+1))
  for c in "$@"; do got=$($c $f 2>/dev/null | paste -sd' '); [ "$got" != "$ref" ] && { echo "seed $s : $c → $got (attendu $ref)"; bad=1; }; done
  rm -f $f
done
echo "fuzz : $N fichiers, X déterminé dans $det, écarts : $bad"; exit $bad
