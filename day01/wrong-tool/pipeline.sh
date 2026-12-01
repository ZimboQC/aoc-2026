#!/bin/bash
# AoC 2026 jour 1 — Dusty Shed en pur pipeline Unix : grep | sort | uniq -c | sort | head | paste,
# puis l'arithmétique du shell pour multiplier. Aucun langage de programmation, juste des outils des années 70.
f=${1:-$(dirname "$0")/../input.txt}
top=$(grep -E '^[0-9]+$' "$f" | sort | uniq -c | sort -k1,1nr | head -3 | awk '{print $2}' | paste -sd'*')
bas=$(grep -E '^[0-9]+$' "$f" | sort | uniq -c | sort -k1,1n  | head -3 | awk '{print $2}' | paste -sd'*')
echo $(( $top )); echo $(( $bas ))
