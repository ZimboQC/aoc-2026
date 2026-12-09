#!/usr/bin/env python3
"""Jour 9 — Peaceful Parlor : solution finale (phase B, révision de solve_a.py / solve_b.py).

Usage : python3 best.py [fichier]     (input.txt par défaut)
Imprime la réponse de la partie 1 puis celle de la partie 2.

Modèle : on raisonne sur les ARÊTES entre cases voisines, pas sur les formes. Chaque arête vaut
inconnue (-1), coupée (0) ou posée (1). Une case non-# a exactement 2 arêtes posées ; une arête
vers le bord ou vers un # est coupée ; une trace intacte fixe ses 4 arêtes.

Partie 1 — la règle « exactement 2 sur 4 », propagée jusqu'au point fixe :
  - 2 arêtes posées  → les autres sont coupées ;
  - 2 arêtes coupées → les deux inconnues restantes sont posées (plus généralement : posées +
    inconnues = 2 → tout est posé).
  C'est exactement la cohérence d'arcs de l'énoncé (une case connecte vers sa voisine ssi la
  voisine connecte en retour) : une forme n'est que le choix de 2 arêtes sur 4. Une case est
  « connue » quand elle a 2 arêtes posées. On somme coût(forme) × (1 + ligne + 1000 × colonne).

Partie 2 — on ajoute la règle anti-boucle prématurée (comme une chaîne de Slitherlink) :
  les arêtes posées forment des chemins ; on garde, pour chaque bout de chemin, l'autre bout
  (fin[x]). Poser l'arête a–b relie les chemins : leurs bouts extérieurs ea = fin[a], eb = fin[b]
  deviennent les deux bouts du nouveau chemin. Si ea et eb sont voisins et que le chemin ne
  couvre pas encore toutes les cases, l'arête ea–eb fermerait une petite boucle : elle est coupée.
  Fermer une boucle (a et b déjà bouts du même chemin) n'est permis que pour la toute dernière
  arête (nombre d'arêtes posées = nombre de cases). Sur l'input, cette propagation seule laisse
  573 arêtes inconnues sur ~38 000 ; une recherche avec retour arrière (première arête inconnue :
  posée, sinon coupée, propagation complète à chaque nœud) finit en 42 nœuds.
  Quand plus rien n'est inconnu : degré 2 partout + aucune boucle prématurée = UNE seule boucle.
"""
import sys

COST = {5: 2, 10: 3, 6: 5, 12: 7, 3: 11, 9: 13}     # masque haut=1 droite=2 bas=4 gauche=8
SHAPE = {'|': 5, '-': 10, 'F': 6, '7': 12, 'L': 3, 'J': 9}


class Board:
    def __init__(self, text):
        g = [l for l in text.split('\n') if l.strip()]
        self.R, self.C = R, C = len(g), max(map(len, g))
        g = [l.ljust(C, '#') for l in g]
        self.N = N = R * C
        self.grid = ''.join(g)
        self.open = [ch != '#' for ch in self.grid]
        self.ncell = sum(self.open)
        # inc[p] = les 4 arêtes de la case p (haut, droite, bas, gauche) ; -1 = hors grille
        # arête 2p = p–(p+1) (droite), arête 2p+1 = p–(p+C) (bas)
        inc = []
        for p in range(N):
            r, c = divmod(p, C)
            inc.append((2 * (p - C) + 1 if r else -1, 2 * p if c < C - 1 else -1,
                        2 * p + 1 if r < R - 1 else -1, 2 * (p - 1) if c else -1))
        self.inc = inc
        self.valid = [False] * (2 * N)                         # arêtes réellement dans la grille
        for t in inc:
            for e in t:
                if e >= 0: self.valid[e] = True

    def initial(self):
        """Arêtes forcées par les #, les bords et les traces intactes. None si contradiction."""
        st = [-1 if v else 0 for v in self.valid]
        for p in range(self.N):
            for e in self.inc[p]:
                if e >= 0 and not self.open[p]: st[e] = 0
        for p in range(self.N):
            m = SHAPE.get(self.grid[p])
            if m is None: continue
            for k, e in enumerate(self.inc[p]):
                want = (m >> k) & 1
                if e < 0:
                    if want: return None
                elif st[e] == -1: st[e] = want
                elif st[e] != want: return None
        return st

    def known(self, st):
        return [e for e, v in enumerate(st) if v >= 0 and self.valid[e]]

    def ends(self, e):
        a = e >> 1
        return a, (a + 1 if e & 1 == 0 else a + self.C)

    def propagate(self, st, queue, loop=None):
        """Règle « exactement 2 sur 4 » (+ anti-boucle si loop = [fin, nb_posées]).
        queue : arêtes dont la valeur vient de changer. Modifie st. Faux si contradiction."""
        inc, C = self.inc, self.C
        while queue:
            e = queue.pop()
            a, b = self.ends(e)
            if loop is not None and st[e] == 1:
                fin = loop[0]
                loop[1] += 1
                ea, eb = fin[a], fin[b]
                if ea == b:                                   # ferme une boucle
                    if loop[1] != self.ncell: return False
                else:
                    fin[ea] = eb; fin[eb] = ea
                    if loop[1] < self.ncell - 1:
                        d = eb - ea                           # ea et eb voisins ?
                        f = (2 * ea if d == 1 else 2 * eb if d == -1 else
                             2 * ea + 1 if d == C else 2 * eb + 1 if d == -C else -1)
                        if f >= 0 and st[f] == -1:
                            st[f] = 0; queue.append(f)
            for p in (a, b):
                if self.open[p] and not self.cell(st, p, queue): return False
        return True

    def cell(self, st, p, queue):
        """Règle « exactement 2 sur 4 » sur la case p ; les arêtes fixées vont dans queue."""
        on = un = 0
        for x in self.inc[p]:
            if x >= 0:
                v = st[x]
                if v == 1: on += 1
                elif v == -1: un += 1
        if on > 2 or on + un < 2: return False
        if un and (on == 2 or on + un == 2):
            v = 0 if on == 2 else 1
            for x in self.inc[p]:
                if x >= 0 and st[x] == -1:
                    st[x] = v; queue.append(x)
        return True

    def start(self, st):
        """File de départ : les arêtes déjà fixées, puis un passage sur chaque case (un coin dont
        les arêtes sont toutes inconnues n'est jamais touché par la file, il faut le regarder)."""
        q = self.known(st)
        for p in range(self.N):
            if self.open[p] and not self.cell(st, p, q): return None
        return q

    def score(self, st, only_known=False):
        tot = 0
        for p in range(self.N):
            if not self.open[p]: continue
            m = 0
            for k, x in enumerate(self.inc[p]):
                if x >= 0 and st[x] == 1: m |= 1 << k
            if m in COST: tot += COST[m] * (1 + p // self.C + 1000 * (p % self.C))
            elif not only_known: raise ValueError("case incomplète")
        return tot

    def part1(self):
        st = self.initial()
        if st is None or (q := self.start(st)) is None or not self.propagate(st, q):
            raise ValueError("plan contradictoire")
        return self.score(st, only_known=True)

    def solutions(self, limit=1):
        """Boucles hamiltoniennes complètes (au plus `limit`) : listes d'états d'arêtes."""
        st = self.initial()
        if st is None: return []
        fin = list(range(self.N))
        found = []
        self.nodes = 0

        def search(st, fin, non, queue):
            self.nodes += 1
            loop = [fin, non]
            if not self.propagate(st, queue, loop): return
            try: e = st.index(-1)   # les arêtes hors grille valent 0 : jamais choisies
            except ValueError:
                found.append(st); return
            for v in (1, 0):
                s2 = st[:]; s2[e] = v
                search(s2, fin[:], loop[1], [e])
                if len(found) >= limit: return

        sys.setrecursionlimit(10000)
        q = self.start(st)
        if q is None: return []
        search(st, fin, 0, q)
        return found

    def part2(self):
        sols = self.solutions(1)
        if not sols: raise ValueError("aucune boucle unique possible")
        return self.score(sols[0])


def solve(text):
    b = Board(text)
    return b.part1(), b.part2()


if __name__ == "__main__":
    import os, statistics, time
    text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
    if os.environ.get("AOC_BENCH"):
        warmup = int(os.environ.get("AOC_BENCH_WARMUP", "3"))
        n = int(os.environ.get("AOC_BENCH_N", "10"))
        first = None
        for _ in range(warmup):
            first = solve(text)
        times = []
        for _ in range(n):
            t0 = time.perf_counter_ns()
            res = solve(text)
            times.append(time.perf_counter_ns() - t0)
            if res != first:
                raise SystemExit("réponse instable")
        print(first[0]); print(first[1])
        print(
            f"BENCH median_ns={int(statistics.median(times))} min_ns={min(times)} "
            f"max_ns={max(times)} mean_ns={int(statistics.mean(times))} n={n} warmup={warmup}",
            file=sys.stderr,
        )
    else:
        p1, p2 = solve(text)
        print(p1); print(p2)
