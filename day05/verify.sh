#!/bin/bash
# Vérifie que chaque solution du jour 5 imprime les bonnes réponses sur l'input
# et sur l'exemple de l'énoncé (example.txt, non publié : la ligne de boutons de l'énoncé).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'24395\n41656435'
# Exemple : 4268 (partie 1) et 35332647 (partie 2), les deux donnés par l'énoncé.
files=(input.txt); wants=("$IN")
if [ -f example.txt ]; then files+=(example.txt); wants+=($'4268\n35332647')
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
  [ $bad -eq 0 ] && printf '  ✔ %-24s input + %d exemple(s)\n' "$nom" $((${#files[@]}-1))
}
check "Python (best.py)" python3 best.py
# Les candidates de la nuit lisent input.txt dans le dossier courant : on les lance dans un
# dossier temporaire où input.txt pointe vers le fichier voulu.
cand() { # script, fichier
  local t; t=$(mktemp -d); ln -s "$(realpath "$2")" "$t/input.txt"
  (cd "$t" && "${@:3}" "$OLDPWD/$1" 1 && "${@:3}" "$OLDPWD/$1" 2); rm -rf "$t"
}
p_a() { cand solve_a.py "$1" python3; }   # soumise cette nuit (gagnante des deux courses)
check "Python (solve_a)" p_a
PYB=$(command -v pypy3 || echo python3)
p_b() { cand solve_b.py "$1" "$PYB"; }    # le juge indépendant (pypy3)
check "PyPy (solve_b)" p_b
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"  wrong-tool/run-sql.sh
check "awk"            awk -f wrong-tool/oneliner.awk
check "jq"             jq -Rnr -f wrong-tool/micro.jq
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
