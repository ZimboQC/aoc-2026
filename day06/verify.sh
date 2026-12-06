#!/bin/bash
# Vérifie que chaque solution du jour 6 imprime les bonnes réponses sur l'input
# et sur l'exemple de l'énoncé (example.txt, non publié : les 7 lignes de l'exemple).
# Pour l'exemple, un 2e argument « ex » donne les cibles de l'exemple pour la partie 2.
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'1072\n31,38'
# Exemple : 6 (partie 1) et 12,22 (partie 2), les deux donnés par l'énoncé.
files=(input.txt); wants=("$IN"); extra=("")
if [ -f example.txt ]; then files+=(example.txt); wants+=($'6\n12,22'); extra+=(ex)
else echo "  (example.txt manque : l'exemple est ignoré)"; fi
ok=0; ko=0
check() { # nom, commande...
  local nom=$1; shift; local bad=0
  for k in "${!files[@]}"; do
    got=$("$@" "${files[$k]}" ${extra[$k]} 2>/dev/null)
    if [ "$got" != "${wants[$k]}" ]; then bad=1; ko=$((ko+1))
      printf '  ✘ %-24s %s → %s\n' "$nom" "$(basename "${files[$k]}")" "$(echo $got)"
    else ok=$((ok+1)); fi
  done
  [ $bad -eq 0 ] && printf '  ✔ %-24s input + %d exemple(s)\n' "$nom" $((${#files[@]}-1))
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
cand "Python (solve_a)" solve_a.py python3                         # soumise cette nuit (mode solo)
cand "PyPy (solve_b)"   solve_b.py "$(command -v pypy3 || echo python3)"   # juge indépendant (phase B)
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"  wrong-tool/run-sql.sh
awk_() { if [ -n "$2" ]; then awk -v ex=1 -f wrong-tool/unfold.awk "$1"; else awk -f wrong-tool/unfold.awk "$1"; fi; }
check "awk"            awk_
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
