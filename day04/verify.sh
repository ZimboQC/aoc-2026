#!/bin/bash
# Vérifie que chaque solution du jour 4 imprime les bonnes réponses sur l'input
# et sur les deux exemples de l'énoncé.
# Fichiers non publiés : example.txt (liste de la partie 1) et example-p2.txt (document de la partie 2).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'8064\n1640'
# Réponses attendues (partie 1, partie 2) pour chaque exemple.
# Données par l'énoncé : P1 de example.txt = 16, P2 de example-p2.txt = 16.
# L'autre partie de chaque exemple (29 et 31) a été calculée par trois solutions indépendantes
# (classes de résidus sol_a.py, force brute sol_b.py, FFT sol2_b.py).
files=(input.txt); wants=("$IN"); manque=0
if [ -f example.txt ]; then files+=(example.txt); wants+=($'16\n29'); else manque=1; fi
if [ -f example-p2.txt ]; then files+=(example-p2.txt); wants+=($'31\n16'); else manque=1; fi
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
p_ab() { python3 sol_a.py "$1"; python3 sol2_a.py "$1"; }   # soumises cette nuit
check "Python (sol_a+sol2_a)" p_ab
p_bb() { python3 sol_b.py "$1"; python3 sol2_b.py "$1"; }   # les juges indépendants
check "Python (sol_b+sol2_b)" p_bb
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"  wrong-tool/run-sql.sh
check "awk"            awk -f wrong-tool/oneliner.awk
check "regex (perl)"   perl wrong-tool/period.pl
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
