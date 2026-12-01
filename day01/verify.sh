#!/bin/bash
# Vérifie que chaque solution du jour 1 imprime les bonnes réponses sur l'exemple et sur l'input.
# Les binaires compilés vont dans /tmp (jetables). Usage : ./verify.sh
cd "$(dirname "$0")"
EX=$'186276\n193050'; IN=$'228101132\n82294380'
ok=0; ko=0
check() { # nom, commande...
  local nom=$1; shift
  for f in example.txt input.txt; do
    [ -f "$f" ] || { echo "  (absent : $f, ignoré)"; continue; }
    want=$EX; [ "$f" = input.txt ] && want=$IN
    got=$("$@" "$f" 2>/dev/null)
    if [ "$got" = "$want" ]; then ok=$((ok+1)); printf '  ✔ %-22s %s\n' "$nom" "$f"
    else ko=$((ko+1)); printf '  ✘ %-22s %s → %s\n' "$nom" "$f" "$(echo $got)"; fi
  done
}
check "Python (best.py)"  python3 best.py
for l in c rust go javascript asm cobol java; do check "$l" "ports/$l/run.sh"; done
check "SQL (sqlite3)"     wrong-tool/run-sql.sh
check "Pipeline Unix"     wrong-tool/pipeline.sh
check "awk"               awk -f wrong-tool/oneliner.awk
echo "Réussites : $ok · Échecs : $ko"; [ $ko -eq 0 ]
