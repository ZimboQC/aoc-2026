#!/bin/sh
# Deux SELECT, deux lignes en sortie de sqlite3 (partie 1, puis partie 2).
# Un 2e argument (n'importe lequel) = paramètres de l'exemple de l'énoncé.
d=$(dirname "$0"); ex=0; [ -n "$2" ] && ex=1
sqlite3 -cmd "CREATE TABLE mode(ex INTEGER); INSERT INTO mode VALUES ($ex);" :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}"
