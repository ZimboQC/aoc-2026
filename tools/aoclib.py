"""aoclib : aide-mémoire AoC (stdlib seule). `from aoclib import *`  (sys.path : tools/ ou PYTHONPATH)

ENTRÉE   lines(t) lignes sans vides finaux | paras(t) blocs séparés par ligne vide (listes de lignes)
         read(path="input.txt") texte brut | ints(s) tous les entiers (négatifs ok) | uints(s) sans signe
         words(s) mots alphabétiques | chunks(seq,n) tranches de n | transpose(rows) colonnes
GRILLE   gdict(t) -> {(r,c):ch} | glist(t) -> [[ch]] | dims(t) -> (H,W) | find(t,ch) -> [(r,c)]
         N4/N8 décalages (dr,dc), DIRS={'U','D','L','R'} | nb4(p)/nb8(p) voisins | inb(p,H,W) dans la grille
         rot_l(v)/rot_r(v) rotation 90° de (a,b) | manh(p,q) distance de Manhattan | neg(v) opposé
         flood(starts,ok) composante connexe (4 voisins) | show(gdict) grille -> texte
GRAPHES  bfs(start,nbrs,goal=None) -> dist dict (ou dist du but) | dijkstra(start,nbrs,goal=None) nbrs(u)->[(v,w)]
         topo(deps) tri topologique {n:[préreqs]} | UF(n) union-find (.find .union .size) | cycle(f,x0) -> (début,période)
MATHS    gcd, lcm(*a), prod(it) | modinv(a,m) | crt([(r,m),...]) -> (x,M) | divisors(n) | sieve(n) -> [premiers]
         digits(n) | isqrt | comb, perm, cache (re-exports) | sign(x) | shoelace(pts) aire | min_period(s,wild='?')
         bisect_first(lo,hi,pred) plus petit x tel que pred(x) (pred monotone)
         prefix2d(g) -> P (sommes préfixes 2D d'une grille de nombres) | rect_sum(P,r1,c1,r2,c2) somme du rectangle inclusif
         compress(vals,gap=False) -> (xs, idx) compression de coordonnées (gap=True : indices 2i+1, cases vides entre deux)
         count_paths(succ,s,t,via=()) nombre de chemins s->t dans un graphe orienté sans cycle (via : nœuds obligatoires)
LISTES   ranges(s) intervalles « a-b » -> [(a,b)] (ints("3-5") donnerait [3,-5] !) | merge(iv) intervalles fermés fusionnés | total_len(iv) | prefix(a) sommes préfixes | windows(a,k)
         pairs(a) paires i<j (combinations(a,2))
Les noms re-exportés : cache, Counter, defaultdict, deque, heappush, heappop, combinations, permutations, product,
accumulate, chain, count, reduce, gcd, prod, comb, perm, isqrt, re.

GROS OUTILS (hors stdlib ; les importer à la demande, pas depuis ce module)
  z3        SAT / SMT, congruences, systèmes d'entiers, « existe-t-il x tel que… ».
            from z3 import Ints, Solver, sat; x,y=Ints('x y'); s=Solver(); s.add(2*x+y==11, x-y==1); assert s.check()==sat; s.model()
  networkx  Graphes : coupe minimale, composantes, plus courts chemins, flot (ex. 3 arêtes à couper).
            import networkx as nx; G=nx.Graph(); G.add_edges_from(E); cut=nx.minimum_edge_cut(G); comps=list(nx.connected_components(G))
  sympy     Algèbre exacte : solve, système linéaire, fractions, diophantien.
            from sympy import symbols, Eq, solve, Matrix, linsolve; x,y=symbols('x y'); solve([Eq(2*x+y,11), Eq(x-y,1)], [x,y])
  scipy     Optimisation linéaire / entière (linprog, milp), FFT, plus proches voisins.
            from scipy.optimize import linprog; linprog(c=[-1,-1], A_ub=[[1,1]], b_ub=[5], bounds=(0,None), method='highs')
  pypy3     Boucles Python pures (force brute, DP) : souvent 10–30× plus rapide que python3.
            Première ligne de solve_a.py / solve_b.py : #!pypy (déjà dans le gabarit) : aoc_fast lance python3 ET pypy3 en parallèle, le premier fini gagne ;
            python3 seul si pypy3 manque ou si le script importe numpy, scipy, z3, sympy ou networkx (absents de pypy3 ici) ; aoclib et la stdlib tournent sous pypy3.
"""
import re
import sys
import heapq
from heapq import heappush, heappop
from collections import Counter, defaultdict, deque
from functools import cache, reduce
from itertools import combinations, permutations, product, accumulate, chain, count
from math import gcd, prod, comb, perm, isqrt

__all__ = [n for n in """re sys cache Counter defaultdict deque heappush heappop combinations permutations product
accumulate chain count reduce gcd prod comb perm isqrt lines paras read ints uints words chunks transpose gdict glist
dims find N4 N8 DIRS nb4 nb8 inb rot_l rot_r manh neg flood show bfs dijkstra topo UF cycle lcm modinv crt divisors
sieve digits sign shoelace min_period bisect_first ranges compress prefix2d rect_sum count_paths merge total_len prefix windows pairs""".split()]

# ---------- entrée ----------
def lines(t): return t.strip("\n").split("\n") if t.strip() else []
def paras(t): return [p.split("\n") for p in t.strip("\n").split("\n\n") if p.strip()]
def read(path="input.txt"):
    with open(path) as f: return f.read()
_INT = re.compile(r"-?\d+"); _UINT = re.compile(r"\d+")
def ints(s): return [int(x) for x in _INT.findall(s)]
def uints(s): return [int(x) for x in _UINT.findall(s)]
def words(s): return re.findall(r"[A-Za-z]+", s)
def chunks(seq, n): return [seq[i:i + n] for i in range(0, len(seq), n)]
def transpose(rows): return ["".join(c) if isinstance(rows[0], str) else list(c) for c in zip(*rows)]

# ---------- grille ----------
N4 = ((-1, 0), (0, 1), (1, 0), (0, -1))
N8 = N4 + ((-1, 1), (1, 1), (1, -1), (-1, -1))
DIRS = {"U": (-1, 0), "D": (1, 0), "L": (0, -1), "R": (0, 1), "^": (-1, 0), "v": (1, 0), "<": (0, -1), ">": (0, 1)}
def gdict(t): return {(r, c): ch for r, l in enumerate(lines(t)) for c, ch in enumerate(l)}
def glist(t): return [list(l) for l in lines(t)]
def dims(t):
    L = lines(t) if isinstance(t, str) else t
    return len(L), (len(L[0]) if L else 0)
def find(t, ch):
    L = lines(t) if isinstance(t, str) else t
    return [(r, c) for r, l in enumerate(L) for c, x in enumerate(l) if x == ch]
def nb4(p): r, c = p; return [(r + a, c + b) for a, b in N4]
def nb8(p): r, c = p; return [(r + a, c + b) for a, b in N8]
def inb(p, H, W): return 0 <= p[0] < H and 0 <= p[1] < W
def rot_r(v): return (v[1], -v[0])
def rot_l(v): return (-v[1], v[0])
def neg(v): return (-v[0], -v[1])
def manh(p, q): return abs(p[0] - q[0]) + abs(p[1] - q[1])
def flood(starts, ok):
    seen = set(starts); st = list(starts)
    while st:
        p = st.pop()
        for q in nb4(p):
            if q not in seen and ok(q): seen.add(q); st.append(q)
    return seen
def show(g):
    if not g: return ""
    R = max(r for r, _ in g) + 1; C = max(c for _, c in g) + 1
    return "\n".join("".join(g.get((r, c), " ") for c in range(C)) for r in range(R))

# ---------- graphes ----------
def bfs(start, nbrs, goal=None):
    """nbrs(u) -> itérable de voisins. Renvoie dict dist, ou la distance du but (None si inatteignable)."""
    starts = start if isinstance(start, (list, set)) else [start]
    d = {s: 0 for s in starts}; q = deque(starts)
    while q:
        u = q.popleft()
        if goal is not None and (u == goal if not callable(goal) else goal(u)): return d[u]
        for v in nbrs(u):
            if v not in d: d[v] = d[u] + 1; q.append(v)
    return d if goal is None else None
def dijkstra(start, nbrs, goal=None):
    """nbrs(u) -> [(v, poids)]. Renvoie dict dist, ou la distance du but (None si inatteignable)."""
    d = {start: 0}; h = [(0, 0, start)]; k = 0
    while h:
        du, _, u = heapq.heappop(h)
        if du > d.get(u, 1 << 60): continue
        if goal is not None and (u == goal if not callable(goal) else goal(u)): return du
        for v, w in nbrs(u):
            nd = du + w
            if nd < d.get(v, 1 << 60): d[v] = nd; k += 1; heapq.heappush(h, (nd, k, v))
    return d if goal is None else None
def topo(deps):
    """deps = {n: [préreqs]} -> ordre topologique (ValueError si cycle)."""
    indeg = {n: 0 for n in deps}; out = defaultdict(list)
    for n, ps in deps.items():
        for p in ps: indeg.setdefault(p, 0); out[p].append(n); indeg[n] += 1
    q = deque(sorted(n for n, k in indeg.items() if k == 0)); res = []
    while q:
        n = q.popleft(); res.append(n)
        for m in out[n]:
            indeg[m] -= 1
            if indeg[m] == 0: q.append(m)
    if len(res) != len(indeg): raise ValueError("cycle")
    return res
class UF:
    def __init__(s, n=0): s.p = list(range(n)); s.sz = [1] * n
    def find(s, x):
        while s.p[x] != x: s.p[x] = s.p[s.p[x]]; x = s.p[x]
        return x
    def union(s, a, b):
        a, b = s.find(a), s.find(b)
        if a == b: return False
        if s.sz[a] < s.sz[b]: a, b = b, a
        s.p[b] = a; s.sz[a] += s.sz[b]; return True
    def size(s, x): return s.sz[s.find(x)]
def cycle(f, x0):
    """Détection de cycle de x -> f(x). Renvoie (mu, lam) : début du cycle et période."""
    seen = {}; x = x0; i = 0
    while x not in seen: seen[x] = i; x = f(x); i += 1
    return seen[x], i - seen[x]

# ---------- maths ----------
def lcm(*a): return reduce(lambda x, y: x * y // gcd(x, y), a, 1)
def modinv(a, m):
    g, x, _ = _egcd(a % m, m)
    if g != 1: raise ValueError("pas d'inverse")
    return x % m
def _egcd(a, b):
    x0, x1, y0, y1 = 1, 0, 0, 1
    while b: q, a, b = a // b, b, a % b; x0, x1 = x1, x0 - q * x1; y0, y1 = y1, y0 - q * y1
    return a, x0, y0
def crt(pairs):
    """[(reste, modulo), ...] (modulos non nécessairement premiers entre eux) -> (x, M) ou None si incompatible."""
    x, M = 0, 1
    for r, m in pairs:
        g, p, _ = _egcd(M, m)
        if (r - x) % g: return None
        l = M // g * m
        x = (x + M * ((r - x) // g * p % (m // g))) % l; M = l
    return x, M
def divisors(n):
    ds = []; i = 1
    while i * i <= n:
        if n % i == 0:
            ds.append(i)
            if i * i != n: ds.append(n // i)
        i += 1
    return sorted(ds)
def sieve(n):
    if n < 2: return []
    s = bytearray([1]) * (n + 1); s[0] = s[1] = 0
    for i in range(2, isqrt(n) + 1):
        if s[i]: s[i * i::i] = bytearray(len(range(i * i, n + 1, i)))
    return [i for i, v in enumerate(s) if v]
def digits(n): return [int(c) for c in str(abs(n))]
def sign(x): return (x > 0) - (x < 0)
def shoelace(pts):
    """Aire (nombre, peut être demi-entier) d'un polygone [(x,y)...]."""
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]))) / 2
def min_period(s, wild="?"):
    """Jour 4 : plus petit p tel que s[r::p] n'ait qu'une couleur connue pour chaque r (joker wild ignoré)."""
    for p in range(1, len(s) + 1):
        if all(len({c for c in s[r::p] if c != wild}) <= 1 for r in range(p)): return p
    return len(s)
def bisect_first(lo, hi, pred):
    """Plus petit x dans [lo, hi] tel que pred(x) (pred monotone faux..vrai) ; hi+1 si jamais vrai."""
    while lo <= hi:
        m = (lo + hi) // 2
        if pred(m): hi = m - 1
        else: lo = m + 1
    return lo

# ---------- listes ----------
_RANGE = re.compile(r"(-?\d+)-(-?\d+)")
def ranges(s):
    """Tous les intervalles « a-b » du texte -> [(a, b), ...] (entiers, négatifs permis : « -5--3 »). Piège : ints("3-5") = [3, -5]."""
    return [(int(a), int(b)) for a, b in _RANGE.findall(s)]
def compress(vals, gap=False):
    """Compression de coordonnées. -> (xs, idx) : xs = valeurs distinctes triées, idx[v] = rang de v.
    gap=True : idx[v] = 2*rang + 1, donc l'indice pair entre deux valeurs représente l'espace vide qui les sépare (et 0 / 2n+2 les bords)."""
    xs = sorted(set(vals))
    return xs, {v: (2 * i + 1 if gap else i) for i, v in enumerate(xs)}
def prefix2d(g):
    """Sommes préfixes 2D d'une grille de nombres (liste de listes ; les booléens comptent 0/1). P a (H+1) x (W+1) cases, P[0][*] = P[*][0] = 0."""
    H = len(g); W = len(g[0]) if H else 0
    P = [[0] * (W + 1) for _ in range(H + 1)]
    for r in range(H):
        for c in range(W): P[r + 1][c + 1] = P[r][c + 1] + P[r + 1][c] - P[r][c] + g[r][c]
    return P
def rect_sum(P, r1, c1, r2, c2):
    """Somme de la grille sur le rectangle INCLUSIF lignes r1..r2, colonnes c1..c2 (P vient de prefix2d). 0 si r2<r1 ou c2<c1."""
    if r2 < r1 or c2 < c1: return 0
    return P[r2 + 1][c2 + 1] - P[r1][c2 + 1] - P[r2 + 1][c1] + P[r1][c1]
def count_paths(succ, s, t, via=()):
    """Nombre de chemins de s à t dans un graphe orienté SANS cycle (ValueError si cycle atteignable). Itératif (pas de limite de récursion).
    succ : {u: [v, ...]} ou fonction u -> [v, ...] ; via : nœuds par lesquels le chemin doit passer (dans n'importe quel ordre). Jour 11 de 2025 : count_paths(G,'svr','out',('dac','fft'))."""
    nb = succ if callable(succ) else (lambda u: succ.get(u, ()))
    bit = {v: 1 << i for i, v in enumerate(dict.fromkeys(via))}; full = (1 << len(bit)) - 1
    start = (s, bit.get(s, 0)); memo = {}; onstack = {start}; st = [(start, iter(nb(s)))]
    while st:
        (u, m), it = st[-1]
        if u == t:
            memo[(u, m)] = int(m == full); onstack.discard((u, m)); st.pop(); continue
        for v in it:
            k = (v, m | bit.get(v, 0))
            if k in memo: continue
            if k in onstack: raise ValueError("cycle")
            onstack.add(k); st.append((k, iter(nb(v)))); break
        else:
            memo[(u, m)] = sum(memo[(v, m | bit.get(v, 0))] for v in nb(u)); onstack.discard((u, m)); st.pop()
    return memo[start]
def merge(iv):
    """Intervalles fermés d'entiers [(a,b)...] -> fusionnés (les adjacents b+1==a fusionnent aussi)."""
    out = []
    for a, b in sorted(iv):
        if out and a <= out[-1][1] + 1: out[-1][1] = max(out[-1][1], b)
        else: out.append([a, b])
    return [tuple(x) for x in out]
def total_len(iv): return sum(b - a + 1 for a, b in merge(iv))
def prefix(a): return [0] + list(accumulate(a))
def windows(a, k): return [a[i:i + k] for i in range(len(a) - k + 1)]
def pairs(a): return list(combinations(a, 2))
