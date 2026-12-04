#!/bin/sh
# Deux nombres sur une ligne (séparateur |) en sortie de sqlite3 : on les met sur deux lignes.
d=$(dirname "$0"); sqlite3 :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}" | tr '|' '\n'
