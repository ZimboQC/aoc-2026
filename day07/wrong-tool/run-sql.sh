#!/bin/sh
# Deux lignes en sortie de sqlite3 : partie 1 (SHOVEL), puis partie 2 (X).
d=$(dirname "$0")
sqlite3 :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}"
