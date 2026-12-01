#!/bin/sh
d=$(dirname "$0"); sqlite3 :memory: ".read $d/solve.sql" < "${1:-$d/../input.txt}"
