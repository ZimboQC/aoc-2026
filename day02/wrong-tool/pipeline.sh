#!/bin/bash
# AoC 2026 jour 2 — Fulminating Farmland en pipeline Unix + regex : tr, fold, paste, sort,
# uniq, join, sed, grep et l'arithmétique du shell. Aucune boucle écrite à la main.
#
# Partie 1 : la distance d'un pas ne dépend que de la paire (couleur d'avant, couleur visée).
#   tr traduit les couleurs en chiffres 0..5 ; fold met un chiffre par ligne ; paste recolle la
#   colonne décalée d'un cran (le robot part sur r = 0) ; sort | uniq -c compte les paires ;
#   join les associe à la table des 36 distances ; sed fabrique « compte*distance » et
#   paste -sd+ une addition géante que $(( )) évalue.
# Partie 2 : le glouton vide la couleur courante (sauts de 6), puis recule d'une couleur présente
#   à l'autre (r → v → b → g → y → o). Les reculs totalisent 6 − m, où m est le plus petit indice
#   de couleur présente autre que r : réponse = 6n − (6 − m)  (6n si le programme n'a que des r).
f=${1:-$(dirname "$0")/../input.txt}
ch=$(tr -cd 'roygbv' < "$f" | tr 'roygbv' '012345' | fold -w1)

# Table « ab d » : de la couleur a vers la couleur b, distance ((b − a − 1) mod 6) + 1.
dist='00 6
01 1
02 2
03 3
04 4
05 5
10 5
11 6
12 1
13 2
14 3
15 4
20 4
21 5
22 6
23 1
24 2
25 3
30 3
31 4
32 5
33 6
34 1
35 2
40 2
41 3
42 4
43 5
44 6
45 1
50 1
51 2
52 3
53 4
54 5
55 6'

paires=$(paste -d '' <(printf '0\n%s\n' "$ch" | sed '$d') <(printf '%s\n' "$ch") |
         sort | uniq -c | sed -E 's/^ *([0-9]+) ([0-5]{2})$/\2 \1/')
echo $(( $(join <(echo "$paires") <(echo "$dist") | sed -E 's/^[0-5]{2} ([0-9]+) ([0-9]+)$/\1*\2/' | paste -sd+) ))

n=$(grep -c . <<<"$ch")
m=$(grep -o "[1-5]" <<<"$ch" | sort -u | head -1); m=${m:-0}
echo $(( 6 * n - (m ? 6 - m : 0) ))
