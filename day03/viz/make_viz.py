#!/usr/bin/env python3
"""Animation du jour 3 : des carrés apparaissent dans la forêt brumeuse.

D'abord les carrés alignés sur la grille (partie 1, en jaune), du plus petit au plus grand ;
puis les carrés tournés (partie 2, en cyan), classés par angle. Dernière image : le bilan en
« rose des vents » (un rayon par carré : angle de son arête, longueur = côté ; la croix jaune,
ce sont les 275 carrés alignés). Les carrés sont recalculés ici avec la même idée que best.py
(un vecteur d'arête canonique par carré) et comparés à best.py.

Choix de publication (comme au jour 2, on montre de vraies données, sans tout l'input) :
la carte n'est PAS dessinée arbre par arbre. Les arbres sont noyés dans un brouillard flou
(densité lissée). À chaque image, seuls les 3 derniers carrés trouvés sont nets, avec leurs
coins ; les précédents restent en lueur floue. Le script affiche la part des arbres montrés
nettement sur toute l'animation (environ un tiers) : pas assez pour reconstruire l'input.
"""
import math, os, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from best import parse, solve  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
rows = parse(open(path).read())
H, W = len(rows), max(len(r) for r in rows)
T = [(i, j) for i, r in enumerate(rows) for j, c in enumerate(r) if c == "#"]
S = set(T)

# --- les carrés : (p, v) avec v = (a, b), a > 0, b ≥ 0 ; coins p, p+v, p+v+rot(v), p+rot(v)
squares = []
for (i, j) in T:
    for (k, l) in T:
        a, b = k - i, l - j
        if a > 0 and b >= 0 and (k - b, l + a) in S and (i - b, j + a) in S:
            squares.append(((i, j), (k, l), (k - b, l + a), (i - b, j + a), a, b))
aligned = sorted((s for s in squares if s[5] == 0), key=lambda s: (s[4], s[0]))
rotated = sorted((s for s in squares if s[5] != 0), key=lambda s: (math.atan2(s[5], s[4]), s[4] ** 2 + s[5] ** 2))
p1, p2 = solve(rows)
assert (len(aligned), len(squares)) == (p1, p2), "la viz et best.py ne s'entendent pas"

# --- dessin
CELL = 4
M = 18                              # marge autour de la carte
TOP = 70                            # bandeau du haut
WPX, HPX = W * CELL + 2 * M, H * CELL + TOP + M + 40
BG = (12, 20, 18)
GOLD, CYAN, GREEN, FG = (255, 214, 90), (90, 220, 255), (0, 204, 0), (205, 210, 205)
mono = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
monob = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
f_title = ImageFont.truetype(monob, 17)
f_txt = ImageFont.truetype(mono, 13)

def xy(i, j):
    return (M + j * CELL + CELL / 2, TOP + i * CELL + CELL / 2)

# brouillard : densité d'arbres très lissée (aucune position exacte), plus un bruit qui dérive
dens = Image.new("L", (W * CELL, H * CELL), 0)
dd = ImageDraw.Draw(dens)
for (i, j) in T:
    dd.ellipse([j * CELL - 2, i * CELL - 2, j * CELL + CELL + 2, i * CELL + CELL + 2], fill=255)
dens = dens.filter(ImageFilter.GaussianBlur(9))
rnd = random.Random(3)
noise = Image.new("L", (W * CELL // 8 + 4, H * CELL // 8 + 4))
noise.putdata([rnd.randint(0, 255) for _ in range(noise.width * noise.height)])
noise = noise.resize((noise.width * 8, noise.height * 8), Image.BICUBIC).filter(ImageFilter.GaussianBlur(10))

def background(t, fog_level):
    base = Image.new("RGB", (WPX, HPX), BG)
    forest = Image.new("RGB", dens.size, (34, 70, 46))
    base.paste(forest, (M, TOP), dens.point(lambda v: int(v * 0.85)))
    off = min(t, 5) * 4                # la brume dérive au début, puis reste fixe (GIF plus léger)
    fog = noise.crop((off, off // 2, off + W * CELL, off // 2 + H * CELL))
    fogc = Image.new("RGB", fog.size, (150, 165, 160))
    base.paste(fogc, (M, TOP), fog.point(lambda v: int(v * fog_level)))
    return base

K = 3                               # carrés nets par image (les plus récents)
TRAIL = 12                          # quelques carrés précédents gardés en lueur floue
revealed = set()                    # arbres montrés nettement, sur toute l'animation

def glow(shown):
    """Les carrés déjà trouvés, en lueur floue : on voit la toile, pas les positions exactes."""
    g = Image.new("RGBA", (WPX, HPX), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for s in shown:
        col = GOLD if s[5] == 0 else CYAN
        pts = [xy(*c) for c in s[:4]]
        d.line(pts + [pts[0]], fill=col + (90,), width=1)
    return g.filter(ImageFilter.GaussianBlur(1.5))

def fan(im):
    """Bilan sans positions : chaque carré devient un rayon (angle de son arête, longueur = côté)."""
    g = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    cx, cy = M + W * CELL / 2, TOP + H * CELL / 2
    big = max(math.hypot(s[4], s[5]) for s in squares)
    for s in sorted(squares, key=lambda s: s[5] == 0):   # les alignés en dernier, par-dessus
        ang = math.atan2(s[5], s[4])                   # 0 = aligné, vers π/2 = presque aligné aussi
        r = (H * CELL / 2 - 12) * math.hypot(s[4], s[5]) / big
        col = GOLD if s[5] == 0 else CYAN
        for q in range(4):                             # les 4 arêtes du carré : symétrie d'ordre 4
            a = ang + q * math.pi / 2 - math.pi / 2
            d.line([(cx, cy), (cx + r * math.cos(a), cy + r * math.sin(a))],
                   fill=col + ((255,) if s[5] == 0 else (70,)), width=3 if s[5] == 0 else 1)
    im.alpha_composite(g)
    ImageDraw.Draw(im).text((cx, TOP + H * CELL - 8), "chaque rayon = un carré : angle de l'arête, longueur = côté",
                            font=f_txt, fill=FG, anchor="md")

def frame(n_al, n_rot, t, fog_level, caption, bright=None, final=False):
    im = background(t, fog_level).convert("RGBA")
    if final:
        fan(im)
    shown = aligned[:n_al] + rotated[:n_rot]
    if bright is None:
        bright = (rotated[max(0, n_rot - K):n_rot] if n_rot else aligned[max(0, n_al - K):n_al])
    old = [] if final else [s for s in shown if all(s is not b for b in bright)][-TRAIL:]
    if old:
        im.alpha_composite(glow(old))
    d = ImageDraw.Draw(im, "RGBA")
    for s in bright:
        col = GOLD if s[5] == 0 else CYAN
        pts = [xy(*c) for c in s[:4]]
        d.line(pts + [pts[0]], fill=col + (255,), width=3)
        for (i, j) in s[:4]:
            revealed.add((i, j))
            x, y = xy(i, j)
            d.polygon([(x, y - 5), (x - 4, y + 3), (x + 4, y + 3)], fill=(90, 240, 120, 255))
    d.text((M, 10), "Advent of Code 2026 · Jour 3 — Foggy Forest", font=f_title, fill=GREEN)
    d.text((M, 36), caption, font=f_txt, fill=FG)
    by = TOP + H * CELL + 10
    d.text((M, by), f"alignés (partie 1) : {n_al:>3}/{len(aligned)}", font=f_txt, fill=GOLD)
    d.text((WPX - M, by), f"tournés : {n_rot:>3}/{len(rotated)}", font=f_txt, fill=CYAN, anchor="ra")
    d.text((M, by + 18), f"total (partie 2) : {n_al + n_rot:>3}/{len(squares)}", font=f_txt, fill=FG)
    return im.convert("RGB")

frames, durs = [], []
t = 0
for k in range(5):                                     # la brume se lève un peu
    frames.append(frame(0, 0, t, 0.95 - 0.08 * k, "Une forêt dans la brume… des arbres plantés en carré ?")); durs.append(260); t += 1
steps = sorted(set([1, 2, 3, 5, 8, 12, 18, 26, 36] + list(range(50, len(aligned), 30)) + [len(aligned)]))
for n in steps:
    frames.append(frame(n, 0, t, 0.55, "Partie 1 : carrés alignés, du plus petit au plus grand")); durs.append(200); t += 1
durs[-1] = 1400
steps = sorted(set(list(range(3, 40, 6)) + list(range(40, len(rotated), 26)) + [len(rotated)]))
for n in steps:
    frames.append(frame(len(aligned), n, t, 0.55, "Partie 2 : on tourne le carré (classés par angle)")); durs.append(170); t += 1
frames.append(frame(len(aligned), len(rotated), t, 0.5,
                    f"{len(aligned)} alignés + {len(rotated)} tournés = {len(squares)} carrés", bright=[], final=True)); durs.append(4000)
n_revealed = len(revealed)

# palette : 28 teintes de brume tirées de plusieurs images + les couleurs vives posées à la main
# (sinon la quantification les noie dans le gris et les carrés perdent leur couleur)
sample = frames[::6] + [frames[-1]]
sheet = Image.new("RGB", (WPX, HPX * len(sample)))
for k, f in enumerate(sample):
    sheet.paste(f, (0, HPX * k))
fogpal = sheet.quantize(colors=28, method=Image.Quantize.MEDIANCUT).getpalette()[:28 * 3]
mist = (60, 80, 74)
vivid = [GOLD, CYAN, GREEN, FG, (90, 240, 120), BG]
for c in (GOLD, CYAN):
    for w in (0.25, 0.45, 0.65, 0.85):
        vivid.append(tuple(int(w * a + (1 - w) * b) for a, b in zip(c, mist)))
colors = fogpal + [v for c in vivid for v in c]
colors += [0] * (768 - len(colors))
pal = Image.new("P", (1, 1)); pal.putpalette(colors)
q = [f.quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
# Images delta faites à la main : un pixel inchangé depuis l'image précédente devient
# transparent (indice 255, inutilisé). Pillow recadre ensuite chaque image sur la zone qui change.
# (optimize=True ferait pareil, mais réordonne la palette et les couleurs vives glissent.)
TR = 255
d = [q[0]]
for prev, cur in zip(q, q[1:]):
    same = ImageChops.difference(prev, cur).point([255] + [0] * 255, "1")
    f = cur.copy(); f.paste(TR, mask=same); d.append(f)
d[0].save(os.path.join(HERE, "jour03.gif"), save_all=True, append_images=d[1:], duration=durs, loop=0,
          optimize=False, transparency=TR, disposal=1)
frame(len(aligned), len(rotated) // 2, 40, 0.55, "Partie 2 : on tourne le carré (classés par angle)",
      bright=rotated[len(rotated) // 2 - K:len(rotated) // 2]).save(
    os.path.join(HERE, "jour03-apercu.png"), optimize=True)
print(f"{len(frames)} images ; {len(aligned)} alignés, {len(squares)} au total ; "
      f"arbres montrés nettement : {n_revealed} sur {len(T)} ({100 * n_revealed / len(T):.0f} %)")
