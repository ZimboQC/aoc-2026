#!/usr/bin/env python3
"""Jour 11 — Sprawling Warehouse. Solution finale (best.py).

Partie 1 : on exécute le programme, une instruction à la fois, à partir de acc = 2026.
Partie 2 : on part de la sortie voulue {2026} et on remonte le programme à l'envers.
  Chaque étape transforme un ensemble d'entiers (union d'intervalles fermés, bornes infinies permises) :
  - sans condition : préimage complète (acc + X -> décalage de -X ; X - acc -> réflexion X - v) ;
  - avec condition : la partie « prise » de la préimage, restreinte au domaine où la condition est vraie,
    plus la partie « sautée » (identité), restreinte au domaine où elle est fausse.
  Les intervalles sont fusionnés après chaque étape. À la fin, on compte les entiers.
Usage : python3 best.py [fichier]   -> deux lignes (partie 1, partie 2).
Variable AOC_BENCH="warmup,n" : mesure du calcul seul (fichier déjà en mémoire), ligne BENCH sur stderr.
"""
import sys, os, time

NEG = float("-inf"); POS = float("inf")


def parse(t):
    prog = []
    for line in t.strip().split("\n"):
        cond = None
        if " if " in line:
            line, c = line.split(" if ")
            p = c.split()
            cond = (p[1], int(p[2]))
        rhs = line.split("=")[1].split()
        prog.append((("+" if rhs[0] == "acc" else "-", int(rhs[2] if rhs[0] == "acc" else rhs[0])), cond))
    return prog


def part1(prog, start=2026):
    acc = start
    for (kind, x), cond in prog:
        if cond is not None:
            op, y = cond
            if (op == "<" and not acc < y) or (op == ">" and not acc > y):
                continue
        acc = acc + x if kind == "+" else x - acc
    return acc


def norm(ivs):
    out = []
    for lo, hi in sorted(ivs):
        if lo > hi:
            continue
        if out and lo <= out[-1][1] + 1:
            if hi > out[-1][1]:
                out[-1] = (out[-1][0], hi)
        else:
            out.append((lo, hi))
    return out


def inter(ivs, lo, hi):
    return [(max(a, lo), min(b, hi)) for a, b in ivs if max(a, lo) <= min(b, hi)]


def pre(ivs, kind, x):
    if kind == "+":
        return [(a - x, b - x) for a, b in ivs]
    return [(x - b, x - a) for a, b in ivs]


def part2(prog, target=2026):
    S = [(target, target)]
    for (kind, x), cond in reversed(prog):
        if cond is None:
            S = norm(pre(S, kind, x))
            continue
        op, y = cond
        if op == "<":
            tdom, sdom = (NEG, y - 1), (y, POS)
        else:
            tdom, sdom = (y + 1, POS), (NEG, y)
        S = norm(inter(pre(S, kind, x), *tdom) + inter(S, *sdom))
    total = 0
    for a, b in S:
        if a == NEG or b == POS:
            raise ValueError("préimage infinie")
        total += b - a + 1
    return total


def solve(text):
    prog = parse(text)
    return part1(prog), part2(prog)


def bench(text):
    warm, n = (int(v) for v in os.environ["AOC_BENCH"].split(","))
    ref = solve(text)
    for _ in range(warm):
        assert solve(text) == ref
    ts = []
    for _ in range(n):
        t0 = time.perf_counter_ns()
        r = solve(text)
        ts.append(time.perf_counter_ns() - t0)
        assert r == ref
    ts.sort()
    med = ts[len(ts) // 2] if len(ts) % 2 else (ts[len(ts) // 2 - 1] + ts[len(ts) // 2]) // 2
    print(f"BENCH median_ns={med} min_ns={ts[0]} max_ns={ts[-1]} mean_ns={sum(ts)//len(ts)} n={n} warmup={warm}", file=sys.stderr)
    return ref


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "input.txt")
    with open(path) as f:
        text = f.read()
    a, b = bench(text) if os.environ.get("AOC_BENCH") else solve(text)
    print(a)
    print(b)
