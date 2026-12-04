"""Tests rapides d'aoclib : python3 tools/test_aoclib.py"""
import os, sys, unittest
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aoclib import *
import aoclib

G = "#.#\n.#.\n#.."

class T(unittest.TestCase):
    def test_input(self):
        self.assertEqual(lines("a\nb\n\n"), ["a", "b"]); self.assertEqual(lines(""), [])
        self.assertEqual(paras("a\nb\n\nc\n"), [["a", "b"], ["c"]])
        self.assertEqual(ints("x=-3, y=+4 z5-2"), [-3, 4, 5, -2]); self.assertEqual(uints("a-3b4"), [3, 4])
        self.assertEqual(words("ab, c1d"), ["ab", "c", "d"]); self.assertEqual(chunks([1, 2, 3], 2), [[1, 2], [3]])
        self.assertEqual(transpose(["ab", "cd"]), ["ac", "bd"]); self.assertEqual(transpose([[1, 2], [3, 4]]), [[1, 3], [2, 4]])
    def test_grid(self):
        g = gdict(G); self.assertEqual(g[(1, 1)], "#"); self.assertEqual(len(g), 9)
        self.assertEqual(glist(G)[2], ["#", ".", "."]); self.assertEqual(dims(G), (3, 3))
        self.assertEqual(find(G, "#"), [(0, 0), (0, 2), (1, 1), (2, 0)])
        self.assertEqual(len(nb4((5, 5))), 4); self.assertEqual(len(set(nb8((5, 5)))), 8); self.assertTrue(inb((0, 2), 3, 3)); self.assertFalse(inb((3, 0), 3, 3))
        self.assertEqual(rot_r((1, 0)), (0, -1)); self.assertEqual(rot_l(rot_r((2, 3))), (2, 3)); self.assertEqual(neg((1, -2)), (-1, 2))
        self.assertEqual(manh((0, 0), (2, -3)), 5)
        self.assertEqual(flood([(1, 2)], lambda p: g.get(p) == "."), {(1, 2), (2, 2), (2, 1)})
        self.assertEqual(flood([(1, 1)], lambda p: g.get(p) == "#"), {(1, 1)})
        self.assertEqual(show(gdict(G)), G)
    def test_graphs(self):
        g = gdict("S..#\n.#..\n...E")
        nb = lambda p: [q for q in nb4(p) if g.get(q, "#") != "#"]
        self.assertEqual(bfs((0, 0), nb, (2, 3)), 5)
        d = bfs((0, 0), nb); self.assertEqual(d[(2, 3)], 5); self.assertIsNone(bfs((0, 0), nb, (0, 3)))
        w = {"a": [("b", 1), ("c", 4)], "b": [("c", 2), ("d", 7)], "c": [("d", 1)], "d": []}
        self.assertEqual(dijkstra("a", lambda u: w[u], "d"), 4); self.assertEqual(dijkstra("a", lambda u: w[u]), {"a": 0, "b": 1, "c": 3, "d": 4})
        self.assertIsNone(dijkstra("d", lambda u: w[u], "a"))
        self.assertEqual(topo({"c": ["a", "b"], "b": ["a"], "a": []}), ["a", "b", "c"])
        with self.assertRaises(ValueError): topo({"a": ["b"], "b": ["a"]})
        u = UF(5); self.assertTrue(u.union(0, 1)); self.assertFalse(u.union(1, 0)); u.union(1, 2)
        self.assertEqual(u.size(2), 3); self.assertNotEqual(u.find(0), u.find(4))
        self.assertEqual(cycle(lambda x: (x + 3) % 12, 1), (0, 4))
        self.assertEqual(cycle(lambda x: min(x + 1, 5) if x < 5 else 3, 0), (3, 3))
    def test_maths(self):
        self.assertEqual(lcm(4, 6, 10), 60); self.assertEqual(lcm(), 1); self.assertEqual(gcd(12, 18), 6)
        self.assertEqual(modinv(3, 11), 4); self.assertEqual(modinv(-3, 11), 7)
        with self.assertRaises(ValueError): modinv(2, 4)
        self.assertEqual(crt([(2, 3), (3, 5), (2, 7)]), (23, 105)); self.assertEqual(crt([(1, 4), (3, 6)]), (9, 12)); self.assertIsNone(crt([(1, 4), (2, 6)]))
        self.assertEqual(divisors(36), [1, 2, 3, 4, 6, 9, 12, 18, 36]); self.assertEqual(sieve(30), [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]); self.assertEqual(sieve(1), [])
        self.assertEqual(digits(-405), [4, 0, 5]); self.assertEqual(sign(-9), -1); self.assertEqual(shoelace([(0, 0), (4, 0), (4, 3), (0, 3)]), 12)
        self.assertEqual(min_period("rgbrgbrgbr"), 3); self.assertEqual(min_period("?rv"), 2); self.assertEqual(min_period("???"), 1)
        self.assertEqual(min_period("o??v???y"), 5); self.assertEqual(min_period("??bg?v??"), 4)
        self.assertEqual(bisect_first(0, 100, lambda x: x * x >= 50), 8); self.assertEqual(bisect_first(0, 10, lambda x: False), 11)
        self.assertEqual(isqrt(99), 9); self.assertEqual(prod([2, 3, 4]), 24)
    def test_lists(self):
        self.assertEqual(merge([(5, 8), (1, 3), (2, 4), (9, 9), (20, 21)]), [(1, 9), (20, 21)]); self.assertEqual(merge([]), [])
        self.assertEqual(total_len([(1, 3), (2, 5)]), 5); self.assertEqual(prefix([1, 2, 3]), [0, 1, 3, 6])
        self.assertEqual(windows([1, 2, 3, 4], 2), [[1, 2], [2, 3], [3, 4]]); self.assertEqual(pairs("abc"), [("a", "b"), ("a", "c"), ("b", "c")])
    def test_reexports(self):
        self.assertEqual(Counter("aab")["a"], 2)
        @cache
        def f(n): return n if n < 2 else f(n - 1) + f(n - 2)
        self.assertEqual(f(50), 12586269025)
        for n in aoclib.__all__: self.assertTrue(hasattr(aoclib, n), n)
    def test_new_helpers(self):
        self.assertEqual(ranges("3-5\n10-14, 7-7"), [(3, 5), (10, 14), (7, 7)]); self.assertEqual(ranges("-5--3 x"), [(-5, -3)]); self.assertEqual(ranges("abc"), [])
        self.assertEqual(ints("3-5"), [3, -5])
        self.assertEqual(compress([5, 1, 5, 9]), ([1, 5, 9], {1: 0, 5: 1, 9: 2})); self.assertEqual(compress([5, 1], gap=True)[1], {1: 1, 5: 3}); self.assertEqual(compress([]), ([], {}))
        g = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]; P = prefix2d(g)
        self.assertEqual(rect_sum(P, 0, 0, 2, 2), 45); self.assertEqual(rect_sum(P, 1, 1, 2, 2), 28); self.assertEqual(rect_sum(P, 1, 0, 1, 2), 15)
        self.assertEqual(rect_sum(P, 2, 2, 2, 2), 9); self.assertEqual(rect_sum(P, 2, 0, 1, 0), 0)
        self.assertEqual(rect_sum(prefix2d([[True, False], [True, True]]), 0, 0, 1, 1), 3); self.assertEqual(prefix2d([]), [[0]])
        E = {"aaa": ["you", "hhh"], "you": ["bbb", "ccc"], "bbb": ["ddd", "eee"], "ccc": ["ddd", "eee", "fff"], "ddd": ["ggg"], "eee": ["out"], "fff": ["out"], "ggg": ["out"], "hhh": ["ccc", "fff", "iii"], "iii": ["out"]}
        self.assertEqual(count_paths(E, "you", "out"), 5); self.assertEqual(count_paths(lambda u: E.get(u, []), "you", "out"), 5)
        self.assertEqual(count_paths(E, "you", "out", via=("ddd",)), 2); self.assertEqual(count_paths(E, "you", "out", via=("ddd", "fff")), 0)
        F = {"svr": ["aaa", "bbb"], "aaa": ["fft"], "fft": ["ccc"], "bbb": ["tty"], "tty": ["ccc"], "ccc": ["ddd", "eee"], "ddd": ["hub"], "hub": ["fff"], "eee": ["dac"], "dac": ["fff"], "fff": ["ggg", "hhh"], "ggg": ["out"], "hhh": ["out"]}
        self.assertEqual(count_paths(F, "svr", "out"), 8); self.assertEqual(count_paths(F, "svr", "out", via=("dac", "fft")), 2)
        self.assertEqual(count_paths({"a": ["b"]}, "a", "a"), 1); self.assertEqual(count_paths({}, "a", "b"), 0)
        with self.assertRaises(ValueError): count_paths({"a": ["b"], "b": ["a"]}, "a", "z")
        D = {i: [i + 1, i + 2] for i in range(3000)}; self.assertGreater(count_paths(D, 0, 3000), 0)  # profond : pas de récursion
    def test_days_1_to_4(self):
        """Les 4 jours déjà faits, avec les exemples de l'énoncé (jour 4 : barcodes) et les entrées en cache si présentes."""
        self.assertEqual(sum(min_period(s) for s in "rgbrgbrgbr ?rv o??v???y ??bg?v?? ??b????? ???".split()), 16)
        root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
        p = os.path.join(root, "day03", "input.txt")
        if os.path.exists(p):  # jour 3 P1/P2 : 275 et 906 (réponses acceptées par AoC)
            t = read(p); S = set(find(t, "#")); n1 = n2 = 0
            for (i, j) in S:
                for (k, l) in S:
                    a, b = k - i, l - j
                    if a > 0 and b >= 0 and (k - b, l + a) in S and (i - b, j + a) in S:
                        n2 += 1; n1 += b == 0
            self.assertEqual((n1, n2), (275, 906))
        p = os.path.join(root, "day04", "input.txt")
        if os.path.exists(p):
            L = read(p).split(); self.assertGreater(sum(min_period(s) for s in L), 0)
        p = os.path.join(root, "day01", "input.txt")
        if os.path.exists(p):
            c = Counter(ints(read(p))); self.assertEqual(sum(c.values()), 2008)
if __name__ == "__main__": unittest.main(verbosity=1)
