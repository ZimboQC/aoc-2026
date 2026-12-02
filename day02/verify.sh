#!/bin/bash
# Vérifie que chaque solution du jour 2 imprime les bonnes réponses sur l'input
# et sur chacun des 8 programmes d'exemple de l'énoncé.
# example.txt (non publié) : un programme d'exemple par ligne, dans l'ordre de l'énoncé.
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'3341\n5497'
# Réponses attendues pour les 8 exemples (partie 1, partie 2).
# Celles données par l'énoncé : P1 16, 11, 30, 35 (exemples 1–4) ; P2 32, 33, 55, 103 (exemples 5–8).
# Les autres ont été calculées par les deux solutions de force brute (sol_b.py, sol2_b.py).
EX=(16,25 11,31 30,31 35,35 16,32 21,33 37,55 23,103)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
files=(input.txt); wants=("$IN")
if [ -f example.txt ]; then
  i=0
  while read -r p; do
    [ -n "$p" ] || continue
    echo "$p" > "$tmp/ex$((i+1)).txt"; files+=("$tmp/ex$((i+1)).txt"); wants+=("${EX[$i]/,/$'\n'}"); i=$((i+1))
  done < example.txt
  [ $i -eq ${#EX[@]} ] || { echo "example.txt : $i programmes au lieu de ${#EX[@]}"; exit 1; }
else echo "  (absent : example.txt, exemples ignorés)"; fi
ok=0; ko=0
check() { # nom, commande...
  local nom=$1; shift; local bad=0
  for k in "${!files[@]}"; do
    got=$("$@" "${files[$k]}" 2>/dev/null)
    if [ "$got" != "${wants[$k]}" ]; then bad=1; ko=$((ko+1))
      printf '  ✘ %-22s %s → %s\n' "$nom" "$(basename "${files[$k]}")" "$(echo $got)"
    else ok=$((ok+1)); fi
  done
  [ $bad -eq 0 ] && printf '  ✔ %-22s input + %d exemples\n' "$nom" $((${#files[@]}-1))
}
check "Python (best.py)"  python3 best.py
check "Python (sol_a.py)" python3 sol_a.py
p1() { python3 sol_b.py "$1"; python3 sol2_b.py "$1"; }   # deux candidates « force brute »
check "Python (sol_b+sol2_b)" p1
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"     wrong-tool/run-sql.sh
check "Pipeline Unix"     bash wrong-tool/pipeline.sh
check "awk"               awk -f wrong-tool/oneliner.awk
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
