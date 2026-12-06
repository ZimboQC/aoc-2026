#!/usr/bin/env python3
"""Animation du jour 6 : la grille de lumières qui se déplie, puis qui s'oriente.

1. Au départ, le manuel ne dit que « qui est relié à qui » : on dessine les 1 681 lumières à des
   positions au hasard, avec leurs 3 280 fils. C'est l'emmêlement de l'énoncé.
2. Dépliage (l'algorithme de best.py, mais depuis le coin au plus grand ID : depuis le plus petit,
   la grille sort déjà dans la bonne orientation et l'étape 4 ne bougerait pas) : le coin se pose
   en haut à gauche, la rangée 0
   suit le bord, puis chaque rangée se déduit de celle du dessus. Les rangées posées quittent le
   fouillis et prennent leur place dans la grille, deux par image.
3. Partie 1 : la case du milieu s'allume.
4. Partie 2 : la grille tourne / se retourne (interpolation de la matrice, d'où l'effet
   « on écrase puis on retourne » pour une réflexion) et glisse jusqu'à ses vraies coordonnées :
   les lumières 1, 2, 3 tombent sur leurs cibles, et on lit la position de la lumière 2026.
Le script refait le dépliage avec best.py et vérifie qu'il retrouve les deux réponses.
"""
import os, random, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from best import parse, unfold, part1, part2, MATS, OURS  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
text = open(path).read()
g = parse(text)
P1, P2 = part1(unfold(g)), part2(unfold(g))
# best.py part du plus petit coin, et tombe alors par hasard déjà dans la bonne orientation
# (matrice identité) : pour que l'étape 4 se voie, l'animation part du coin au plus grand ID.
grid = unfold(g, corner=max(u for u in g if len(g[u]) == 2))
k = len(grid)
assert (part1(grid), part2(grid)) == (P1, P2), "un autre coin doit donner les mêmes réponses"
T, TARGET = OURS
pos = {u: (x, y) for y, row in enumerate(grid) for x, u in enumerate(row)}
row_of = {u: y for u, (x, y) in pos.items()}
# l'orientation retenue (une seule convient, best.py le vérifie)
for a, b, c, d in MATS:
    M = lambda p: (a * p[0] + b * p[1], c * p[0] + d * p[1])
    m1 = M(pos[1]); t = (T[1][0] - m1[0], T[1][1] - m1[1])
    if all((M(pos[i])[0] + t[0], M(pos[i])[1] + t[1]) == T[i] for i in (2, 3)):
        MAT, TR = (a, b, c, d), t
        break
q = M(pos[TARGET])
assert f"{q[0] + TR[0]},{q[1] + TR[1]}" == P2, "l'animation ne retrouve pas la partie 2"
edges = [(u, v) for u in g for v in g[u] if u < v]

BG, FG, DIM, OKC, HOT = (16, 20, 30), (225, 230, 240), (120, 128, 145), (90, 220, 140), (255, 236, 150)
WIRE_OFF, WIRE_ON, LAMP_OFF = (52, 58, 76), (88, 120, 170), (95, 100, 118)
DEGC = {2: (255, 120, 120), 3: (255, 190, 90), 4: (150, 200, 255)}
WPX, HPX, MG = 900, 600, 20
AX, AY, AW = MG + 20, 74, 500           # zone de dessin carrée
mono = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
monob = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
f_title, f_txt, f_sm = ImageFont.truetype(monob, 19), ImageFont.truetype(mono, 14), ImageFont.truetype(mono, 12)

# repère monde : centre des positions finales ; la grille locale y est centrée au départ
cp = ((k - 1) / 2, (k - 1) / 2)
cw = (MAT[0] * cp[0] + MAT[1] * cp[1] + TR[0], MAT[2] * cp[0] + MAT[3] * cp[1] + TR[1])
HALF = k / 2 + 2
def scr(w):
    return (AX + (w[0] - (cw[0] - HALF)) / (2 * HALF) * AW, AY + (w[1] - (cw[1] - HALF)) / (2 * HALF) * AW)
import math
DET = MAT[0] * MAT[3] - MAT[1] * MAT[2]
# MAT = R(θ) (rotation) ou R(θ)·F avec F = diag(1, -1) (réflexion) : on interpole l'angle, puis
# l'écrasement vertical de la réflexion, pour une vraie rotation à l'écran
if DET == 1:
    THETA = math.atan2(MAT[2], MAT[0])
else:
    THETA = math.atan2(MAT[2], MAT[0])        # première colonne de R(θ)·F = première colonne de R(θ)
def placed(u, alpha=0.0):
    """position monde de u, matrice interpolée entre I (alpha=0) et MAT (alpha=1)."""
    th = THETA * alpha
    sy = 1 - 2 * alpha if DET == -1 else 1
    co, si = math.cos(th), math.sin(th)
    f = 1 / (abs(co) + abs(si))               # zoom arrière pendant la rotation : le losange reste dans le cadre
    px, py = (pos[u][0] - cp[0]) * f, (pos[u][1] - cp[1]) * sy * f
    return (cw[0] + co * px - si * py, cw[1] + si * px + co * py)
rng = random.Random(6)
tangle = {u: (cw[0] + rng.uniform(-HALF + 1, HALF - 1), cw[1] + rng.uniform(-HALF + 1, HALF - 1)) for u in g}


def label(dr, xy, txt, fill):
    """texte sur un cartouche sombre (lisible par-dessus la grille)"""
    bb = dr.textbbox(xy, txt, font=f_sm)
    dr.rectangle([bb[0] - 3, bb[1] - 2, bb[2] + 3, bb[3] + 2], fill=BG, outline=fill)
    dr.text(xy, txt, font=f_sm, fill=fill)


def frame(rows, caption, alpha=None, glow=None, show_center=False, show_p2=False, ease=None):
    """rows = nombre de rangées posées ; alpha = None (repère local) ou 0..1 (orientation)."""
    im = Image.new("RGB", (WPX, HPX), BG); dr = ImageDraw.Draw(im)
    dr.text((MG, 12), "Advent of Code 2026 · Jour 6 — Obscured Airfield", font=f_title, fill=OKC)
    dr.text((MG, 40), caption, font=f_txt, fill=FG)
    al = alpha or 0.0
    def where(u):
        if row_of[u] < rows:
            if ease is not None and glow and row_of[u] in glow:   # la rangée vole vers sa place
                (x0, y0), (x1, y1) = tangle[u], placed(u, al)
                return (x0 + (x1 - x0) * ease, y0 + (y1 - y0) * ease)
            return placed(u, al)
        return tangle[u]
    S = {u: scr(where(u)) for u in g}
    for u, v in edges:
        on = row_of[u] < rows and row_of[v] < rows
        if not on:
            dr.line([S[u], S[v]], fill=WIRE_OFF, width=1)
    for u, v in edges:
        if row_of[u] < rows and row_of[v] < rows:
            dr.line([S[u], S[v]], fill=WIRE_ON, width=1)
    for u in g:
        x, y = S[u]
        if row_of[u] < rows:
            c = HOT if (glow and row_of[u] in glow) else DEGC[len(g[u])]
            r = 2.2
        else:
            c, r = LAMP_OFF, 1.6
        dr.ellipse([x - r, y - r, x + r, y + r], fill=c)
    if show_center:
        x, y = S[P1]
        dr.ellipse([x - 7, y - 7, x + 7, y + 7], outline=OKC, width=2)
    if alpha is not None and alpha >= 1:
        # cibles des lumières 1, 2, 3 et graduations du repère monde
        for i in (1, 2, 3):
            x, y = scr(T[i])
            dr.line([x - 6, y - 6, x + 6, y + 6], fill=FG, width=2); dr.line([x - 6, y + 6, x + 6, y - 6], fill=FG, width=2)
            label(dr, (x + 9, y - 20), f"{i} → {T[i][0]},{T[i][1]}", FG)
        lo = int(cw[0] - HALF) // 10 * 10 + 10
        for gx in range(lo, int(cw[0] + HALF), 10):
            x, _ = scr((gx, 0)); dr.text((x, AY + AW + 4), str(gx), font=f_sm, fill=DIM, anchor="ma")
        lo = int(cw[1] - HALF) // 10 * 10 + 10
        for gy in range(lo, int(cw[1] + HALF), 10):
            _, y = scr((0, gy)); dr.text((AX - 4, y), str(gy), font=f_sm, fill=DIM, anchor="rm")
    if show_p2:
        x, y = S[TARGET]
        dr.ellipse([x - 7, y - 7, x + 7, y + 7], outline=HOT, width=2)
        label(dr, (x + 10, y + 6), f"2026 → {P2}", HOT)
    # panneau de droite
    px = AX + AW + 30
    dr.text((px, AY), f"{len(g)} lumières · {len(edges)} fils", font=f_txt, fill=DIM)
    dr.text((px, AY + 20), f"grille {k} × {k}", font=f_txt, fill=DIM)
    yy = AY + 56
    for dg, lab in ((2, "coin (2 fils)"), (3, "bord (3 fils)"), (4, "intérieur (4 fils)")):
        dr.ellipse([px, yy + 4, px + 8, yy + 12], fill=DEGC[dg]); dr.text((px + 16, yy), lab, font=f_sm, fill=FG); yy += 20
    dr.ellipse([px, yy + 4, px + 8, yy + 12], fill=LAMP_OFF); dr.text((px + 16, yy), "pas encore placée", font=f_sm, fill=FG)
    yy += 40
    dr.text((px, yy), f"rangées posées : {min(rows, k):>2d} / {k}", font=f_txt, fill=FG)
    bw = (WPX - MG - px)
    dr.rectangle([px, yy + 24, px + bw, yy + 34], outline=DIM)
    dr.rectangle([px, yy + 24, px + bw * min(rows, k) / k, yy + 34], fill=WIRE_ON)
    yy += 60
    dr.text((px, yy), "règle : la case (r, j) est le", font=f_sm, fill=DIM)
    dr.text((px, yy + 16), "seul voisin de (r-1, j) qui", font=f_sm, fill=DIM)
    dr.text((px, yy + 32), "n'est ni (r-2, j) ni (r-1, j±1)", font=f_sm, fill=DIM)
    yy += 66
    if show_center:
        dr.text((px, yy), f"partie 1 : centre ({k // 2}, {k // 2})", font=f_txt, fill=OKC)
        dr.text((px, yy + 20), f"           = lumière {P1}", font=f_txt, fill=OKC)
    yy += 52
    if alpha is not None:
        a, b, c, d = MAT
        dr.text((px, yy), "orientation :", font=f_txt, fill=FG)
        dr.text((px, yy + 20), f"[{a:2d} {b:2d}] · (x, y) + ({TR[0]}, {TR[1]})", font=f_sm, fill=FG)
        dr.text((px, yy + 36), f"[{c:2d} {d:2d}]", font=f_sm, fill=FG)
        if show_p2:
            dr.text((px, yy + 62), f"partie 2 : 2026 en {P2}", font=f_txt, fill=HOT)
    return im


frames, durs = [], []
def add(im, ms):
    frames.append(im); durs.append(ms)

add(frame(0, "le manuel : qui est relié à qui (positions au hasard)"), 1600)
STEP = 3
r = 0
while r < k:
    new = set(range(r, min(k, r + STEP)))
    cap = ("rangée 0 : un coin, puis le long du bord" if r == 0 else
           f"rangées {r} à {min(k, r + STEP) - 1} : déduites de la rangée du dessus")
    add(frame(r + STEP, cap, glow=new, ease=0.5), 90)
    add(frame(r + STEP, cap, glow=new, ease=1.0), 160)
    r += STEP
add(frame(k, f"grille dépliée : {k} × {k}, chaque case vérifiée"), 1200)
add(frame(k, "partie 1 : la lumière au centre exact", show_center=True), 2400)
for i in range(1, 13):
    al = i / 12
    add(frame(k, "partie 2 : rotation / réflexion, puis translation", alpha=al, show_center=True), 110)
last = frame(k, "partie 2 : 1, 2, 3 sur leurs cibles · on lit la lumière 2026", alpha=1.0, show_center=True, show_p2=True)
add(last, 4500)
pal = [im.quantize(colors=64, method=Image.Quantize.MEDIANCUT) for im in frames]
pal[0].save(os.path.join(HERE, "jour06.gif"), save_all=True, append_images=pal[1:], duration=durs,
            loop=0, optimize=True)
last.save(os.path.join(HERE, "jour06-apercu.png"), optimize=True)
print(f"{len(frames)} images ; k = {k} ; matrice {MAT}, translation {TR} ; P1 {P1} ; P2 {P2}")
