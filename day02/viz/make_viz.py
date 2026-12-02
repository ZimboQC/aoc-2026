#!/usr/bin/env python3
"""Animation du jour 2 : le robot sur le ruban infini « roygbv ».
En haut, il suit le programme tel quel (partie 1) ; au milieu, le même programme
réordonné par le glouton « toujours le plus long saut » (partie 2) ; en bas, la
distance cumulée des deux robots, pas par pas. Les réponses sont recalculées ici."""
import io, os, sys
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, Rectangle
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
C = "roygbv"
RGB = {"r": "#e8413c", "o": "#f39a2b", "y": "#f4e04d", "g": "#4cc35a", "b": "#3b7ddd", "v": "#9b59d0"}
BG, FG, GREEN = "#0f0f23", "#cccccc", "#00cc00"

prog = "".join(open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "input.txt")).read().split())

def walk(seq):
    """Positions absolues successives sur le ruban (départ 0 = r)."""
    p, out = 0, [0]
    for ch in seq:
        p += (C.index(ch) - p - 1) % 6 + 1
        out.append(p)
    return out

def greedy_order(seq):
    """Ordre réordonné, pas à pas (pour l'animation ; best.py fait le même calcul par blocs)."""
    cnt = {c: seq.count(c) for c in C}; p, out = 0, []
    for _ in seq:
        for d in range(6, 0, -1):
            c = C[(p + d) % 6]
            if cnt[c]:
                cnt[c] -= 1; out.append(c); p += d; break
    return out

seq2 = greedy_order(prog)
w1, w2 = walk(prog), walk(seq2)
N = len(prog)
assert sorted(seq2) == sorted(prog)

def lane(ax, w, seq, k, title, accent):
    ax.set_facecolor(BG)
    P = w[k]; lo = P - 34; hi = P + 14
    for x in range(lo, hi):
        ax.add_patch(Rectangle((x, 0), 0.92, 1, color=RGB[C[x % 6]], alpha=0.95 if x <= P else 0.55, lw=0))
        if x % 6 == 0 and x >= 0:
            ax.text(x + 0.46, -0.35, str(x), ha="center", va="top", color="#777788", fontsize=7, family="monospace")
    # les derniers sauts, du plus vieux (pâle) au plus récent
    for j in range(max(1, k - 5), k + 1):
        a, b = w[j - 1], w[j]
        if b < lo: continue
        alpha = 0.25 + 0.75 * (j - max(1, k - 5) + 1) / 6
        ax.add_patch(FancyArrowPatch((a + 0.46, 1.1), (b + 0.46, 1.1), connectionstyle="arc3,rad=-0.55",
                                     arrowstyle="-|>", mutation_scale=9, color="#ffffff", alpha=alpha, lw=1.3))
    ax.plot([P + 0.46], [2.55], marker="v", color="#ffffff", markersize=11)
    ax.set_xlim(lo, hi); ax.set_ylim(-1.0, 3.9); ax.axis("off")
    last = f"saut de {w[k] - w[k - 1]} vers {seq[k - 1]}" if k else "départ sur r"
    ax.text(lo, 3.85, title, color=accent, fontsize=11, family="monospace", weight="bold", va="top")
    ax.text(hi, 3.85, f"pas {k:>3}/{N} · {last} · distance {w[k]:>4}", color=FG, fontsize=10,
            family="monospace", va="top", ha="right")

def frame(k):
    fig = plt.figure(figsize=(12, 5.8), dpi=80); fig.patch.set_facecolor(BG)
    a1 = fig.add_axes([0.03, 0.66, 0.94, 0.23]); a2 = fig.add_axes([0.03, 0.38, 0.94, 0.23])
    a3 = fig.add_axes([0.08, 0.08, 0.89, 0.24])
    fig.text(0.03, 0.95, "Advent of Code 2026 · Jour 2 — Fulminating Farmland", color=GREEN, fontsize=14, family="monospace")
    lane(a1, w1, prog, k, "Partie 1 : le programme tel quel", "#ffff66")
    lane(a2, w2, seq2, k, "Partie 2 : réordonné, plus long saut d'abord", "#66ddff")
    a3.set_facecolor(BG)
    xs = range(k + 1)
    a3.plot(xs, w1[:k + 1], color="#ffff66", lw=1.6, label="partie 1")
    a3.plot(xs, w2[:k + 1], color="#66ddff", lw=1.6, label="partie 2")
    a3.set_xlim(0, N); a3.set_ylim(0, w2[-1] * 1.05)
    for s in a3.spines.values(): s.set_color("#333340")
    a3.tick_params(colors=FG, labelsize=8)
    a3.set_xlabel("instructions exécutées", color=FG, fontsize=9); a3.set_ylabel("distance cumulée", color=FG, fontsize=9)
    a3.legend(loc="upper left", facecolor=BG, edgecolor="#333340", labelcolor=FG, fontsize=8)
    buf = io.BytesIO(); fig.savefig(buf, format="png", facecolor=BG); plt.close(fig); buf.seek(0)
    return Image.open(buf).convert("RGB")

# pas un par un au début, puis de plus en plus vite jusqu'à la fin
steps = list(range(0, 40))
k = 40
while k < N:
    steps.append(k); k = int(k * 1.08) + 1
steps.append(N)
frames = [frame(k) for k in steps]
durations = [500] + [260] * 39 + [90] * (len(steps) - 41) + [3500]
pal = frames[-1].quantize(colors=128, method=Image.Quantize.MEDIANCUT)
q = [f.quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
q[0].save(os.path.join(HERE, "jour02.gif"), save_all=True, append_images=q[1:], duration=durations, loop=0, optimize=True)
frame(300).save(os.path.join(HERE, "jour02-apercu.png"), optimize=True)
print(f"{len(frames)} images ; distances finales : {w1[-1]} et {w2[-1]}")
