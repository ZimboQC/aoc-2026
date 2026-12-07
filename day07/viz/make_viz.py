#!/usr/bin/env python3
"""Animation du jour 7 : les lieux qui apparaissent sur le plan, la pelle, puis le X sous le volcan.

1. Au départ, seules les 122 instructions « at » donnent un lieu directement : ils apparaissent.
2. Propagation (l'idée de la nuit, solve_a.py) : à chaque vague, toute équation qui n'a plus
   qu'une inconnue la fixe (« from » dans un sens ou dans l'autre, « between » par le milieu ou
   par une extrémité). 17 vagues ; la 16e pose la pelle (SHOVEL) : sa chaîne de dérivation
   s'allume. Partie 1.
3. Puis plus rien : 316 lieux connus, X toujours inconnu. Toutes les équations restantes ont au
   moins deux inconnues (X n'apparaît que dans « FRJKTS is -112,-25 from X »).
4. Élimination de Gauss (best.py) : les 296 autres lieux déterminés tombent d'un coup, par
   paquets du plus loin au plus près de X, et le X apparaît au pied du volcan. Partie 2.
Le script recalcule tout avec best.py et vérifie que la propagation et Gauss sont d'accord.
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from best import parse, solve, ORIGIN, STATS  # noqa: E402

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")
text = open(path).read()
diffs, bts = parse(text)
P1, P2 = solve(text)
names = sorted(({n for d in diffs for n in d[:2]} | {n for b in bts for n in b}) - {ORIGIN})
det = {n: tuple(map(int, r.split(","))) for n, r in zip(names, solve(text, tuple(names))) if r != "?"}
assert f"{det['SHOVEL'][0]},{det['SHOVEL'][1]}" == P1 and f"{det['X'][0]},{det['X'][1]}" == P2

# --- propagation par vagues, en retenant d'où vient chaque lieu
known, wave, src = {ORIGIN: (0, 0)}, {}, {}
w = 0
while True:
    new = {}
    for n, s, dx, dy in diffs:
        if s in known and n not in known and n not in new:
            new[n] = ((known[s][0] + dx, known[s][1] + dy), [s] if s != ORIGIN else [])
        elif n in known and s not in known and s not in new:
            new[s] = ((known[n][0] - dx, known[n][1] - dy), [n])
    for n, a, b in bts:
        u = [v for v in (n, a, b) if v not in known]
        if len(u) == 1 and u[0] not in new:
            v = u[0]
            if v == n: p = ((known[a][0] + known[b][0]) / 2, (known[a][1] + known[b][1]) / 2)
            elif v == a: p = (2 * known[n][0] - known[b][0], 2 * known[n][1] - known[b][1])
            else: p = (2 * known[n][0] - known[a][0], 2 * known[n][1] - known[a][1])
            new[v] = (p, [x for x in (n, a, b) if x != v])
    if not new:
        break
    for k, (p, s) in new.items():
        known[k] = p; wave[k] = w; src[k] = s
    w += 1
NW = w
PIVTXT = f"pivots : {STATS['pivots']} / {STATS['betweens']} équations"
assert all(det[k] == known[k] for k in wave), "propagation et Gauss en désaccord"
assert "SHOVEL" in wave and "X" not in wave
gauss = sorted((n for n in det if n not in wave), key=lambda n: -((det[n][0] - det["X"][0]) ** 2 + (det[n][1] - det["X"][1]) ** 2))
# chaîne de dérivation de la pelle
chain, todo = set(), ["SHOVEL"]
while todo:
    v = todo.pop()
    if v in chain: continue
    chain.add(v); todo += src.get(v, [])

BG, FG, DIM, OKC = (18, 16, 22), (232, 228, 222), (125, 118, 112), (110, 225, 150)
LAVA, LAVA2, ROCK, GOLD, RED = (255, 110, 40), (255, 190, 70), (70, 58, 56), (255, 214, 90), (255, 90, 90)
WAVEC = (150, 190, 255)
WPX, HPX, MG = 900, 600, 20
AX, AY, AW = MG + 34, 74, 500
mono = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
monob = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
f_title, f_txt, f_sm = ImageFont.truetype(monob, 19), ImageFont.truetype(mono, 14), ImageFont.truetype(mono, 12)
xs = [p[0] for p in det.values()]; ys = [p[1] for p in det.values()]
lo, hi = min(min(xs), min(ys)) - 400, max(max(xs), max(ys)) + 400


def scr(p):
    return AX + (p[0] - lo) / (hi - lo) * AW, AY + AW - (p[1] - lo) / (hi - lo) * AW


def volcano(dr, x, y, glow):
    """Volcan dont le pied est en (x, y) (le X est enfoui dessous)."""
    dr.polygon([(x - 46, y + 4), (x - 10, y - 52), (x + 10, y - 52), (x + 46, y + 4)], fill=ROCK, outline=(110, 90, 85))
    dr.polygon([(x - 10, y - 52), (x - 4, y - 30), (x + 2, y - 44), (x + 6, y - 26), (x + 10, y - 52)], fill=LAVA)
    for i in range(3):
        r = 6 + i * 5 + glow
        dr.ellipse([x - r, y - 60 - r - i * 10, x + r, y - 60 + r - i * 10], outline=(90 + 30 * i, 80, 80))


def xmark(dr, x, y, col=RED, s=8):
    dr.line([x - s, y - s, x + s, y + s], fill=col, width=4); dr.line([x - s, y + s, x + s, y - s], fill=col, width=4)


def shovel(dr, x, y):
    dr.line([x + 4, y - 4, x + 20, y - 20], fill=(200, 160, 110), width=3)
    dr.polygon([(x + 6, y - 2), (x - 4, y + 8), (x - 9, y + 3), (x + 1, y - 7)], fill=GOLD)


def frame(caption, shown, hot=(), show_chain=False, show_shovel=False, show_x=False, stuck=False, glow=0,
          counter=None, gauss_n=0):
    im = Image.new("RGB", (WPX, HPX), BG); dr = ImageDraw.Draw(im)
    dr.text((MG, 12), "Advent of Code 2026 · Jour 7 — Lava Flows", font=f_title, fill=LAVA2)
    dr.text((MG, 40), caption, font=f_txt, fill=FG)
    dr.rectangle([AX, AY, AX + AW, AY + AW], outline=(60, 52, 56))
    for g in range(0, 18001, 3000):
        if lo <= g <= hi:
            x, _ = scr((g, lo)); dr.text((x, AY + AW + 4), str(g), font=f_sm, fill=DIM, anchor="ma")
            _, y = scr((lo, g)); dr.text((AX - 4, y), str(g), font=f_sm, fill=DIM, anchor="rm")
    if show_x:
        volcano(dr, *scr(det["X"]), glow)
    if show_chain:
        for v in chain:
            for s in src.get(v, []):
                dr.line([scr(det[v]), scr(det[s])], fill=(150, 120, 50), width=1)
    for n in shown:
        x, y = scr(det[n])
        if n in hot: c, r = (WAVEC if n in wave else LAVA2), 3
        elif n in wave: c, r = ((GOLD if n in chain and show_chain else (120, 140, 170))), 2
        else: c, r = (200, 120, 80), 2
        dr.ellipse([x - r, y - r, x + r, y + r], fill=c)
    if show_shovel:
        shovel(dr, *scr(det["SHOVEL"]))
    if show_x:
        xmark(dr, *scr(det["X"]))
    px, yy = AX + AW + 30, AY
    dr.text((px, yy), f"{len(names)} noms · {len(diffs) + len(bts)} instructions", font=f_txt, fill=DIM); yy += 20
    dr.text((px, yy), f"{len(det)} lieux déterminés", font=f_txt, fill=DIM); yy += 30
    if counter is not None:
        dr.text((px, yy), counter, font=f_txt, fill=FG)
    yy += 20
    dr.text((px, yy), f"lieux placés : {len(shown):>3d} / {len(det)}", font=f_txt, fill=FG); yy += 34
    dr.ellipse([px, yy + 4, px + 8, yy + 12], fill=WAVEC); dr.text((px + 16, yy), "propagation (1 inconnue)", font=f_sm, fill=FG); yy += 20
    dr.ellipse([px, yy + 4, px + 8, yy + 12], fill=(200, 120, 80)); dr.text((px + 16, yy), "élimination de Gauss", font=f_sm, fill=FG); yy += 20
    dr.ellipse([px, yy + 4, px + 8, yy + 12], fill=GOLD); dr.text((px + 16, yy), "chaîne de la pelle", font=f_sm, fill=FG); yy += 34
    if show_shovel:
        dr.text((px, yy), f"partie 1 : SHOVEL = {P1}", font=f_txt, fill=OKC)
    yy += 24
    if stuck:
        dr.text((px, yy), "propagation bloquée : X ?", font=f_txt, fill=RED); yy += 18
        dr.text((px, yy), "« FRJKTS is -112,-25 from X »", font=f_sm, fill=DIM); yy += 16
        dr.text((px, yy), "« FRJKTS is -112,-25 from JCKFKF »", font=f_sm, fill=DIM); yy += 16
        dr.text((px, yy), "deux inconnues partout ailleurs", font=f_sm, fill=DIM); yy += 24
    else:
        yy += 74
    if gauss_n:
        dr.text((px, yy), f"Gauss : +{gauss_n} lieux", font=f_txt, fill=LAVA2)
    yy += 24
    if show_x:
        dr.text((px, yy), f"partie 2 : X = {P2}", font=f_txt, fill=OKC); yy += 18
        dr.text((px, yy), "(= JCKFKF, sous le volcan)", font=f_sm, fill=DIM)
    return im


frames, dur = [], []
def add(im, ms, k=1):
    for _ in range(k): frames.append(im); dur.append(ms)

add(frame("Les instructions du chapeau : 894 noms, la plupart jamais définis.", []), 900)
shown = []
for k in range(NW):
    newk = [n for n in wave if wave[n] == k]
    shown = shown + newk
    cap = ("Vague 0 : les 122 « X is at x,y » se posent." if k == 0 else
           f"Vague {k} : chaque équation à une seule inconnue la fixe.")
    last = k == NW - 1
    add(frame(cap if not last else "Vague 16 : la pelle ! (en or, sa chaîne de dérivation)", shown, hot=set(newk),
              show_chain=last, show_shovel=last, counter=f"vague {k:>2d} / {NW - 1} (+{len(newk)})"),
        1800 if last else (500 if k < 9 else 260))
add(frame("Partie 1 : SHOVEL trouvée par simple propagation.", shown, show_chain=True, show_shovel=True,
          counter=f"vague {NW - 1} / {NW - 1}"), 1600)
add(frame("Puis plus rien : 316 lieux, et X inconnu (KeyError 'X' cette nuit).", shown, show_chain=True,
          show_shovel=True, stuck=True, counter="vague 17 : rien de neuf"), 2600)
step = (len(gauss) + 9) // 10
for i in range(0, len(gauss), step):
    shown2 = shown + gauss[:i + step]
    add(frame("Élimination de Gauss exacte : tout le système d'un coup.", shown2, hot=set(gauss[i:i + step]),
              show_chain=True, show_shovel=True, stuck=True, counter=PIVTXT,
              gauss_n=min(i + step, len(gauss))), 260)
for g in range(8):
    add(frame("Partie 2 : X est sous le volcan.", shown + gauss, show_chain=True, show_shovel=True,
              show_x=True, counter=PIVTXT, gauss_n=len(gauss), glow=g % 4), 350)
last = frame("Partie 2 : X est sous le volcan.", shown + gauss, show_chain=True, show_shovel=True, show_x=True,
             counter=PIVTXT, gauss_n=len(gauss), glow=1)
add(last, 3500)
last.save(os.path.join(HERE, "jour07-apercu.png"))
frames[0].save(os.path.join(HERE, "jour07.gif"), save_all=True, append_images=frames[1:], duration=dur, loop=0,
               optimize=True)
print(f"{len(frames)} images, {sum(dur) / 1000:.1f} s ; SHOVEL {P1}, X {P2}")
