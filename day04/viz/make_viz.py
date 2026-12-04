#!/usr/bin/env python3
"""Animation du jour 4 : on essaie des périodes p sur le long code-barres de la partie 2.

Pour chaque p essayé, le code-barres est replié en rangées de largeur p : la colonne r
contient les caractères r, r + p, r + 2p, … Une colonne est cohérente (✓) si elle n'a qu'une
couleur connue, en conflit (✗, magenta) sinon. La première période où toutes les colonnes
sont cohérentes est la réponse ; chaque colonne donne alors une instruction de l'imprimante.

- Petites périodes (p ≤ 48) : on montre les premières rangées du repli, vraies couleurs,
  « ? » en gris, et la première paire en conflit entourée.
- Grandes périodes : une case par colonne (= une instruction), rangées en mosaïque :
  couleur de la colonne si elle est cohérente, magenta si elle est en conflit.
En bas, toujours : la bande des p colonnes et le compte des colonnes cohérentes.

Choix de publication : seules les premières rangées du repli sont dessinées pour les petites
périodes (au plus 10 % du code-barres) ; la mosaïque finale, ce sont les instructions
(la solution), pas l'input avec ses « ? ». Le script vérifie qu'il retrouve best.py.
"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from best import parse, period, solve  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
lines = parse(open(path).read())
s = "".join(lines)
n = len(s)
ANS = period(s)
CODE = {c: k for k, c in enumerate("roygbv", 1)}           # 0 = « ? »
a = np.array([CODE.get(c, 0) for c in s], dtype=np.int16)

RGB = {0: (52, 56, 66), 1: (230, 72, 60), 2: (243, 146, 40), 3: (245, 214, 66),
       4: (70, 190, 100), 5: (60, 130, 230), 6: (150, 90, 210)}
BG, FG, DIM = (16, 20, 30), (225, 230, 240), (120, 128, 145)
BAD, OKC = (255, 45, 149), (90, 220, 140)
WPX, HPX, M = 900, 600, 20
mono = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
monob = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
f_title, f_txt, f_big = ImageFont.truetype(monob, 19), ImageFont.truetype(mono, 14), ImageFont.truetype(monob, 30)


def columns(p):
    """Pour chaque colonne : (couleur unique ou 0, en conflit ?)."""
    idx = np.arange(n) % p
    known = a > 0
    lo = np.full(p, 99, np.int16); hi = np.zeros(p, np.int16)
    np.minimum.at(lo, idx[known], a[known]); np.maximum.at(hi, idx[known], a[known])
    bad = (hi > 0) & (lo != hi)
    col = np.where(hi > 0, hi, 0)
    return col, bad


def first_conflict(p):
    """Première paire (i, j), j minimal, même colonne, couleurs connues différentes."""
    seen = {}
    for j, c in enumerate(s):
        if c == "?":
            continue
        i = seen.setdefault(j % p, j)
        if s[i] != c:
            return i, j
    return None


def frame(p, caption):
    col, bad = columns(p)
    nbad = int(bad.sum())
    im = Image.new("RGB", (WPX, HPX), BG)
    d = ImageDraw.Draw(im)
    d.text((M, 12), "Advent of Code 2026 · Jour 4 — Perilous Pier", font=f_title, fill=OKC)
    d.text((M, 40), caption, font=f_txt, fill=FG)
    top, area_h = 72, 380
    if p <= 48:
        cell = max(10, min(30, (WPX - 2 * M) // p))
        rows = min(math.ceil(n / p), area_h // cell)
        x0 = (WPX - p * cell) // 2
        fc = first_conflict(p)
        for rr in range(rows):
            for c in range(p):
                k = rr * p + c
                if k >= n:
                    break
                x, y = x0 + c * cell, top + rr * cell
                d.rectangle([x + 1, y + 1, x + cell - 2, y + cell - 2], fill=RGB[int(a[k])])
        for c in range(p):  # marque de colonne
            x = x0 + c * cell
            d.rectangle([x + 1, top - 7, x + cell - 2, top - 3], fill=BAD if bad[c] else OKC)
        if fc:
            for k in fc:
                rr, c = divmod(k, p)
                if rr < rows:
                    x, y = x0 + c * cell, top + rr * cell
                    d.rectangle([x - 1, y - 1, x + cell, y + cell], outline=BAD, width=3)
        d.text((WPX // 2, top + rows * cell + 8), f"repli en rangées de {p} (premières rangées)",
               font=f_txt, fill=DIM, anchor="ma")
    else:
        w = math.ceil(math.sqrt(p * 2.2))
        h = math.ceil(p / w)
        cell = max(3, min((WPX - 2 * M) // w, area_h // h))
        x0 = (WPX - w * cell) // 2
        for c in range(p):
            rr, cc = divmod(c, w)
            x, y = x0 + cc * cell, top + rr * cell
            fill = BAD if bad[c] else RGB[int(col[c])]
            d.rectangle([x, y, x + cell - 2, y + cell - 2], fill=fill)
        d.text((WPX // 2, top + h * cell + 8), f"les {p} colonnes du repli = {p} instructions, en mosaïque",
               font=f_txt, fill=DIM, anchor="ma")
    # bande du bas : les p colonnes
    by = HPX - 92
    bw = WPX - 2 * M
    for c in range(p):
        x1 = M + c * bw // p; x2 = max(x1, M + (c + 1) * bw // p - 1)
        d.rectangle([x1, by, x2, by + 22], fill=BAD if bad[c] else RGB[int(col[c])])
    d.text((M, by + 32), f"période essayée p = {p}", font=f_txt, fill=FG)
    txt = f"colonnes en conflit : {nbad}/{p}" if nbad else f"toutes les {p} colonnes sont cohérentes ✓"
    d.text((WPX - M, by + 32), txt, font=f_txt, fill=BAD if nbad else OKC, anchor="ra")
    if not nbad:
        d.text((WPX // 2, by + 56), f"plus petite période : {p} instructions", font=f_txt, fill=OKC, anchor="ma")
    return im, nbad


# périodes montrées : les petites une à une, puis de plus en plus espacées, puis la fin
ps = list(range(1, 13)) + [16, 24, 32, 48, 64, 100, 160, 250, 400, 600, 800, 1000, 1200,
                            1400, 1500, 1580, 1620, 1636, 1638, 1639, ANS]
ps = sorted({q for q in ps if q <= ANS})
frames, durs = [], []
for q in ps:
    cap = ("Le code-barres recollé, replié en rangées de largeur p : chaque colonne doit n'avoir qu'une couleur."
           if q < 13 else "Plus p grandit, moins il y a de conflits… mais il en reste un tant que p n'est pas le bon.")
    if q == ANS:
        cap = "Toutes les colonnes cohérentes : chaque colonne devient une instruction de l'imprimante."
    im, nbad = frame(q, cap)
    assert (nbad == 0) == (q == ANS), q        # aucune période plus petite ne marche
    frames.append(im); durs.append(4000 if q == ANS else (900 if q <= 3 else 550))

assert ANS == solve(lines)[1]
pal = frames[-1].quantize(colors=64, method=Image.Quantize.MEDIANCUT)
g = [f.quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
g[0].save(os.path.join(HERE, "jour04.gif"), save_all=True, append_images=g[1:], duration=durs,
          loop=0, optimize=True)
# aperçu fixe : une petite période en conflit à gauche, la réponse à droite
left, _ = frame(6, "p = 6 : des colonnes en conflit (magenta).")
right, _ = frame(ANS, "La bonne période : tout est cohérent.")
prev = Image.new("RGB", (WPX * 2 + 10, HPX), BG)
prev.paste(left, (0, 0)); prev.paste(right, (WPX + 10, 0))
prev = prev.resize((prev.width * 3 // 4, prev.height * 3 // 4), Image.LANCZOS)
prev.save(os.path.join(HERE, "jour04-apercu.png"), optimize=True)
shown = sum(min(math.ceil(n / q), 380 // max(10, min(30, (WPX - 2 * M) // q))) * q for q in ps if q <= 48)
print(f"{len(frames)} images, période {ANS} ; caractères du repli dessinés (max par image) :",
      max(min(math.ceil(n / q), 380 // max(10, min(30, (WPX - 2 * M) // q))) * q for q in ps if q <= 48), "/", n)
