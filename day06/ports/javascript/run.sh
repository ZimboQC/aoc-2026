#!/bin/sh
d=$(dirname "$0"); node "$d/solve.js" "${1:-$d/../../input.txt}" $2
