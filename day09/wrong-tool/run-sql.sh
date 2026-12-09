#!/bin/sh
# Une ligne en sortie de sqlite3 : la partie 1.
d=$(dirname "$0")
sqlite3 :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}"
