#!/bin/bash
# Vérifie que chaque solution du jour 3 imprime les bonnes réponses sur l'input
# et sur chacune des 18 petites cartes d'exemple de l'énoncé.
# Fichiers non publiés : example0.txt … example9.txt (les 10 cartes de la partie 1, dans l'ordre)
# et example-p2-0.txt … example-p2-7.txt (les 8 cartes de la partie 2, dans l'ordre).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'275\n906'
# Réponses attendues (partie 1, partie 2) pour chaque carte.
# Données par l'énoncé : P1 pour example0–9 (1,1,1,1,2,2,2,2,5,30) ; P2 pour example-p2-0–7 (1,1,1,1,6,6,5,196).
# L'autre partie de chaque carte a été calculée par trois solutions indépendantes
# (force brute sol_b.py, paires sol2_a.py, diagonales sol2_b.py) et une énumération naïve.
EX1=(1,1 1,1 1,1 1,5 2,2 2,2 2,4 2,3 5,6 30,50)
EX2=(1,1 0,1 0,1 0,1 5,6 0,6 1,5 91,196)
files=(input.txt); wants=("$IN"); manque=0
for i in "${!EX1[@]}"; do
  if [ -f "example$i.txt" ]; then files+=("example$i.txt"); wants+=("${EX1[$i]/,/$'\n'}"); else manque=1; fi
done
for i in "${!EX2[@]}"; do
  if [ -f "example-p2-$i.txt" ]; then files+=("example-p2-$i.txt"); wants+=("${EX2[$i]/,/$'\n'}"); else manque=1; fi
done
[ $manque -eq 1 ] && echo "  (des fichiers example*.txt manquent : ces exemples sont ignorés)"
ok=0; ko=0
check() { # nom, commande...
  local nom=$1; shift; local bad=0
  for k in "${!files[@]}"; do
    got=$("$@" "${files[$k]}" 2>/dev/null)
    if [ "$got" != "${wants[$k]}" ]; then bad=1; ko=$((ko+1))
      printf '  ✘ %-24s %s → %s\n' "$nom" "$(basename "${files[$k]}")" "$(echo $got)"
    else ok=$((ok+1)); fi
  done
  [ $bad -eq 0 ] && printf '  ✔ %-24s input + %d exemples\n' "$nom" $((${#files[@]}-1))
}
check "Python (best.py)" python3 best.py
p_ab() { python3 sol_a.py "$1" | head -1; python3 sol2_a.py "$1"; }   # soumises cette nuit
check "Python (sol_a+sol2_a)" p_ab
p_bb() { python3 sol_b.py "$1"; python3 sol2_b.py "$1"; }             # les juges indépendants
check "Python (sol_b+sol2_b)" p_bb
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)" wrong-tool/run-sql.sh
check "awk"           awk -f wrong-tool/oneliner.awk
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
