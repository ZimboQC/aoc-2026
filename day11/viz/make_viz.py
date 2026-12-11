#!/usr/bin/env python3
"""Animation du jour 11 : la remontée du programme, instruction par instruction.

Partie 2 : on part de la sortie voulue {2026} et on remonte le programme à l'envers. À chaque instruction,
l'ensemble des valeurs possibles (union d'intervalles) est transformé : préimage (décalage ou réflexion),
puis, s'il y a une condition, découpage entre la partie « prise » et la partie « sautée ».
1. L'exemple de l'énoncé (12 instructions) : on voit les intervalles se multiplier jusqu'aux 40 valeurs listées.
2. Le vrai input (178 instructions) : même remontée ; l'axe est mis à l'échelle des valeurs rencontrées,
   et le nombre d'intervalles ainsi que le nombre d'entiers couverts sont affichés.
Le script vérifie les comptes finaux contre best.py (exemple : 40, input : la réponse acceptée).
Usage : python3 viz/make_viz.py   → viz/jour11.gif et viz/jour11-apercu.png
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import best  # noqa: E402

W, H = 960, 540
BG = (16, 22, 38)
PANEL = (26, 34, 56)
FG = (235, 238, 245)
MUTED = (150, 160, 185)
GOLD = (245, 196, 70)
TEAL = (70, 200, 190)
CORAL = (240, 110, 100)
BLUE = (110, 160, 240)

def font(size, bold=False):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

F_TITLE = font(24, True); F = font(16); F_S = font(13); F_B = font(18, True)

def history(prog):
    """États successifs de l'ensemble, en remontant : liste de (instruction ou None, intervalles)."""
    S = [(2026, 2026)]
    hist = [(None, S)]
    for ins in reversed(prog):
        (kind, x), cond = ins
        if cond is None:
            S = best.norm(best.pre(S, kind, x))
        else:
            op, y = cond
            if op == "<":
                td, sd = (best.NEG, y - 1), (y, best.POS)
            else:
                td, sd = (y + 1, best.POS), (best.NEG, y)
            S = best.norm(best.inter(best.pre(S, kind, x), *td) + best.inter(S, *sd))
        hist.append((ins, S))
    return hist

def count(S):
    return sum(b - a + 1 for a, b in S)

def fmt(v):
    return f"{v:,}".replace(",", " ")

def instr_text(ins):
    if ins is None:
        return "départ : sortie voulue = 2026"
    (kind, x), cond = ins
    s = f"acc = acc + {x}" if kind == "+" else f"acc = {x} - acc"
    if cond:
        s += f"   si acc {cond[0]} {cond[1]}"
    return s

def draw_frame(title, subtitle, hist, step, lo, hi, n_total, footer):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    d.text((30, 18), title, font=F_TITLE, fill=GOLD)
    d.text((30, 52), subtitle, font=F, fill=MUTED)
    ins, S = hist[step]
    # échelle propre à l'étape : l'étendue de l'ensemble courant (avec une marge)
    if S:
        lo, hi = S[0][0], S[-1][1]
        pad = max(10, (hi - lo) * 0.08)
        lo, hi = lo - pad, hi + pad
    # panneau principal : axe
    x0, x1, ytop, ybot = 60, W - 60, 110, 330
    d.rounded_rectangle((30, 90, W - 30, 360), radius=12, fill=PANEL)
    def X(v):
        return x0 + (v - lo) / (hi - lo) * (x1 - x0)
    axis_y = (ytop + ybot) // 2 + 30
    d.line((x0, axis_y, x1, axis_y), fill=MUTED, width=2)
    for t in range(5):
        v = lo + (hi - lo) * t / 4
        xx = X(v)
        d.line((xx, axis_y - 5, xx, axis_y + 5), fill=MUTED, width=1)
        lab = fmt(int(round(v)))
        d.text((xx - d.textlength(lab, font=F_S) / 2, axis_y + 10), lab, font=F_S, fill=MUTED)
    # seuils de la condition
    if ins is not None and ins[1] is not None:
        y = ins[1][1]
        if lo <= y <= hi:
            xx = X(y)
            for yy in range(ytop, axis_y, 8):
                d.line((xx, yy, xx, yy + 4), fill=CORAL, width=1)
            d.text((xx + 4, ytop + 2), f"seuil {fmt(y)}", font=F_S, fill=CORAL)
    # intervalles : barres empilées si nombreuses, sinon épaisses
    n = len(S)
    col = TEAL if ins is None or ins[1] is None else BLUE
    top = ytop + 24
    for a, b in S:
        xa, xb = X(a), X(b)
        if xb - xa < 3:
            xb = xa + 2
        d.rectangle((xa, top, xb, axis_y - 12), fill=col)
    # marque 2026 au départ
    if step == 0 and lo <= 2026 <= hi:
        xx = X(2026)
        d.rectangle((xx - 3, top, xx + 3, axis_y - 12), fill=GOLD)
    # infos
    d.text((30, 375), f"Instruction remontée {step} / {n_total} :  {instr_text(ins)}", font=F_B, fill=FG)
    d.text((30, 405), f"Intervalles : {fmt(n)}      Entiers couverts : {fmt(count(S))}", font=F, fill=TEAL)
    if S:
        d.text((30, 430), f"De {fmt(S[0][0])} à {fmt(S[-1][1])}", font=F, fill=MUTED)
    d.text((30, 500), footer, font=F_S, fill=MUTED)
    # barre de progression
    pw = (W - 60) * step / max(1, n_total)
    d.rectangle((30, 470, W - 30, 480), fill=PANEL)
    d.rectangle((30, 470, 30 + pw, 480), fill=GOLD)
    return img

def bounds(hist):
    lo = min(S[0][0] for _, S in hist if S)
    hi = max(S[-1][1] for _, S in hist if S)
    pad = max(10, (hi - lo) * 0.05)
    return lo - pad, hi + pad

def main():
    ex = best.parse(open(os.path.join(HERE, "..", "example_prog.txt")).read())
    inp = best.parse(open(os.path.join(HERE, "..", "input.txt")).read())
    hx = history(ex)
    hi_ = history(inp)
    assert count(hx[-1][1]) == 40, count(hx[-1][1])
    assert count(hi_[-1][1]) == best.part2(inp)
    frames, durations = [], []
    lox, hix = bounds(hx)
    for s in range(len(hx)):
        frames.append(draw_frame("Jour 11 · Sprawling Warehouse", "Exemple de l'énoncé : on remonte les 12 instructions depuis la sortie 2026",
                                 hx, s, lox, hix, len(ex), "Chaque barre = un intervalle d'entrées encore possibles"))
        durations.append(700 if s in (0, len(hx) - 1) else 450)
    frames[-1] = frames[-1].copy()
    loi, hii = bounds(hi_)
    steps = list(range(len(hi_)))
    for s in steps:
        frames.append(draw_frame("Jour 11 · Sprawling Warehouse", "Vrai input : on remonte les 178 instructions depuis la sortie 2026",
                                 hi_, s, loi, hii, len(inp), "Les intervalles se multiplient puis se recollent ; le compte final est la réponse de la partie 2"))
        durations.append(90)
    durations[-1] = 3000
    preview_idx = len(hx) - 1   # fin de l exemple : les 19 intervalles (40 entrées) bien séparés
    frames[preview_idx].save(os.path.join(HERE, "jour11-apercu.png"))
    frames[0].save(os.path.join(HERE, "jour11.gif"), save_all=True, append_images=frames[1:], duration=durations, loop=0, optimize=True)
    print("gif", len(frames), "images ; aperçu = image", preview_idx)

if __name__ == "__main__":
    main()
