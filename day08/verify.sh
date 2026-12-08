#!/bin/bash
# Vérifie que chaque solution du jour 8 imprime les bonnes réponses sur l'input, sur l'exemple de
# l'énoncé (example.txt, non publié : dceacbed / edebcaac) et sur tests/mini.txt (fait maison :
# seed « xy », les 40 premières lettres, contrôlées par simulation directe).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'fhdfgshdrwgshqhd\nfrwhsgfdqfrwgsdh'
files=(input.txt tests/mini.txt); wants=("$IN" $'xyxxyyxxxyyxxxxyyyyxxxyxxyyxxxxxxxyyxxyy\nxxyyxxxxyyxyyxxyyxxxxxxxyyxxyyxxxxyyxyxx')
if [ -f example.txt ]; then files+=(example.txt); wants+=($'dceacbed\nedebcaac')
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
cand() { # nom, script, interpréteur, parties
  local t got want; t=$(mktemp -d); ln -s "$(realpath input.txt)" "$t/input.txt"; got=""
  for L in $4; do got+=$(cd "$t" && "$3" "$OLDPWD/$2" $L 2>/dev/null)$'\n'; done; rm -rf "$t"
  want=$(for L in $4; do sed -n "${L}p" <<<"$IN"; done)
  if [ "${got%$'\n'}" == "$want" ]; then ok=$((ok+1)); printf '  ✔ %-24s input, partie(s) %s (exemple : assertion interne)\n' "$1" "$4"
  else ko=$((ko+1)); printf '  ✘ %-24s input → %s\n' "$1" "$(echo $got)"; fi
}
cand "Python (solve_a)" solve_a.py python3 "1 2"   # P1 soumise (solo) ; P2 : isqrt
cand "Python (solve_b)" solve_b.py python3 "2"     # P2 seulement (recherche binaire), course A/B
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"  wrong-tool/run-sql.sh
check "awk"            awk -f wrong-tool/descent.awk
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
