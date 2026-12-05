#!/bin/sh
# Deux SELECT, deux lignes en sortie de sqlite3 (partie 1, puis partie 2).
d=$(dirname "$0"); sqlite3 :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}"
