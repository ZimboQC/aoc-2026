#!/usr/bin/env python3
"""Écrit un input aléatoire du même format que celui du jour 8 (seed 2–20 lettres, départ 1–10^6,
longueur 1–40). Usage : python3 tests/gen.py GRAINE > fichier.txt"""
import random, sys
r = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 0)
seed = "".join(r.choice("abcdefghijklmnopqrstuvwxyz") for _ in range(r.randint(2, 20)))
st = r.choice([r.randint(1, 60), r.randint(1, 5000), r.randint(1, 10**6)])
print(f"Seed: {seed}\nPassword start: {st}\nPassword length: {r.randint(1, 40)}")
