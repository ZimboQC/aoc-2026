#!/usr/bin/env python3
"""Animation du jour 5 : le parcours en largeur (BFS) des valeurs du micro-ondes.

Les 10 000 valeurs possibles de l'écran (0..9999) forment une grille 100 × 100 :
la valeur v est dans la rangée v // 100, la colonne v % 100 (0 en haut à gauche, 9999 en bas à
droite). On part de 0 ; à chaque couche du BFS, les valeurs atteintes pour la première fois en
une pression de plus s'allument (en blanc, puis dans la couleur de leur couche). Les couches 0 à 3
sont la partie 1 (au plus trois pressions) ; quand plus rien ne s'allume, la somme des cases
allumées est la réponse de la partie 2. Les cases restées noires sont inatteignables.

À droite : l'écran du micro-ondes affiche la plus grande valeur de la nouvelle couche (et le
nombre minimal de pressions pour l'atteindre), puis l'histogramme des couches. Le script vérifie
qu'il retrouve les réponses de best.py.

Choix de publication : la liste des boutons, c'est tout l'input ; elle n'est ni dessinée ni
écrite (ni le chemin de boutons vers une valeur). Seuls les résultats du parcours sont montrés.
"""
import colorsys, os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import re  # noqa: E402
from best import make, solve  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
text = open(path).read()
names = re.findall(r"\[([^\]]+)\]", text)
fs = [make(b) for b in names]
P1, P2 = solve(text)

# BFS avec couches
layer = [-1] * 10000
layer[0] = 0; layers = [[0]]
while True:
    nx = []
    for v in layers[-1]:
        for f in fs:
            w = f(v)
            if w <= 9999 and layer[w] < 0:
                layer[w] = len(layers); nx.append(w)
    if not nx:
        break
    layers.append(nx)
assert sum(sum(L) for L in layers) == P2, "la grille ne retrouve pas la partie 2"
assert sum(sum(L) for L in layers[:4]) == P1, "les couches 0 à 3 ne retrouvent pas la partie 1"
D = len(layers)
reach = sum(len(L) for L in layers)


BG, FG, DIM, OKC, HOT = (16, 20, 30), (225, 230, 240), (120, 128, 145), (90, 220, 140), (255, 250, 235)
OFF = (30, 34, 46)
def lcol(d):  # couleur de la couche d : du bleu au rouge en passant par le vert et le jaune
    r, g, b = colorsys.hsv_to_rgb(0.62 - 0.62 * d / max(1, D - 1), 0.75, 0.95)
    return int(r * 255), int(g * 255), int(b * 255)

WPX, HPX, M, C = 900, 600, 20, 5
GX, GY = M, 70
mono = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
monob = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
f_title, f_txt, f_sm = ImageFont.truetype(monob, 19), ImageFont.truetype(mono, 14), ImageFont.truetype(mono, 12)
f_lcd = ImageFont.truetype(monob, 54)


def frame(upto, flash, caption, show_v=None):
    im = Image.new("RGB", (WPX, HPX), BG); d = ImageDraw.Draw(im)
    d.text((M, 12), "Advent of Code 2026 · Jour 5 — Rhythmic Factory", font=f_title, fill=OKC)
    d.text((M, 40), caption, font=f_txt, fill=FG)
    for v in range(10000):
        L = layer[v]
        if 0 <= L <= upto:
            c = HOT if (flash and L == upto) else lcol(L)
        else:
            c = OFF
        x, y = GX + (v % 100) * C, GY + (v // 100) * C
        d.rectangle([x, y, x + C - 2, y + C - 2], fill=c)
    d.text((GX, GY + 100 * C + 6), "0", font=f_sm, fill=DIM)
    d.text((GX + 100 * C, GY + 100 * C + 6), "9999", font=f_sm, fill=DIM, anchor="ra")
    # panneau de droite
    px = GX + 100 * C + 24
    d.text((px, GY), f"{len(names)} boutons · départ : 0", font=f_txt, fill=DIM)
    d.text((px, GY + 20), "grille : valeur v en (v % 100, v // 100)", font=f_sm, fill=DIM)
    # écran du micro-ondes
    sy = GY + 70
    d.rounded_rectangle([px, sy, WPX - M, sy + 120], 10, fill=(40, 44, 56), outline=(90, 96, 110), width=2)
    d.rounded_rectangle([px + 14, sy + 14, WPX - M - 14, sy + 80], 6, fill=(12, 26, 18))
    val = show_v if show_v is not None else 0
    d.text((WPX - M - 26, sy + 47), f"{val:>4d}", font=f_lcd, fill=(110, 255, 160), anchor="rm")
    d.text((px + 14, sy + 92), f"atteinte en {layer[val]} pression(s) au mieux", font=f_sm, fill=FG)
    # histogramme des couches
    hy, hh = sy + 150, 170
    big = max(len(L) for L in layers)
    bw = (WPX - M - px) / D
    for k, L in enumerate(layers):
        h = hh * len(L) / big
        x0 = px + k * bw
        c = (HOT if (flash and k == upto) else lcol(k)) if k <= upto else OFF
        d.rectangle([x0 + 1, hy + hh - h, x0 + bw - 2, hy + hh], fill=c)
        d.text((x0 + bw / 2, hy + hh + 4), str(k), font=f_sm, fill=DIM, anchor="ma")
    d.text((px, hy - 20), "nouvelles valeurs par couche", font=f_sm, fill=DIM)
    lit = sum(len(L) for L in layers[:upto + 1]); s = sum(sum(L) for L in layers[:upto + 1])
    d.text((px, hy + hh + 26), f"pressions : {upto}", font=f_txt, fill=FG)
    d.text((px, hy + hh + 46), f"allumées : {lit:>5d} / 10000", font=f_txt, fill=FG)
    d.text((px, hy + hh + 66), f"somme    : {s:,}".replace(",", " "), font=f_txt, fill=FG)
    if upto >= 3:
        d.text((px, hy + hh + 92), f"partie 1 (≤ 3 pressions) : {P1}", font=f_txt, fill=lcol(3))
    if upto == D - 1 and not flash:
        d.text((px, hy + hh + 112), f"partie 2 : {P2}", font=f_txt, fill=OKC)
    return im


g, durs = [], []
for k in range(D):
    v = max(layers[k])
    cap = ("couche 0 : l'écran montre 0" if k == 0 else
           f"couche {k} : {len(layers[k])} valeur(s) atteinte(s) pour la première fois")
    if k <= 3:
        cap += "  · partie 1"
    g.append(frame(k, True, cap, v)); durs.append(450)
    g.append(frame(k, False, cap, v)); durs.append(900 if k < D - 1 else 400)
fin = (f"plus rien de neuf : {reach} valeurs atteignables, {10000 - reach} restent noires"
       f" · somme = {P2}")
last = frame(D - 1, False, fin, max(layers[-1]))
g.append(last); durs.append(4000)
pal = [im.quantize(colors=64, method=Image.Quantize.MEDIANCUT) for im in g]
pal[0].save(os.path.join(HERE, "jour05.gif"), save_all=True, append_images=pal[1:], duration=durs,
            loop=0, optimize=True)
last.save(os.path.join(HERE, "jour05-apercu.png"), optimize=True)
print(f"{len(g)} images ; couches {[len(L) for L in layers]} ; P1 {P1} ; P2 {P2}")
