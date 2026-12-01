#!/usr/bin/env python3
"""Animation du jour 1 : l'histogramme grandit à mesure qu'on lit les caisses,
puis les 3 IDs les plus fréquents s'allument en or et les 3 plus rares en rouge."""
import io, os, sys
from collections import Counter
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ids = [int(x) for x in open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")).read().split()]
final = Counter(ids)
top = [i for i, _ in sorted(final.items(), key=lambda kv: -kv[1])[:3]]
bas = [i for i, _ in sorted(final.items(), key=lambda kv: kv[1])[:3]]
p1, p2 = top[0]*top[1]*top[2], bas[0]*bas[1]*bas[2]
distinct = sorted(final)                      # 500 IDs distincts, en ordre croissant
pos = {x: i for i, x in enumerate(distinct)}   # une colonne par ID présent (barres plus larges)
lo, hi = -3, len(distinct) + 2
ymax = max(final.values()) + 2.2
BG, FG, BAR, GOLD, RED = "#0f0f23", "#cccccc", "#009900", "#ffff66", "#ff4d4d"   # couleurs du site AoC

def frame(n, phase=0, hl=None):
    """n = caisses lues ; phase 0 = lecture, 1 = or, 2 = or + rouge."""
    c = Counter(ids[:n])
    fig, ax = plt.subplots(figsize=(12, 5.6), dpi=80)
    fig.patch.set_facecolor(BG); ax.set_facecolor(BG)
    xs = sorted(c); cols = []
    for x in xs:
        if phase >= 1 and x in top: cols.append(GOLD)
        elif phase >= 2 and x in bas: cols.append(RED)
        elif phase == 0 and n < len(ids) and x == ids[n-1]: cols.append("#ffffff")
        else: cols.append(BAR)
    ax.bar([pos[x] for x in xs], [c[x] for x in xs], width=1.0, color=cols, linewidth=0, antialiased=False)
    ticks = list(range(0, len(distinct), 50)); ax.set_xticks(ticks, [str(distinct[t]) for t in ticks])
    if phase == 0 and n < len(ids):
        ax.plot([pos[ids[n-1]]], [c[ids[n-1]] + 0.35], marker="v", color="#ffffff", markersize=9)
    ax.set_xlim(lo, hi); ax.set_ylim(0, ymax)
    for s in ax.spines.values(): s.set_color("#333340")
    ax.tick_params(colors=FG, labelsize=9)
    ax.set_xlabel("ID de la caisse (une colonne par ID présent, en ordre croissant)", color=FG); ax.set_ylabel("Nombre de caisses", color=FG)
    ax.set_title("Advent of Code 2026 · Jour 1 — Dusty Shed", color="#00cc00", fontsize=14, family="monospace", loc="left")
    if phase == 0:
        ax.text(0.99, 0.97, f"Caisses lues : {n:>4} / {len(ids)}\nID lu : {ids[n-1]}", transform=ax.transAxes,
                ha="right", va="top", color=FG, family="monospace", fontsize=11)
    if phase >= 1:
        for x in top:
            ax.annotate(f"{x}\n×{final[x]}", (pos[x], final[x]), xytext=(0, 4), textcoords="offset points",
                        ha="center", color=GOLD, fontsize=9, family="monospace", weight="bold")
        ax.text(0.01, 0.97, f"★1  {top[0]} × {top[1]} × {top[2]} = {p1}", transform=ax.transAxes,
                ha="left", va="top", color=GOLD, family="monospace", fontsize=12, weight="bold")
    if phase >= 2:
        for k, x in enumerate(bas):
            ax.annotate(f"{x} (×{final[x]})", (pos[x], final[x]), xytext=(pos[x], 5.9 + 0.55*k), textcoords="data",
                        ha="center", color=RED, fontsize=10, family="monospace", weight="bold",
                        bbox=dict(boxstyle="round,pad=0.2", fc=BG, ec=RED, lw=1),
                        arrowprops=dict(arrowstyle="->", color=RED, lw=1.5))
        ax.text(0.01, 0.89, f"★2  {bas[0]} × {bas[1]} × {bas[2]} = {p2}", transform=ax.transAxes,
                ha="left", va="top", color=RED, family="monospace", fontsize=12, weight="bold")
    fig.tight_layout()
    b = io.BytesIO(); fig.savefig(b, format="png", facecolor=BG); plt.close(fig)
    return Image.open(b).convert("RGB")

# Lecture : pas accéléré (début lent pour voir les caisses arriver une à une, puis plus vite)
steps = list(range(1, 40)) + list(range(40, 200, 8)) + list(range(200, len(ids), 40)) + [len(ids)]
frames, durs = [], []
for n in steps:
    frames.append(frame(n)); durs.append(60)
durs[-1] = 600
frames.append(frame(len(ids), 1)); durs.append(1800)
frames.append(frame(len(ids), 2)); durs.append(4000)
pal = [f.quantize(colors=32, method=Image.Quantize.MEDIANCUT) for f in frames]
gif = os.path.join(HERE, "jour01.gif")
pal[0].save(gif, save_all=True, append_images=pal[1:], duration=durs, loop=0, optimize=True, disposal=1)
frames[-1].save(os.path.join(HERE, "jour01-apercu.png"), optimize=True)
print(f"{len(frames)} images, {os.path.getsize(gif)/1e6:.2f} Mo, ★1={p1} ★2={p2}")
