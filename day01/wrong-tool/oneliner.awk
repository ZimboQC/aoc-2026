#!/usr/bin/awk -f
# AoC 2026 jour 1 — tout en une passe awk : compter, puis 2×3 sélections.
NF { c[$1]++ }
END {
  for (p = 1; p >= 0; p--) {
    split("", u); prod = 1
    for (k = 0; k < 3; k++) {
      b = ""
      for (i in c) if (!(i in u) && (b == "" || (p ? c[i] > c[b] : c[i] < c[b]))) b = i
      u[b]; prod *= b
    }
    printf "%d\n", prod
  }
}
