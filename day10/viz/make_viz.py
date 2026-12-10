#!/usr/bin/env python3
"""Animation du jour 10 : les robots sur le lac gelé.

1. Le premier exemple de l'énoncé (3 robots, 3 abris). Partie 1 : chaque robot va seul à un abri par son plus
   court chemin (28 instructions au total). Partie 2 : la diffusion, une seule suite de 21 instructions
   envoyée à tous (les robots bloqués par un mur ne bougent pas, d'où la glace : on glisse contre les murs).
2. Le vrai input : les 5 régions (4, 12, 5, 3 et 2 robots) avec les chemins de la partie 1, puis la diffusion
   rejouée sur la région 3 (3 robots, 83 instructions) et sur la région 4 (2 robots dans de grands labyrinthes,
   493 instructions).
Les suites d'instructions viennent d'un parcours en largeur sur les états joints (indépendant de l'A* de best.py) ;
le script vérifie leur longueur contre best.py, et les produits (exemple : 48384 / 11424, input : les deux réponses).
Usage : python3 viz/make_viz.py [input.txt]   → viz/jour10.gif et viz/jour10-apercu.png
"""
import os, sys
from collections import deque
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import best  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
TEXT = open(path).read()
EXAMPLE_PATH = os.path.join(HERE, "..", "example.txt")
EXAMPLE = open(EXAMPLE_PATH).read() if os.path.exists(EXAMPLE_PATH) else None
if EXAMPLE is None:                       # exemple de l'énoncé (non publié sur GitHub : recopié ici, une région)
    EXAMPLE = ("###################\n#@#...#@....#@....#\n#.#.#.#.###.#.#####\n#...#.#.#.#.#.#...#\n"
               "#.#####.#.#.#.#.#.#\n#....S#...#S#...#S#\n###################\n")

W, H = 960, 540
BG, FG, DIM = (16, 22, 38), (225, 230, 240), (110, 120, 145)
GOLD, CYAN, ROSE, GREEN, WALL = (255, 200, 60), (90, 200, 255), (255, 110, 140), (120, 220, 140), (44, 62, 96)
ICE = (24, 36, 62)
ROBCOL = [(255, 110, 140), (90, 200, 255), (255, 200, 60), (170, 130, 255), (120, 220, 140), (255, 150, 70),
          (110, 230, 230), (240, 120, 230), (200, 220, 90), (150, 170, 255), (255, 170, 170), (170, 255, 200)]
MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
f_title, f_txt, f_small = ImageFont.truetype(SANS, 24), ImageFont.truetype(MONO, 16), ImageFont.truetype(MONO, 13)
f_big = ImageFont.truetype(SANS, 26)
ARROW = "↑↓←→"
DIRS = best.DIRS          # ((-1,0),(1,0),(0,-1),(0,1)) : haut, bas, gauche, droite


def region_data(block):
    """Grille + robots (cases absolues, table de mouvement) pour un bloc de texte."""
    g = block.split("\n"); Wd = max(map(len, g)); g = [r.ljust(Wd, "#") for r in g]
    reg = best.parse(block)[0]
    return g, reg


def joint_path(reg):
    """Plus court chemin joint (BFS, états = positions locales de tous les robots) → liste de directions."""
    n = len(reg)
    start = tuple([0] * n); goals = [set(r["goal"]) for r in reg]
    par = {start: None}; dq = deque([start])
    while dq:
        st = dq.popleft()
        if all(st[i] in goals[i] for i in range(n)): break
        for d in range(4):
            ns = tuple(reg[i]["T"][d][st[i]] for i in range(n))
            if ns not in par: par[ns] = (st, d); dq.append(ns)
    out = []
    while par[st] is not None: st, d = par[st]; out.append(d)
    return out[::-1]


def solo_path(rb):
    """Plus court chemin d'un robot seul vers l'abri le plus proche (BFS) → liste de cases locales."""
    T = rb["T"]; goal = set(rb["goal"]); par = {0: None}; dq = deque([0])
    while dq:
        x = dq.popleft()
        if x in goal: break
        for d in range(4):
            y = T[d][x]
            if y not in par: par[y] = x; dq.append(y)
    out = [x]
    while par[x] is not None: x = par[x]; out.append(x)
    return out[::-1]


def draw_region(d, g, x0, y0, cs, robots=None, trails=None, shelter_col=GREEN):
    """robots : liste de (r, c, couleur) ; trails : liste de (liste de (r, c), couleur)."""
    for r, row in enumerate(g):
        for c, ch in enumerate(row):
            x, y = x0 + c * cs, y0 + r * cs
            if ch == "#":
                d.rectangle([x, y, x + cs - 1, y + cs - 1], fill=WALL)
            else:
                d.rectangle([x, y, x + cs - 1, y + cs - 1], fill=ICE)
    for pts, col in trails or []:
        xy = [(x0 + c * cs + cs // 2, y0 + r * cs + cs // 2) for r, c in pts]
        if len(xy) > 1: d.line(xy, fill=col, width=max(1, cs // 4 + 1), joint="curve")
    for r, c, col in robots or []:
        x, y = x0 + c * cs, y0 + r * cs; m = max(1, cs // 5)
        d.ellipse([x + m, y + m, x + cs - 1 - m, y + cs - 1 - m], fill=col)
    for r, row in enumerate(g):            # les abris par-dessus : le contour vert reste visible autour d'un robot arrivé
        for c, ch in enumerate(row):
            if ch == "S":
                x, y = x0 + c * cs, y0 + r * cs; m = max(0, cs // 8)
                d.rectangle([x + m, y + m, x + cs - 1 - m, y + cs - 1 - m], outline=shelter_col, width=max(1, cs // 8))


def frame(title, sub=""):
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    d.text((24, 16), title, font=f_title, fill=GOLD)
    if sub: d.text((24, 50), sub, font=f_small, fill=DIM)
    return im, d


frames, durs = [], []


def add(im, ms):
    frames.append(im); durs.append(ms)


def pos_abs(reg, i, local):
    return reg[i]["cells"][local]


# ------------------------------------------------------------------ 1. l'exemple de l'énoncé
g, reg = region_data(EXAMPLE.strip("\n").split("\n\n")[0])
n = len(reg)
solo = [solo_path(rb) for rb in reg]
solo_len = sum(len(p) - 1 for p in solo)
seq = joint_path(reg)
assert solo_len == best.part1_region(reg) == 28 and len(seq) == best.part2_region(reg) == 21
CS = 30
EX0, EY0 = 40, 110
TXE = EX0 + len(g[0]) * CS + 40
# partie 1 : robot par robot
done = 0
trails = []
for i in range(n):
    P = solo[i]
    steps = list(range(0, len(P), max(1, len(P) // 4)))
    if steps[-1] != len(P) - 1: steps.append(len(P) - 1)
    for k in steps:
        im, d = frame("Jour 10 — Icy Expanse · partie 1 : un robot à la fois",
                      "Exemple de l'énoncé. On donne les instructions à un robot seul ; chacun va à un abri différent.")
        rob = [(*pos_abs(reg, j, solo[j][-1] if j < i else 0), ROBCOL[j]) for j in range(n) if j != i]
        cur = pos_abs(reg, i, P[k]); rob.append((cur[0], cur[1], ROBCOL[i]))
        tr = [([pos_abs(reg, j, x) for x in solo[j]], ROBCOL[j]) for j in range(i)] + [([pos_abs(reg, i, x) for x in P[:k + 1]], ROBCOL[i])]
        draw_region(d, g, EX0, EY0, CS, rob, tr)
        d.text((TXE, 120), f"robot {i + 1} / {n}", font=f_big, fill=ROBCOL[i])
        tot = sum(len(solo[j]) - 1 for j in range(i)) + k
        d.text((TXE, 170), f"instructions : {tot}", font=f_txt, fill=FG)
        d.text((TXE, 200), "(chaque robot compte ses pas)", font=f_small, fill=DIM)
        add(im, 350)
im, d = frame("Jour 10 — Icy Expanse · partie 1 : un robot à la fois", "Exemple de l'énoncé.")
draw_region(d, g, EX0, EY0, CS, [(pos_abs(reg, j, solo[j][-1])[0], pos_abs(reg, j, solo[j][-1])[1], ROBCOL[j]) for j in range(n)],
            [([pos_abs(reg, j, x) for x in solo[j]], ROBCOL[j]) for j in range(n)])
d.text((TXE, 120), f"8 + 8 + 12 = {solo_len}", font=f_big, fill=GREEN)
d.text((TXE, 170), "le minimum pour cette région ;", font=f_txt, fill=FG)
d.text((TXE, 195), "les trois régions : 28 × 36 × 48 = 48384", font=f_txt, fill=FG)
add(im, 2400)
# partie 2 : diffusion
pos = [0] * n
shown = list(range(0, len(seq) + 1, 3))
if shown[-1] != len(seq): shown.append(len(seq))
for k in shown:
    pos = [0] * n; trk = [[0] for _ in range(n)]
    for s in seq[:k]:
        pos = [reg[i]["T"][s][pos[i]] for i in range(n)]
        for i in range(n): trk[i].append(pos[i])
    im, d = frame("Partie 2 : la diffusion", "Une seule instruction à la fois, envoyée à TOUS les robots ; contre un mur, un robot ne bouge pas.")
    draw_region(d, g, EX0, EY0, CS, [(pos_abs(reg, i, pos[i])[0], pos_abs(reg, i, pos[i])[1], ROBCOL[i]) for i in range(n)],
                [([pos_abs(reg, i, x) for x in trk[i]], tuple(c // 2 for c in ROBCOL[i])) for i in range(n)])
    d.text((TXE, 120), f"instruction {k} / {len(seq)}", font=f_big, fill=FG)
    d.text((TXE, 170), "".join(ARROW[s] for s in seq[:k]) or "…", font=f_txt, fill=GOLD)
    if k == len(seq):
        d.text((TXE, 230), "tous à l'abri : 21 instructions", font=f_big, fill=GREEN)
        d.text((TXE, 280), "(contre 28 une par une ; 48384 → 11424 sur l'exemple)", font=f_small, fill=DIM)
    add(im, 500 if k < len(seq) else 2800)

# ------------------------------------------------------------------ 2. le vrai input
blocks = TEXT.strip("\n").split("\n\n")
P1, P2 = best.solve(TEXT)
real = [region_data(b) for b in blocks]
cs = 5
# aperçu des 5 régions (chemins de la partie 1)
im, d = frame("Le vrai input · partie 1", f"{len(blocks)} régions de robots, chacun dans son labyrinthe : un chemin le plus court par robot.")
# trois régions étroites empilées à gauche, les deux grandes à droite (échelle 5 pixels par tuile)
CSO = 5
xs = {0: 24, 1: 24, 2: 24}; ys = {0: 100}
ys[1] = ys[0] + len(real[0][0]) * CSO + 34
ys[2] = ys[1] + len(real[1][0]) * CSO + 34
col2 = 24 + max(len(real[i][0][0]) for i in (0, 1, 2)) * CSO + 30
xs[3] = col2; ys[3] = 100
xs[4] = col2; ys[4] = ys[3] + len(real[3][0]) * CSO + 34
for idx, (g2, reg2) in enumerate(real):
    d.text((xs[idx], ys[idx] - 18), f"région {idx + 1} : {len(reg2)} robot{'s' if len(reg2) > 1 else ''}", font=f_small, fill=DIM)
    draw_region(d, g2, xs[idx], ys[idx], CSO, None,
                [([reg2[j]["cells"][x] for x in solo_path(reg2[j])], ROBCOL[j % 12]) for j in range(len(reg2))])
d.text((24, H - 36), f"produit des 5 régions : {P1}", font=f_txt, fill=GREEN)
add(im, 3500)
PREVIEW1 = im.copy()


def broadcast_frames(idx, title, nshow, hold_label):
    g2, reg2 = real[idx]; n2 = len(reg2)
    seq2 = joint_path(reg2)
    assert len(seq2) == best.part2_region(reg2)
    c2 = min((W - 48 - 240) // len(g2[0]), (H - 120) // len(g2))
    out = []
    marks = sorted({round(len(seq2) * j / nshow) for j in range(nshow + 1)})
    for k in marks:
        pos2 = [0] * n2; trk = [[0] for _ in range(n2)]
        for s in seq2[:k]:
            pos2 = [reg2[i]["T"][s][pos2[i]] for i in range(n2)]
            for i in range(n2): trk[i].append(pos2[i])
        im, d = frame(title, "Diffusion : la même instruction pour tous les robots de la région.")
        draw_region(d, g2, 24, 90, c2, [(reg2[i]["cells"][pos2[i]][0], reg2[i]["cells"][pos2[i]][1], ROBCOL[i % 12]) for i in range(n2)],
                    [([reg2[i]["cells"][x] for x in trk[i]], tuple(c // 2 for c in ROBCOL[i % 12])) for i in range(n2)])
        tx = min(24 + len(g2[0]) * c2 + 24, W - 250)
        d.text((tx, 100), f"{k} / {len(seq2)}", font=f_big, fill=FG)
        d.text((tx, 140), "instructions", font=f_txt, fill=DIM)
        if k == len(seq2): d.text((tx, 200), hold_label, font=f_big, fill=GREEN)
        out.append((im, 450 if k < len(seq2) else 3000))
    return out, len(seq2)


b3, n3 = broadcast_frames(3, "Partie 2 · région 4 : trois robots, de grands labyrinthes", 10, "tous à l'abri !")
for im, ms in b3: add(im, ms)
b4, n4 = broadcast_frames(4, "Partie 2 · région 5 : deux robots, 1 151 cases chacun", 14, "tous à l'abri !")
for im, ms in b4: add(im, ms)
im, d = frame("Jour 10 — Icy Expanse · résultat", "Chaque produit sur les 5 régions de l'input.")
d.text((40, 120), f"partie 1 (un robot à la fois) : {P1}", font=f_big, fill=GREEN)
d.text((40, 175), f"partie 2 (diffusion)          : {P2}", font=f_big, fill=GREEN)
d.text((40, 250), "Les deux ont été acceptées par le site du premier coup.", font=f_txt, fill=FG)
add(im, 4000)

out = os.path.join(HERE, "jour10.gif")
pal = [f.convert("P", palette=Image.ADAPTIVE, colors=128) for f in frames]
pal[0].save(out, save_all=True, append_images=pal[1:], duration=durs, loop=0, optimize=True)

# ------------------------------------------------------------------ aperçu
ap = Image.new("RGB", (960, 880), BG)
d = ImageDraw.Draw(ap)
d.text((24, 14), "Jour 10 — Icy Expanse · Day 10", font=f_title, fill=GOLD)
cs_e = 22
d.text((40, 60), "Exemple, partie 1 : 8 + 8 + 12 = 28", font=f_txt, fill=FG)
draw_region(d, g, 40, 90, cs_e, [(reg[j]["cells"][solo[j][-1]][0], reg[j]["cells"][solo[j][-1]][1], ROBCOL[j]) for j in range(n)],
            [([reg[j]["cells"][x] for x in solo[j]], ROBCOL[j]) for j in range(n)])
pos = [0] * n; trk = [[0] for _ in range(n)]
for s in seq:
    pos = [reg[i]["T"][s][pos[i]] for i in range(n)]
    for i in range(n): trk[i].append(pos[i])
d.text((500, 60), "Exemple, partie 2 : 21 instructions", font=f_txt, fill=FG)
draw_region(d, g, 500, 90, cs_e, [(reg[i]["cells"][pos[i]][0], reg[i]["cells"][pos[i]][1], ROBCOL[i]) for i in range(n)],
            [([reg[i]["cells"][x] for x in trk[i]], tuple(c // 2 for c in ROBCOL[i])) for i in range(n)])
# vrai input : région 4 (partie 1 en haut), région 5 diffusion en bas
g3, reg3 = real[3]; g4, reg4 = real[4]
d.text((40, 250), f"Vrai input, partie 1 : {P1}  (région 4 : chemins les plus courts)", font=f_txt, fill=FG)
draw_region(d, g3, 40, 280, 9, None, [([reg3[j]["cells"][x] for x in solo_path(reg3[j])], ROBCOL[j]) for j in range(len(reg3))])
d.text((40, 450), f"Vrai input, partie 2 : {P2}  (région 5 : {n4} instructions, 2 robots)", font=f_txt, fill=FG)
seq4 = joint_path(reg4); n4r = len(reg4)
pos4 = [0] * n4r; trk4 = [[0] for _ in range(n4r)]
for s in seq4:
    pos4 = [reg4[i]["T"][s][pos4[i]] for i in range(n4r)]
    for i in range(n4r): trk4[i].append(pos4[i])
draw_region(d, g4, 40, 480, 7, [(reg4[i]["cells"][pos4[i]][0], reg4[i]["cells"][pos4[i]][1], ROBCOL[i]) for i in range(n4r)],
            [([reg4[i]["cells"][x] for x in trk4[i]], tuple(c * 2 // 3 for c in ROBCOL[i])) for i in range(n4r)])
d.text((40, 830), "cercle = robot · carré vert = abri · trait = chemin parcouru · bleu acier = cristaux (#) · bleu nuit = glace",
       font=f_small, fill=DIM)
d.text((40, 850), "circle = robot · green square = shelter · line = path taken · steel blue = crystals (#) · night blue = ice",
       font=f_small, fill=DIM)
ap.save(os.path.join(HERE, "jour10-apercu.png"), optimize=True)
print(f"{out} : {len(frames)} images, {sum(durs) / 1000:.1f} s ; P1 = {P1}, P2 = {P2}")
