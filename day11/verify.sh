#!/bin/bash
# Vérifie que chaque solution du jour 11 imprime les réponses acceptées sur l'input (20000939 / 181611556387898)
# et celles de l'exemple de l'énoncé (example_prog.txt, non publié : 3545 / 40), puis compare tous les ports,
# l'awk, best.py (pypy3) à best.py sur 60 programmes aléatoires (tests/gen.py).
# Usage : ./verify.sh
cd "$(dirname "$0")"
ok=0; ko=0
run() { # nom, commande...
  local nom=$1; shift
  local bad=0 got
  got=$("$@" input.txt 2>/dev/null | paste -sd' ')
  [ "$got" = "20000939 181611556387898" ] || { bad=1; echo "    input → $got"; }
  got=$("$@" example_prog.txt 2>/dev/null | paste -sd' ')
  [ "$got" = "3545 40" ] || { bad=1; echo "    exemple → $got"; }
  if [ $bad -eq 0 ]; then ok=$((ok+1)); printf '  ✔ %-24s input + exemple\n' "$nom"
  else ko=$((ko+1)); printf '  ✘ %-24s\n' "$nom"; fi
}
run "Python (best.py)" python3 best.py
run "Python (best.py, pypy3)" pypy3 best.py
for l in c rust go javascript asm cobol java; do run "$l" "ports/$l/run.sh"; done
run "awk" awk -f wrong-tool/warehouse.awk
# candidates de la nuit : lisent input.txt dans le dossier courant
t=$(mktemp -d); ln -s "$(realpath input.txt)" "$t/input.txt"
for s in solve_a solve_b; do
  got=""
  for L in 1 2; do got+="$(cd "$t" && python3 "$OLDPWD/$s.py" $L 2>/dev/null) "; done
  if [ "${got% }" = "20000939 181611556387898" ]; then ok=$((ok+1)); printf '  ✔ %-24s input, parties 1 et 2\n' "Python ($s)"
  else ko=$((ko+1)); printf '  ✘ %-24s input → %s\n' "Python ($s)" "$got"; fi
done
rm -rf "$t"
mkdir -p /tmp/aoc11_fuzz
diff=0; total=0
for l in c rust go javascript asm cobol java; do ports/$l/run.sh example_prog.txt >/dev/null 2>&1; done
for g in $(seq 1 60); do
  python3 tests/gen.py "$g" > /tmp/aoc11_fuzz/p.txt
  ref=$(python3 best.py /tmp/aoc11_fuzz/p.txt | paste -sd' ')
  for cmd in "pypy3 best.py" "ports/c/run.sh" "ports/rust/run.sh" "ports/go/run.sh" "ports/javascript/run.sh" "ports/asm/run.sh" "ports/cobol/run.sh" "java -cp /tmp/aoc11_java Solve" "awk -f wrong-tool/warehouse.awk"; do
    total=$((total+1))
    got=$($cmd /tmp/aoc11_fuzz/p.txt 2>/dev/null | paste -sd' ')
    if [ "$got" != "$ref" ]; then diff=$((diff+1)); echo "    écart $cmd graine $g : $got ≠ $ref"; fi
  done
done
echo "Fuzz : $total comparaisons, $diff écart(s)"
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ] && [ $diff -eq 0 ]
