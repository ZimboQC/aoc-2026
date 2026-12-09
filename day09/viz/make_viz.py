#!/usr/bin/env python3
"""Animation du jour 9 : la déduction des traces, puis la boucle unique qui se ferme.

1. L'exemple 6 × 6 de l'énoncé : la règle « exactement 2 sur 4 », balayage par balayage (les cases
   déduites s'allument en bleu), jusqu'à la figure de l'énoncé (partie 1 : 290521) ; puis la règle
   anti-boucle complète tout (partie 2 : 662985).
2. Le vrai input (140 × 140, 3 pixels par case) : les 23 balayages de la partie 1 (16 999 cases
   connues sur 18 996), puis la partie 2 dans l'ordre réel où la propagation + anti-boucle de best.py
   fixe les 2 345 arêtes restantes, et enfin la boucle parcourue de bout en bout (dégradé de couleur)
   jusqu'à ce qu'elle se referme.
Le script recalcule tout avec best.py et vérifie les deux réponses (exemple et input).
Usage : python3 viz/make_viz.py [input.txt]   → viz/jour09.gif et viz/jour09-apercu.png
"""
import colorsys, os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import best  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
TEXT = open(path).read()
EXAMPLE = "...#..\n......\nF...F.\nL..7..\n......\n...#..\n"   # le petit exemple de l'énoncé

W, H = 960, 540
BG, FG, DIM = (16, 22, 38), (225, 230, 240), (110, 120, 145)
GOLD, CYAN, ROSE, GREEN, WALL = (255, 200, 60), (90, 200, 255), (255, 110, 140), (120, 220, 140), (70, 52, 60)
MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
f_title, f_txt, f_small = ImageFont.truetype(SANS, 24), ImageFont.truetype(MONO, 16), ImageFont.truetype(MONO, 13)
f_big = ImageFont.truetype(SANS, 26)


class Log(list):
    """Liste d'états d'arêtes qui note l'ordre des changements (pour animer la propagation)."""
    def __init__(self, it):
        super().__init__(it); self.order = []

    def __setitem__(self, i, v):
        if self[i] == -1 and v != -1: self.order.append(i)
        super().__setitem__(i, v)


def sweeps(b):
    """Partie 1 en balayages simultanés (Jacobi) : liste des états après chaque balayage."""
    st = b.initial(); out = [st[:]]
    while True:
        new = st[:]; ch = False
        for p in range(b.N):
            if not b.open[p]: continue
            xs = [x for x in b.inc[p] if x >= 0]
            on = sum(st[x] == 1 for x in xs); un = sum(st[x] == -1 for x in xs)
            if un and (on == 2 or on + un == 2):
                for x in xs:
                    if st[x] == -1: new[x] = 0 if on == 2 else 1; ch = True
        if not ch: return out
        st = new; out.append(st[:])


def part2_order(b, st1):
    """Partie 2 à partir du point fixe de la partie 1 : ordre réel des arêtes fixées par best.py."""
    st = Log(st1)
    q = b.known(st)
    assert b.propagate(st, q, [list(range(b.N)), 0])
    assert all(v >= 0 for v in st), "la propagation seule ne suffit pas sur ce plan"
    return st, st.order


def mask(b, st, p):
    return sum(1 << k for k, x in enumerate(b.inc[p]) if x >= 0 and st[x] == 1)


def known(b, st, p):
    return bin(mask(b, st, p)).count("1") == 2


def cycle_order(b, st):
    """Les cases dans l'ordre de la boucle (pour le dégradé)."""
    start = next(p for p in range(b.N) if b.open[p])
    order, prev, cur = [start], -1, start
    while True:
        nxt = None
        for k, x in enumerate(b.inc[cur]):
            if x >= 0 and st[x] == 1:
                q = cur + (-b.C, 1, b.C, -1)[k]
                if q != prev: nxt = q; break
        if nxt == start or nxt is None: break
        order.append(nxt); prev, cur = cur, nxt
    return order


DIRS = [(0, -1), (1, 0), (0, 1), (-1, 0)]


def draw_board(d, b, st, x0, y0, cs, colors, line=2):
    """Dessine la grille : traces (couleur par case), # en bloc, inconnues en point."""
    for p in range(b.N):
        r, c = divmod(p, b.C)
        x, y = x0 + c * cs, y0 + r * cs
        cx, cy = x + cs // 2, y + cs // 2
        if not b.open[p]:
            d.rectangle([x + 1, y + 1, x + cs - 2, y + cs - 2] if cs > 4 else [x, y, x + cs - 1, y + cs - 1], fill=WALL)
            continue
        col = colors(p)
        m = mask(b, st, p)
        if bin(m).count("1") == 2:
            for k in range(4):
                if m >> k & 1:
                    dx, dy = DIRS[k]
                    ex, ey = cx + dx * (cs // 2), cy + dy * (cs // 2)
                    d.line([cx, cy, ex, ey], fill=col, width=line)
        else:
            if cs > 4:
                d.ellipse([cx - 2, cy - 2, cx + 2, cy + 2], fill=DIM)
            else:
                d.point((cx, cy), fill=(60, 66, 90))


def frame(title, sub=""):
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    d.text((24, 16), title, font=f_title, fill=GOLD)
    if sub: d.text((24, 50), sub, font=f_small, fill=DIM)
    return im, d


frames, durs = [], []


def add(im, ms):
    frames.append(im); durs.append(ms)


# ---------- 1. l'exemple de l'énoncé
be = best.Board(EXAMPLE)
ex_sw = sweeps(be)
ex_p1 = be.score(ex_sw[-1], only_known=True)
assert ex_p1 == 290521 == be.part1()
ex_intact = {p for p in range(be.N) if be.grid[p] in best.SHAPE}
ex_st2, ex_ord = part2_order(be, ex_sw[-1])
ex_p2 = be.score(ex_st2)
assert ex_p2 == 662985 == be.part2()
CS = 56
EX0, EY0 = 40, 110


def ex_colors(st_known_before):
    return lambda p: FG if p in ex_intact else (CYAN if p in st_known_before else GOLD)


for i, st in enumerate(ex_sw):
    im, d = frame("Jour 9 — Peaceful Parlor · partie 1 : déduire les traces",
                  "Exemple de l'énoncé. Règle : chaque trace connecte exactement 2 voisines, qui la connectent en retour.")
    draw_board(d, be, st, EX0, EY0, CS, lambda p: FG if p in ex_intact else CYAN, line=5)
    kn = sum(known(be, st, p) for p in range(be.N) if be.open[p])
    tx = 420
    d.text((tx, 120), f"balayage {i} / {len(ex_sw) - 1}", font=f_big, fill=FG)
    d.text((tx, 170), "2 arêtes posées    → les autres sont coupées", font=f_txt, fill=DIM)
    d.text((tx, 195), "2 arêtes possibles → elles sont posées", font=f_txt, fill=DIM)
    d.text((tx, 240), f"cases connues : {kn} / {be.ncell}", font=f_txt, fill=FG)
    d.text((tx, 265), "blanc = intacte · bleu = déduite", font=f_small, fill=DIM)
    if i == len(ex_sw) - 1:
        d.text((tx, 320), f"partie 1 : {ex_p1}", font=f_big, fill=GREEN)
        d.text((tx, 360), "(la figure de l'énoncé, à la case près)", font=f_small, fill=DIM)
    add(im, 900 if i < len(ex_sw) - 1 else 2200)

kn1 = {p for p in range(be.N) if known(be, ex_sw[-1], p)}
im, d = frame("Partie 2 : une seule boucle qui passe partout",
              "Règle de plus : interdit de fermer une petite boucle avant d'avoir couvert toutes les cases.")
draw_board(d, be, ex_st2, EX0, EY0, CS, lambda p: FG if p in ex_intact else (CYAN if p in kn1 else GOLD), line=5)
d.text((420, 120), "anti-boucle + même règle", font=f_big, fill=FG)
d.text((420, 170), "or = complété en partie 2", font=f_small, fill=DIM)
d.text((420, 230), f"partie 2 : {ex_p2}", font=f_big, fill=GREEN)
add(im, 2600)

# ---------- 2. le vrai input
b = best.Board(TEXT)
P1, P2 = best.solve(TEXT)
sw = sweeps(b)
assert b.score(sw[-1], only_known=True) == P1
st2, order = part2_order(b, sw[-1])
assert b.score(st2) == P2
intact = {p for p in range(b.N) if b.grid[p] in best.SHAPE}
cs = 3
X0, Y0 = 24, 92
TX = X0 + b.C * cs + 30


def panel(title, sub, st, colors, lines):
    im, d = frame(title, sub)
    draw_board(d, b, st, X0, Y0, cs, colors, line=1)
    y = 110
    for txt, font, col in lines:
        d.text((TX, y), txt, font=font, fill=col); y += 34 if font is f_big else 24
    return im


for i, st in enumerate(sw):
    if i not in (0, 1, 2, 3, 4, 6, 8, 11, 15, 19) and i != len(sw) - 1: continue
    kn = sum(known(b, st, p) for p in range(b.N) if b.open[p])
    last = i == len(sw) - 1
    lines = [(f"balayage {i} / {len(sw) - 1}", f_big, FG),
             (f"cases connues : {kn:,} / {b.ncell:,}".replace(",", " "), f_txt, FG),
             ("blanc = intacte · bleu = déduite", f_small, DIM),
             ("rouge sombre = obstruction (#)", f_small, DIM)]
    if last:
        lines += [("", f_small, DIM), (f"partie 1 : {P1}", f_big, GREEN),
                  (f"{b.ncell - kn:,} cases restent ambiguës".replace(",", " "), f_small, DIM)]
    add(panel("Le vrai plan · partie 1", "140 × 140 cases, 3 pixels par case. Même règle, balayage par balayage.",
              st, lambda p: FG if p in intact else CYAN, lines), 500 if not last else 2400)

known1 = {p for p in range(b.N) if known(b, sw[-1], p)}
nfr = 8
for j in range(1, nfr + 1):
    cut = len(order) * j // nfr
    st = sw[-1][:]
    for e in order[:cut]: st[e] = st2[e]
    add(panel("Partie 2 : propagation + anti-boucle", "Ordre réel où best.py fixe les arêtes restantes ; aucune supposition.",
              st, lambda p: (120, 125, 140) if p in intact else ((45, 95, 135) if p in known1 else GOLD),
              [(f"arêtes fixées : {cut:,} / {len(order):,}".replace(",", " "), f_big, FG),
               ("or = complété en partie 2", f_small, DIM),
               ("(partie 1 assombrie pour qu'on voie l'or)", f_small, DIM),
               ("nœuds de recherche : 1 (aucun retour arrière)", f_small, DIM)]), 450)

cyc = cycle_order(b, st2)
assert len(cyc) == b.ncell
pos = {p: i for i, p in enumerate(cyc)}


def hue(i):
    r, g, bb = colorsys.hsv_to_rgb((i / len(cyc)) * 0.85, 0.75, 1.0)
    return int(r * 255), int(g * 255), int(bb * 255)


NG = 10
for j in range(1, NG + 1):
    lim = len(cyc) * j // NG
    last = j == NG
    add(panel("La boucle, de bout en bout", "Une seule boucle passe par les 18 996 cases non-# ; on la parcourt en couleur.",
              st2, lambda p: hue(pos[p]) if pos[p] < lim else (55, 60, 80),
              [(f"{lim:,} / {len(cyc):,} cases".replace(",", " "), f_big, FG)]
              + ([("", f_small, DIM), ("la boucle se referme !", f_big, GOLD),
                  (f"partie 1 : {P1}", f_txt, GREEN), (f"partie 2 : {P2}", f_txt, GREEN)] if last else [])),
        450 if not last else 4000)

out = os.path.join(HERE, "jour09.gif")
pal = [f.convert("P", palette=Image.ADAPTIVE, colors=128) for f in frames]
pal[0].save(out, save_all=True, append_images=pal[1:], duration=durs, loop=0, optimize=True)

# ---------- aperçu : exemple (P1, P2) en haut, vrai plan (P1, boucle) en bas
ap = Image.new("RGB", (960, 880), BG)
d = ImageDraw.Draw(ap)
d.text((24, 14), "Jour 9 — Peaceful Parlor · Day 9", font=f_title, fill=GOLD)
cs_e = 44
d.text((40, 60), f"Exemple, partie 1 : {ex_p1}", font=f_txt, fill=FG)
draw_board(d, be, ex_sw[-1], 40, 90, cs_e, lambda p: FG if p in ex_intact else CYAN, line=4)
d.text((520, 60), f"Exemple, partie 2 : {ex_p2}", font=f_txt, fill=FG)
draw_board(d, be, ex_st2, 520, 90, cs_e, lambda p: FG if p in ex_intact else (CYAN if p in kn1 else GOLD), line=4)
d.text((40, 370), f"Vrai plan, partie 1 : {P1}", font=f_txt, fill=FG)
draw_board(d, b, sw[-1], 40, 400, cs, lambda p: FG if p in intact else CYAN, line=1)
d.text((500, 370), f"Vrai plan, partie 2 : {P2}", font=f_txt, fill=FG)
draw_board(d, b, st2, 500, 400, cs, lambda p: hue(pos[p]), line=1)
d.text((40, 830), "blanc = intacte · bleu = déduite (partie 1) · or = complétée (partie 2) · dégradé = ordre le long de la boucle",
       font=f_small, fill=DIM)
d.text((40, 850), "white = intact · blue = deduced (part 1) · gold = completed (part 2) · gradient = order along the loop",
       font=f_small, fill=DIM)
ap.save(os.path.join(HERE, "jour09-apercu.png"), optimize=True)
print(f"{out} : {len(frames)} images, {sum(durs) / 1000:.1f} s ; P1 = {P1}, P2 = {P2}")
