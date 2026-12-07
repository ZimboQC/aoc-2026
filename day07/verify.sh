#!/bin/bash
# Vérifie que chaque solution du jour 7 imprime les bonnes réponses sur l'input, sur l'exemple
# de l'énoncé (example.txt, non publié : SHOVEL = 10185,13797 ; pas de X → « ? ») et sur
# tests/mini.txt (fait maison : X n'y est fixé que par le système entier, la propagation y bloque).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'16535,17531\n13630,11827'
files=(input.txt tests/mini.txt); wants=("$IN" $'15,25\n23,25')
if [ -f example.txt ]; then files+=(example.txt); wants+=($'10185,13797\n?')
else echo "  (example.txt manque : l'exemple est ignoré)"; fi
ok=0; ko=0
check() { # nom, commande...
  local nom=$1; shift; local bad=0
  for k in "${!files[@]}"; do
    got=$("$@" "${files[$k]}" 2>/dev/null)
    if [ "$got" != "${wants[$k]}" ]; then bad=1; ko=$((ko+1))
      printf '  ✘ %-24s %s → %s\n' "$nom" "$(basename "${files[$k]}")" "$(echo $got)"
    else ok=$((ok+1)); fi
  done
  [ $bad -eq 0 ] && printf '  ✔ %-24s input + %d autre(s) fichier(s)\n' "$nom" $((${#files[@]}-1))
}
check "Python (best.py)" python3 best.py
# Les candidates de la nuit lisent input.txt dans le dossier courant et vérifient l'exemple
# elles-mêmes (assertion avant de lire l'input) : on les lance une fois, sur l'input seulement.
cand() { # nom, script, interpréteur
  local t got; t=$(mktemp -d); ln -s "$(realpath input.txt)" "$t/input.txt"
  got=$(cd "$t" && "$3" "$OLDPWD/$2" 1 2>/dev/null && "$3" "$OLDPWD/$2" 2 2>/dev/null); rm -rf "$t"
  if [ "$got" == "$IN" ]; then ok=$((ok+1)); printf '  ✔ %-24s input (exemple : assertion interne)\n' "$1"
  else ko=$((ko+1)); printf '  ✘ %-24s input → %s\n' "$1" "$(echo $got)"; fi
}
cand "Python (solve_a)" solve_a.py python3   # soumise P1 (solo) ; P2 corrigée après coup (propagation + numpy)
cand "Python (solve_b)" solve_b.py python3   # juge : élimination de Gauss exacte, soumise P2 (repli A/B)
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"  wrong-tool/run-sql.sh
check "awk"            awk -f wrong-tool/gauss.awk
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
