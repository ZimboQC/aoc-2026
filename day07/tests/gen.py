#!/usr/bin/env python3
"""Génère des instructions aléatoires du même genre que l'input (lieux vrais tirés au hasard,
noms définis plusieurs fois, noms jamais définis, milieux entiers), et la vérité attendue.
Usage : python3 tests/gen.py graine fichier   → écrit le fichier, imprime « SHOVEL X » vrais."""
import random, sys

def gen(seed):
    R = random.Random(seed)
    pos, out = {}, []
    def name():
        while True:
            n = "".join(R.choice("ABCDEFGHJKLMNPQRSTVW") for _ in range(R.randint(1, 6)))
            if n not in pos and n not in ("SHOVEL", "X"): return n
    def new(p=None):
        n = name(); pos[n] = p if p else (R.randint(0, 18000), R.randint(0, 18000)); return n
    n0 = R.randint(40, 400)
    for _ in range(n0): new()
    pos["SHOVEL"] = (R.randint(0, 18000), R.randint(0, 18000))
    pos["X"] = (R.randint(0, 18000), R.randint(0, 18000))
    names = list(pos)
    for _ in range(int(n0 * R.uniform(1.0, 2.6))):
        n = R.choice(names); t = R.random()
        if t < 0.15 and n != "X":
            out.append(f"{n} is at {pos[n][0]},{pos[n][1]}")
        elif t < 0.6:
            s = R.choice(names)
            if s == n or n == "X": continue
            d = (pos[n][0] - pos[s][0], pos[n][1] - pos[s][1])
            if max(map(abs, d)) > 450: s = new((pos[n][0] - R.randint(-400, 400), pos[n][1] - R.randint(-400, 400))); names.append(s); d = (pos[n][0] - pos[s][0], pos[n][1] - pos[s][1])
            out.append(f"{n} is {d[0]:+d},{d[1]:+d} from {s}")
        else:
            if n == "X": continue
            a = R.choice(names); b = (2 * pos[n][0] - pos[a][0], 2 * pos[n][1] - pos[a][1])
            bn = [k for k in names if pos[k] == b]
            bn = bn[0] if bn else new(b)
            if bn not in names: names.append(bn)
            out.append(f"{n} is between {a} and {bn}" if R.random() < .5 else f"{n} is between {bn} and {a}")
    for _ in range(R.randint(1, 3)):  # X n'est jamais défini : seulement cité, comme dans l'input
        n = R.choice([k for k in names if k != "X"])
        if R.random() < .6: out.append(f"{n} is {pos[n][0]-pos['X'][0]:+d},{pos[n][1]-pos['X'][1]:+d} from X")
        else:
            b = (2 * pos[n][0] - pos["X"][0], 2 * pos[n][1] - pos["X"][1]); bn = new(b); names.append(bn)
            out.append(f"{n} is between X and {bn}")
    R.shuffle(out)
    return "\n".join(out) + "\n", pos

if __name__ == "__main__":
    t, pos = gen(int(sys.argv[1])); open(sys.argv[2], "w").write(t)
    print(*(f"{pos[k][0]},{pos[k][1]}" for k in ("SHOVEL", "X")))
