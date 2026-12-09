#!/bin/bash
# Vérifie que chaque solution du jour 9 imprime les bonnes réponses sur l'input, sur les exemples de
# l'énoncé (example*.txt, non publiés : 290521 / 662985, 1853455 / 2663193, 50104 / 50104) et sur
# tests/mini.txt (plan aléatoire de tests/gen.py, graine 2 : 222262 / 425395, contrôlé par z3 et milp).
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
IN=$'7976009703\n8752893467'
files=(input.txt tests/mini.txt); wants=("$IN" $'222262\n425395')
for e in "example.txt:290521:662985" "example2.txt:1853455:2663193" "example3.txt:50104:50104"; do
  IFS=: read -r f a b <<<"$e"
  if [ -f "$f" ]; then files+=("$f"); wants+=("$a"$'\n'"$b"); else echo "  ($f manque : ignoré)"; fi
done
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
cand "Python (solve_a)" solve_a.py python3 "1 2"   # P1 domaines de formes (soumise) ; P2 z3 (soumise)
cand "Python (solve_b)" solve_b.py python3 "1 2"   # P1 arêtes ; P2 scipy milp (plantée la nuit, réparée)
for l in c rust go javascript asm cobol java; do check "$l" 2 "ports/$l/run.sh"; done
check "awk"            2 awk -f wrong-tool/parlor.awk
check "SQL (sqlite3)"  1 wrong-tool/run-sql.sh
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
