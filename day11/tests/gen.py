#!/usr/bin/env python3
"""Génère des programmes aléatoires au format du jour 11. Usage : python3 tests/gen.py graine [n] > fichier"""
import random, sys
seed = int(sys.argv[1]); n = int(sys.argv[2]) if len(sys.argv) > 2 else random.Random(seed).randint(3, 40)
rng = random.Random(seed)
scale = rng.choice([50, 5000, 10**9, 10**13])
for _ in range(n):
    x = rng.randint(-scale, scale)
    if rng.random() < 0.5:
        s = f"acc = acc + {x}"
    else:
        s = f"acc = {x} - acc"
    if rng.random() < 0.6:
        op = rng.choice(["<", ">"])
        y = rng.randint(-scale, scale)
        s += f" if acc {op} {y}"
    print(s)
