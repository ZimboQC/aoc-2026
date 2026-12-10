#!/bin/bash
# Vérifie que chaque solution du jour 10 imprime les bonnes réponses sur l'input (57388498944 / 1097652175,
# acceptées par le site), sur l'exemple de l'énoncé (example.txt, non publié : 48384 / 11424) et sur
# tests/mini.txt (entrée aléatoire de tests/gen.py, graine 7 : 70 / 55, contrôlée par force brute).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'57388498944\n1097652175'
files=(input.txt tests/mini.txt); wants=("$IN" $'70\n55')
if [ -f example.txt ]; then files+=(example.txt); wants+=($'48384\n11424'); else echo "  (example.txt manque : ignoré)"; fi
ok=0; ko=0
check() { # nom, nb de lignes à comparer (1 ou 2), commande...
  local nom=$1 nl=$2; shift 2; local bad=0
  for k in "${!files[@]}"; do
    got=$("$@" "${files[$k]}" 2>/dev/null | head -n "$nl"); want=$(head -n "$nl" <<<"${wants[$k]}")
    if [ "$got" != "$want" ]; then bad=1; ko=$((ko+1))
      printf '  ✘ %-24s %s → %s\n' "$nom" "$(basename "${files[$k]}")" "$(echo $got)"
    else ok=$((ok+1)); fi
  done
  [ $bad -eq 0 ] && printf '  ✔ %-24s input + %d autre(s) fichier(s)%s\n' "$nom" $((${#files[@]}-1)) "$([ "$nl" = 1 ] && echo ', partie 1')"
}
check "Python (best.py)" 2 python3 best.py
# Les candidates de la nuit lisent input.txt dans le dossier courant et vérifient l'exemple
# elles-mêmes (assertion avant de lire l'input) : on les lance une fois, sur l'input seulement.
cand() { # nom, script, interpréteur, parties
  local t got want; t=$(mktemp -d); ln -s "$(realpath input.txt)" "$t/input.txt"; got=""
  for L in $4; do got+=$(cd "$t" && "$3" "$OLDPWD/$2" $L 2>/dev/null)$'\n'; done; rm -rf "$t"
  want=$(for L in $4; do sed -n "${L}p" <<<"$IN"; done)
  if [ "${got%$'\n'}" == "$want" ]; then ok=$((ok+1)); printf '  ✔ %-24s input, partie(s) %s (exemple : assertion interne)\n' "$1" "$4"
  else ko=$((ko+1)); printf '  ✘ %-24s input → %s\n' "$1" "$(echo $got)"; fi
}
cand "Python (solve_a)" solve_a.py python3 "1 2"   # P1 BFS + masques (soumise) ; P2 A* motifs à 3 robots (soumise)
cand "Python (solve_b)" solve_b.py python3 "1 2"   # P1 hongrois scipy (parse réparé) ; P2 A* motifs à 2 robots (soumise)
for l in c rust go javascript asm cobol java; do check "$l" 2 "ports/$l/run.sh"; done
check "awk"            2 awk -f wrong-tool/icy.awk
check "SQL (sqlite3)"  1 wrong-tool/run-sql.sh
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
