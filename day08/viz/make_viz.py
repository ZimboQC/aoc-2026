#!/usr/bin/env python3
"""Animation du jour 8 : la chaîne qui s'allonge, puis la remontée de la partie 2.

1. Partie 1, avec l'exemple de l'énoncé (seed « abcde ») : à chaque étape k, les k lettres à partir
   de la k-ième (marquées ^) sont recopiées à l'envers au bout de la chaîne (marquées v), comme dans
   le schéma de l'énoncé. Après 11 étapes, le mot de passe (60e lettre, 8 lettres) s'allume.
2. Partie 2, avec le vrai input : la position 100 000 000 001 297 (index 0) est dans une chaîne
   qu'on ne construira jamais (~1e14 lettres). On remonte : quelle étape k a écrit cette lettre ?
   à quelle place j dans le bloc ? → elle copie la lettre d'index 2k−2−j. 1e14 → 26 533 161 →
   13 385 → 315 → 41 → 9 → 2 : six sauts et on est dans le seed.
3. Les 16 lettres du mot de passe font la même chose (en miroir, puisque chaque bloc est inversé)
   et le mot de passe de la partie 2 s'assemble.
Le script recalcule tout avec best.py, vérifie l'exemple par simulation directe et les deux réponses.
Usage : python3 viz/make_viz.py [input.txt]   → viz/jour08.gif et viz/jour08-apercu.png
"""
import os, sys
from math import isqrt
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from best import parse, solve, letter, password, OFFSET  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
text = open(path).read()
P1, P2 = solve(text)
SEED, ST, N = parse(text)
L0 = len(SEED)

W, H = 960, 540
BG, FG, DIM = (16, 22, 38), (225, 230, 240), (110, 120, 145)
GOLD, CYAN, ROSE, GREEN = (255, 200, 60), (90, 200, 255), (255, 110, 140), (120, 220, 140)
MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
f_mono, f_mono_b = ImageFont.truetype(MONO, 15), ImageFont.truetype(BOLD, 15)
f_title, f_txt, f_small = ImageFont.truetype(SANS, 24), ImageFont.truetype(MONO, 16), ImageFont.truetype(MONO, 13)
f_big = ImageFont.truetype(BOLD, 30)


def frame(title, sub=""):
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    d.text((24, 16), title, font=f_title, fill=GOLD)
    if sub:
        d.text((24, 50), sub, font=f_small, fill=DIM)
    return im, d


# ---------- 1. l'exemple, étape par étape (simulation directe, comme l'énoncé)
EX = "abcde"
steps = [list(EX)]
for k in range(1, 12):
    s = steps[-1]
    steps.append(s + s[k - 1:2 * k - 1][::-1])
assert "".join(steps[-1]) == "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
assert "".join(steps[-1][59:67]) == "dceacbed" == password(EX, 60, 8)
assert all(letter(EX, p) == c for p, c in enumerate(steps[-1]))  # remontée = simulation

CW, X0 = 12, 26  # largeur d'une lettre, marge


def draw_row(d, y, s, hi=(), lo=(), hi_col=CYAN, lo_col=ROSE, box=None):
    for i, c in enumerate(s):
        col = hi_col if i in hi else lo_col if i in lo else FG
        if box and box[0] <= i < box[1]:
            d.rectangle([X0 + i * CW - 1, y - 2, X0 + i * CW + CW - 2, y + 18], fill=(70, 55, 10))
            col = GOLD
        d.text((X0 + i * CW, y), c, font=f_mono_b if col != FG else f_mono, fill=col)


frames, durations = [], []
for k in range(1, 12):
    im, d = frame(f"Partie 1 — l'exemple de l'énoncé, étape {k}",
                  f"Étape k : les k lettres à partir de la k-ième (^) sont recopiées à l'envers au bout (v).  Seed « abcde ».")
    prev, cur = steps[k - 1], steps[k]
    src = set(range(k - 1, 2 * k - 1)); dst = set(range(len(prev), len(cur)))
    y = 110
    # les étapes précédentes, en petit et en gris
    for kk in range(max(1, k - 4), k):
        d.text((X0, y), "".join(steps[kk]), font=f_small, fill=(70, 80, 105)); y += 18
    y = 230
    d.text((X0, y - 24), f"avant l'étape {k} : {len(prev)} lettres", font=f_small, fill=DIM)
    draw_row(d, y, prev, hi=src)
    for i in range(len(cur)):
        if i in src: d.text((X0 + i * CW, y + 20), "^", font=f_mono_b, fill=CYAN)
        if i in dst: d.text((X0 + i * CW, y + 20), "v", font=f_mono_b, fill=ROSE)
    draw_row(d, y + 44, cur, hi=src, lo=dst)
    d.text((X0, y + 70), f"après : {len(cur)} lettres = 5 + {k}·{k + 1}/2", font=f_small, fill=DIM)
    d.text((X0, 360), "".join(prev[k - 1:2 * k - 1]) + "  →  " + "".join(prev[k - 1:2 * k - 1][::-1]),
           font=f_txt, fill=FG)
    frames.append(im); durations.append(700 if k < 11 else 1400)

im, d = frame("Partie 1 — le mot de passe : 60e lettre, 8 lettres",
              "Sur le vrai input il faut 51 étapes (1 334 lettres) : simulation directe, 0,03 s.")
draw_row(d, 230, steps[-1], box=(59, 67))
d.text((X0, 290), "mot de passe de l'exemple : dceacbed", font=f_txt, fill=GOLD)
d.text((X0, 330), f"mot de passe de l'input (partie 1) : {P1}", font=f_big, fill=GREEN)
frames.append(im); durations.append(2200)

# ---------- 2. la remontée de la partie 2 (vrai input)
def trace(p):
    out = []
    while p >= L0:
        q = p - L0
        k = (isqrt(8 * q + 1) - 1) // 2 + 1
        T = L0 + (k - 1) * k // 2
        j = p - T
        np = 2 * k - 2 - j
        out.append((p, k, j, np))
        p = np
    return out, p


def fmt(n):
    return f"{n:,}".replace(",", " ")


p0 = ST - 1 + OFFSET
tr, end = trace(p0)
assert SEED[end] == P2[0]
im0, d0 = frame("Partie 2 — départ + 100 000 000 000 000",
                "La chaîne devrait avoir ~1e14 lettres (≈ 100 To) et 14 142 136 étapes : on ne la construit pas.")
d0.text((X0, 150), "Lettre cherchée (index 0) :", font=f_txt, fill=DIM)
d0.text((X0, 180), fmt(p0), font=f_big, fill=GOLD)
d0.text((X0, 250), "Après l'étape k, la chaîne mesure T(k) = L0 + k(k+1)/2.", font=f_txt, fill=FG)
d0.text((X0, 275), "La lettre p a été écrite par le plus petit k tel que T(k) > p,", font=f_txt, fill=FG)
d0.text((X0, 300), "à la place j = p − T(k−1) du bloc ; c'est une copie de l'index 2k−2−j.", font=f_txt, fill=FG)
d0.text((X0, 325), "k se calcule d'un coup : k = ⌊(√(8(p−L0)+1) − 1)/2⌋ + 1.", font=f_txt, fill=CYAN)
frames.append(im0); durations.append(2600)


def ladder(upto, final=False):
    im, d = frame("Partie 2 — la remontée vers le seed", f"Lettre 1 du mot de passe · seed de {L0} lettres (index 0 à {L0 - 1})")
    y = 100
    d.text((X0, y), "position p                 étape k        place j   → copie de 2k−2−j", font=f_small, fill=DIM)
    y += 26
    for i, (p, k, j, np) in enumerate(tr[:upto]):
        col = GOLD if i == upto - 1 and not final else FG
        d.text((X0, y), f"{fmt(p):>23}   {fmt(k):>12}   {fmt(j):>12}   →  {fmt(np)}", font=f_mono_b if col == GOLD else f_mono, fill=col)
        y += 26
    if final:
        d.text((X0, y + 6), f"{end} < {L0} : on est dans le seed → lettre « {SEED[end]} »", font=f_txt, fill=GREEN)
    # échelle logarithmique : où est p ?
    import math
    bx0, bx1, by = 60, 900, 430
    d.line([bx0, by, bx1, by], fill=(80, 90, 120), width=2)
    for e in range(0, 15, 2):
        x = bx0 + (bx1 - bx0) * e / 14
        d.line([x, by - 5, x, by + 5], fill=(80, 90, 120)); d.text((x - 10, by + 10), f"1e{e}", font=f_small, fill=DIM)
    d.rectangle([bx0, by - 8, bx0 + (bx1 - bx0) * math.log10(L0) / 14, by + 8], outline=GREEN, width=2)
    d.text((bx0, by - 30), "seed", font=f_small, fill=GREEN)
    pts = [tr[0][0]] + [t[3] for t in tr[:upto]]
    for i, v in enumerate(pts):
        x = bx0 + (bx1 - bx0) * math.log10(max(v, 1)) / 14
        r = 7 if i == len(pts) - 1 else 4
        d.ellipse([x - r, by - r, x + r, by + r], fill=GOLD if i == len(pts) - 1 else ROSE)
    return im


for u in range(1, len(tr) + 1):
    frames.append(ladder(u)); durations.append(1100)
frames.append(ladder(len(tr), final=True)); durations.append(2000)

# ---------- 3. les 16 lettres, en miroir
traces = [trace(ST - 1 + OFFSET + i) for i in range(N)]
assert "".join(SEED[e] for _, e in traces) == P2
for shown in list(range(1, N + 1, 3)) + [N]:
    im, d = frame("Partie 2 — les 16 lettres remontent ensemble",
                  "Les voisines remontent en miroir (chaque bloc est recopié à l'envers) ; 5 à 6 sauts chacune.")
    for i in range(N):
        path_, e = traces[i]
        x = 40 + i * 56
        chain = [path_[0][0]] + [t[3] for t in path_]
        for r, v in enumerate(chain[1:], start=1):
            d.text((x, 90 + r * 34), str(v) if v < 10**6 else f"{v / 1e6:.1f}M", font=f_small, fill=FG if i < shown else (50, 58, 80))
        d.text((x + 12, 450), P2[i] if i < shown else "·", font=f_big, fill=GREEN if i < shown else DIM)
    d.text((40, 96), "p ≈ 1e14 + 1 297 … 1 312", font=f_small, fill=DIM)
    frames.append(im); durations.append(500)
im, d = frame("Partie 2 — mot de passe", "Calcul : quelques microsecondes (1 µs en C), au lieu de jours de simulation et 100 To de mémoire.")
d.text((X0, 200), f"partie 1 : {P1}", font=f_big, fill=FG)
d.text((X0, 260), f"partie 2 : {P2}", font=f_big, fill=GREEN)
frames.append(im); durations.append(3000)

gif = os.path.join(HERE, "jour08.gif")
frames[0].save(gif, save_all=True, append_images=frames[1:], duration=durations, loop=0, optimize=True)

# ---------- aperçu : étape 5 de l'exemple + l'échelle de la remontée
ap = Image.new("RGB", (W, 2 * H - 120), BG)
ap.paste(frames[4], (0, 0))
ap.paste(ladder(len(tr), final=True).crop((0, 90, W, H)), (0, 2 * H - 120 - (H - 90)))
dd = ImageDraw.Draw(ap)
dd.line([24, H - 84, W - 24, H - 84], fill=(60, 70, 100), width=1)
dd.text((24, H - 74), "Partie 2 — la remontée de la lettre 1 : 1e14 → seed en 6 sauts", font=f_title, fill=GOLD)
ap.save(os.path.join(HERE, "jour08-apercu.png"))
print(f"{len(frames)} images, {sum(durations) / 1000:.1f} s → {gif}")
