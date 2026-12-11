# Jour 10 / Day 10 — *Icy Expanse* (l'étendue gelée)

![Claudia sur l'étendue gelée / Claudia on the Icy Expanse](viz/claudia-jour10.png)

*🚂 Arrêt 10 du voyage de l'Avent de Claudia — « Icy Expanse » · Stop 10 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 16 s, ★2 à 0 h 11 min 53 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) : **course A/B** pour les deux parties ; voir le [README du dépôt](../README.md). La partie 2 a pris 11 min 12 s à cause de solveurs trop lents (voir plus bas).

### L'énigme, en deux mots

Le train s'arrête au bord d'un grand lac gelé. Des robots y récoltent des cristaux du temps, chaque groupe de robots étant isolé des autres. Avant la récolte, tous les robots d'un groupe doivent être **en même temps à l'abri**, chacun dans un abri. Notre input : **5 régions** (4, 12, 5, 3 et 2 robots), chacune une rangée de **labyrinthes parfaits** (sans boucle) séparés par des murs de cristaux `#`, avec **un robot `@` et un abri `S` par labyrinthe** (non publié, comme le demande Advent of Code).

- **Partie 1.** On donne des instructions (haut, bas, gauche, droite) à **un robot à la fois** ; pour chaque région, le minimum d'instructions est la somme des plus courts chemins des robots vers leurs abris. On multiplie les minimums des régions. Réponse : **57 388 498 944** (56 × 112 × 96 × 148 × 644).
- **Partie 2.** Le **mode diffusion** : on ne peut plus parler qu'à tout le groupe, et chaque instruction fait bouger **tous les robots qui le peuvent** (ceux qui butent contre un mur restent sur place). Il faut le plus petit nombre d'instructions qui met chaque robot sur un abri en même temps. Réponse : **1 097 652 175** (29 × 25 × 37 × 83 × 493).

L'exemple de l'énoncé (trois régions) donne 28 × 36 × 48 = 48 384 en partie 1 et 21 × 16 × 34 = 11 424 en partie 2 ; toutes nos solutions le retrouvent.

### L'approche gagnante : A\* sur l'état joint, avec la distance exacte de chaque paire de robots

Chaque robot vit dans son compartiment : on numérote ses cases et on précalcule, pour chaque direction, la case où il atterrit (la même si un mur bloque). Les compartiments ne se touchent pas, donc les robots ne se gênent jamais.

**Partie 1 :** un parcours en largeur par robot, puis une affectation robots → abris par programmation dynamique sur des masques (général, mais ici un abri par robot : une simple somme). 

**Partie 2 :** un état est la **position de tous les robots** (un entier en base mixte), une arête est une des 4 directions appliquée à tous. L'espace est énorme : la région à 12 robots a **4,7 millions d'états atteignables**, et un seul état Python coûte environ 250 octets. On cherche avec **A\*** et une heuristique de « base de motifs » :

- pour un robot seul, la distance de labyrinthe jusqu'à son abri ;
- **pour chaque paire de robots**, la **distance exacte** jusqu'au but dans le produit des deux compartiments (une itération de valeur sur ≤ 1 000 cas : une fraction de seconde) ;
- h = le plus grand de ces motifs. Chacun est la distance exacte dans une version simplifiée du problème (on ignore les autres robots), donc **h ne surestime jamais et reste cohérente** : A\* s'arrête au premier état de h = 0, et c'est un optimum.

Résultat : sur les petites régions, le nombre d'états générés tombe de **5 489 → 294** (région 1), **82 279 → 996** (région 2) et **46 183 → 399** (région 3) par rapport à la seule distance de chaque robot. Les régions 4 et 5 (127 et 1 151 cases par labyrinthe) n'utilisent que la distance de chaque robot : 76 641 et 134 141 états. Au total, les deux parties tournent en **~0,5 s en CPython** et **~20 ms en C**.

| Candidate (Python, processus complet) | Idée | Temps |
|---|---|---|
| **`best.py`** ✅ (révisée) | P1 : BFS + affectation ; P2 : A\* + tables exactes de **paires** de robots, robots identiques fusionnés | **0,55 s** les deux parties |
| `solve_a.py` (★1 soumise ; ★2 confirmée) | P1 : BFS + masques ; P2 : A\* avec motifs de **3 robots** (BFS arrière sur le produit des 3 compartiments) | P1 0,04 s, P2 7,5 s (pypy3) |
| `solve_b.py` (★2 soumise ; ★1 confirmée) | P1 : algorithme hongrois de scipy ; P2 : A\* avec motifs de **2 robots** | P1 1 s, P2 4,5 s |

**Pourquoi la partie 2 a pris 11 minutes.** Le journal de la nuit ([`run-log.md`](run-log.md)) montre que les deux premiers solveurs de la partie 2 (lancés à 0 h 00 min 40 s) n'ont rien rendu ; le solveur B a été **tué à 373 s** (code 137, probablement manque de mémoire), A a été réécrit à 0 h 07 puis à 0 h 11, et ce sont les deux versions à motifs de paires/triplets qui ont fini en 4,5 s et 7,5 s. Le code des premiers essais n'a pas été conservé (le gabarit remplace son bloc à chaque lancement) ; les chiffres ci-dessus suggèrent la raison : une recherche sans bonne heuristique (une largeur d'abord sur des tuples de positions, ou A\* avec la seule distance de chaque robot) doit mémoriser des millions d'états Python. Ce qui a débloqué la partie 2, c'est l'idée des **tables exactes de paires** (voir [`notes.md`](notes.md)).

**Les approches perdantes.** Le BFS à l'aveugle sur les états joints (496 503, 4 709 173, 3 469 710, 1 539 861 et 912 167 états atteignables jusqu'à la profondeur de la réponse, selon la région) et A\* avec la seule distance de chaque robot restent possibles en C, mais pas en Python dans le temps d'une course. Un SQL en A\* (voir « Mauvais outil ») a été essayé et abandonné.

### Phase B : le même algorithme dans 7 langages

Tous les ports font comme `best.py` (voir [`ports/README.md`](ports/README.md)) : états en base mixte, tables de paires exactes, A\* par seaux de f. Chacun redonne **exactement 57388498944 et 1097652175** sur l'input, l'exemple de l'énoncé (48384 et 11424) et `tests/mini.txt`. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **C** (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | **29,38 ms** | **29,30 ms** | 17 000 KiB | **20,78 ms** | 204 ms |
| **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | 33,20 ms | 33,13 ms | **15 360 KiB** | — | 11 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 33,87 ms | 33,78 ms | 16 964 KiB | 24,92 ms | 935 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 43,96 ms | 45,50 ms | 26 320 KiB | 26,48 ms | 2 791 ms (cache vide) |
| JavaScript (Node 24.22.3) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 163,05 ms | 256,77 ms | 79 948 KiB | 80,84 ms | — |
| Java (OpenJDK 21.0.13.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 179,75 ms | 328,47 ms | 72 420 KiB | 31,71 ms | 532 ms (`javac`) |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 465,89 ms | 465,73 ms | 243 238 KiB | 215,65 ms | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 505,23 ms | 505,09 ms | 29 292 KiB | 475,26 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 796,78 ms | 796,59 ms | 23 848 KiB | — | 378 ms |
| awk (mawk 1.3.4) — *mauvais outil*, deux parties | [`wrong-tool/icy.awk`](wrong-tool/icy.awk) | 3 766 ms | 3 765 ms | 34 716 KiB | — | — |
| SQL (sqlite3 3.46.1) — *mauvais outil*, partie 1 | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 22,92 ms | 22,85 ms | 6 350 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide : le C (29,4 ms) ; l'assembleur et Rust suivent à 33 ms, dans le bruit l'un de l'autre.** Pour une fois, **l'assembleur n'est pas premier** : le calcul pèse ~20 ms, bien plus que le démarrage, et gcc `-O2` fait mieux que notre assembleur écrit à la main (même algorithme, sans optimisation de bas niveau). Le SQL (22,9 ms) est plus rapide en apparence, mais **il ne fait que la partie 1** (quelques parcours sur de petits arbres), il ne se compare pas. **Le plus économe en mémoire parmi les solutions complètes : l'assembleur, 15 360 KiB** (les tableaux statiques sont réservés en `.bss` et touchés ; C et Rust à ~17 000 KiB) ; le SQL (6 350 KiB) est plus bas, partie 1 seulement.

**Java est 7ᵉ sur 11 au processus complet** (179,8 ms, 72 Mo ; 328 ms de CPU : le JIT et le ramasse-miettes tournent sur d'autres cœurs), mais **4ᵉ en calcul seul une fois réchauffé** (31,7 ms, derrière C 20,8, Rust 24,9 et Go 26,5). **PyPy** calcule 2,2 fois plus vite que CPython (216 contre 475 ms) mais perd au processus complet de peu (466 contre 505 ms, et 243 Mo) ; cette nuit, c'est **pypy3 qui a gagné la course de la partie 2** (7,48 s, d'après [`run-log.md`](run-log.md)). **Le COBOL est 27 fois plus lent que le C** (797 ms), comme les jours précédents (accès aux tables `OCCURS` recalculés, arithmétique dans le moteur d'exécution) ; **l'awk** (3,8 s) paie ses tableaux associatifs à clés texte.

**Comment on a mesuré.** Sur l'input réel (95 lignes, 6 858 octets). Chaque langage a roulé **70 fois** (7 rondes × 10 ; l'awk 28 fois, 4 par ronde, vu ses 3,8 s), en alternant les langages à chaque ronde. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4`. La compilation a été mesurée à part (5 fois, Go avec un cache vide). **Une seule passe** du banc (10 décembre vers 5 h 45, heure de Toronto ; 8 cœurs ; charge 0,7 au départ, 1,4 à la fin), contrairement aux jours précédents où on publiait la seconde de deux passes : les écarts de quelques pour cent entre C, assembleur et Rust sont donc à prendre avec prudence. Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, JavaScript, Java et Python (python3 et PyPy), on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais le découpage des régions et les deux parties sont refaits à chaque fois. 30 itérations réchauffent, puis on prend la médiane de 100 autres (python3 : 2 puis 10 ; PyPy : 5 puis 20). Pas de mesure équivalente en assembleur ni en COBOL.

**Limites, honnêtement.** Une seule machine, un seul jeu de flags. Les ports sont une traduction directe ; ils ne dédoublonnent pas les robots identiques (aucun sur l'input). Les limites de taille sont celles des tableaux statiques (16 robots, 4 096 cases par compartiment, 16 384 seaux).

**Un bogue trouvé par le fuzz.** Dans une paire de robots dont les deux labyrinthes ne permettent pas d'atteindre ensemble leurs abris, la table de la paire donne une distance « infinie » (2²⁹) : sur l'input ça n'arrive jamais, mais 3 entrées aléatoires sur 100 y arrivent. Les 7 ports plaçaient alors l'état dans un seau de f = 2²⁹ et **s'arrêtaient sur un débordement**. Correction : un état de f ≥ 16 384 est une impasse, on l'abandonne (exact : il ne mène jamais au but). `best.py` et l'awk n'avaient pas ce défaut.

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input, l'exemple, `tests/mini.txt` et 100 entrées aléatoires :

1. **SQL pur dans SQLite, partie 1** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Les lignes deviennent une table de cases, les cases voisines une table d'arêtes ; un garde-fou vérifie que chaque compartiment est bien un **arbre** (arêtes = cases − robots). Une **CTE récursive** fait marcher chaque robot sans jamais revenir sur la case précédente : dans un arbre, chaque case est alors atteinte une seule fois, à sa distance exacte (SQL n'a ni file ni « déjà vu »). Une seconde CTE récursive choisit l'affectation robots → abris de coût minimal, une troisième calcule le produit (SQLite n'a pas de `PRODUCT`). **23 ms.**
2. **awk, les deux parties** ([`wrong-tool/icy.awk`](wrong-tool/icy.awk)) : le même A\* que les ports, en tableaux associatifs, bits de masque émulés par des divisions. Les états (≤ 17¹² ≈ 5,8·10¹⁴) restent sous 2⁵³ : exacts en doubles ; les clés de tableau sont formatées en `%.0f` (mawk écrirait `5.8e+14`). **3,8 s.**

**Pourquoi le SQL ne fait pas la partie 2.** J'ai essayé un A\* dans une CTE récursive à **file triée** (`ORDER BY f, g DESC` : SQLite sort les lignes dans cet ordre), l'état étant le texte des positions et les successeurs des sous-requêtes corrélées. C'est correct, mais SQL ne peut pas relire sa propre table pour dédoublonner les états, donc la recherche rejoue des millions de lignes : la région 1 prend 4 s, la région 3 51 s, la région 2 (12 robots) 6 minutes, et la région 5 en demanderait ~4 millions de lignes. Abandonné ; la partie 2 en SQL n'est pas livrée.

### Visualisation

![Aperçu : en haut, la première région de l'exemple, partie 1 (un chemin par robot) et partie 2 (diffusion de 21 instructions) ; en bas, la région 4 de l'input avec les chemins de la partie 1, et la région 5 avec les 493 instructions de la diffusion](viz/jour10-apercu.png)

Animation complète : [`viz/jour10.gif`](viz/jour10.gif) (52 images, 38 s). D'abord l'exemple, robot par robot (8 + 8 + 12 = 28 instructions), puis en diffusion (21 instructions : les robots glissent contre les murs en même temps). Ensuite le vrai input : les 5 régions et leurs chemins de la partie 1, puis la diffusion rejouée sur la région 4 (3 robots, 83 instructions) et sur la région 5 (2 robots dans de grands labyrinthes, 493 instructions). Les suites d'instructions viennent d'un parcours en largeur sur les états joints, indépendant de l'A\* ; le script [`viz/make_viz.py`](viz/make_viz.py) vérifie leurs longueurs contre `best.py`.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 9 déc., 23 h 52 min 11 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart −20 ms, puis −49 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00,14 s | Sortie de l'énigme ; énoncé (T+0,092 s) et input (T+0,098 s) reçus ; extraction automatique : confiance basse, attendu 48 384 |
| 0 h 00 min 15,3 s | Partie 1 : A (BFS + masques) et B (hongrois scipy) écrits et lancés ; **le jumelage de l'exemple est validé par exécution du solveur** (confiance basse → haute) ; python3 et pypy3 en parallèle |
| 0 h 00 min 15,45 s | A fini en 0,04 s (python3, 24 ms) ; B en 0,97 s ; **ils concordent** |
| **0 h 00 min 16,52 s** | **★1 soumise (57388498944), acceptée du premier coup**, **16,5 s après minuit** ; énoncé de la partie 2 chargé 32 ms plus tard |
| 0 h 00 min 40,4 s | Partie 2 : A et B lancés (premières versions, code non conservé) ; rien ne finit |
| 0 h 06 min 53,5 s | **B tué** après 373 s (code 137) |
| 0 h 07 min 19,1 s | A réécrit (31 lignes) ; aucun résultat n'est journalisé pour cette version |
| 0 h 11 min 45,4 s | A (motifs de 3 robots, 63 lignes) et B (motifs de 2 robots, 64 lignes) lancés |
| 0 h 11 min 49,9 s | B fini en 4,48 s ; A fini à 0 h 11 min 52,9 s en 7,48 s (pypy3 gagnant) ; **ils concordent** |
| **0 h 11 min 53,10 s** | **★2 soumise (1097652175), acceptée du premier coup**, **11 min 53,1 s après minuit** |
| matin du 10 déc. | Phase B : ports vérifiés, bogue de débordement corrigé dans les 7 ports, `solve_b.py` réparé, SQL et awk, contre-vérifications, fuzz, banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. La nuit a coûté du temps, pas de mauvaise réponse : les solveurs trop lents n'ont rien soumis.

### Reproduire

```sh
./verify.sh                       # toutes les solutions, sur l'input, l'exemple et tests/mini.txt (32 vérifications)
python3 tests/check_cross.py      # best.py contre une force brute indépendante (40 entrées) et contre solve_a / solve_b (15)
tests/fuzz.sh 100                 # entrées aléatoires : 7 ports, awk et SQL contre best.py
python3 bench/bench.py            # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 13 min)
python3 viz/make_viz.py           # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt        # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (les trois régions d'exemple de l'énoncé), non publié, contient l'exemple. `solve_b.py` demande `scipy` et `numpy` (`pip install --user scipy`).

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:16, ★2 at 00:11:53 (Toronto time). No rejected answer.
> Solved, verified and submitted fully automatically by an AI agent (Grok Bot): **A/B race** for both parts; see the [repository README](../README.md). Part 2 took 11 min 12 s because the first solvers were too slow (see below).

### The puzzle in a nutshell

The train stops next to a big frozen lake. Robots harvest time crystals there, each group of robots isolated from the others. Before harvesting, all the robots of a group must be **in a shelter at the same time**, one per shelter. Our input: **5 regions** (4, 12, 5, 3 and 2 robots), each a row of **perfect mazes** (no loops) separated by walls of crystals `#`, with **one robot `@` and one shelter `S` per maze** (not published, as Advent of Code asks).

- **Part 1.** You instruct **one robot at a time** (up, down, left, right); for each region the minimum number of instructions is the sum of the robots' shortest paths to their shelters. Multiply the regions' minimums. Answer: **57,388,498,944** (56 × 112 × 96 × 148 × 644).
- **Part 2.** **Broadcast mode**: you can only talk to the whole group, and each instruction moves **every robot that can move** (those bumping into a wall stay put). Find the fewest instructions that put every robot on a shelter simultaneously. Answer: **1,097,652,175** (29 × 25 × 37 × 83 × 493).

The statement's example (three regions) gives 28 × 36 × 48 = 48,384 in part 1 and 21 × 16 × 34 = 11,424 in part 2; all our solutions reproduce it.

### The winning approach: A\* on the joint state, with the exact distance of every pair of robots

Each robot lives in its own compartment: we number its cells and precompute, for each direction, the cell where it lands (the same cell if a wall blocks it). Compartments don't touch, so robots never get in each other's way.

**Part 1:** one breadth-first search per robot, then a robots → shelters assignment by dynamic programming over masks (general, but here one shelter per robot: a plain sum).

**Part 2:** a state is the **position of every robot** (a mixed-radix integer), an edge is one of the 4 directions applied to everyone. The space is huge: the 12-robot region has **4.7 million reachable states**, and one Python state costs about 250 bytes. We search with **A\*** and a "pattern database" heuristic:

- for a single robot, the maze distance to its shelter;
- **for each pair of robots**, the **exact distance** to the goal in the product of the two compartments (one value iteration over ≤ 1,000 cases: a fraction of a second);
- h = the largest of these patterns. Each is the exact distance in a simplified version of the problem (ignoring the other robots), so **h never overestimates and is consistent**: A\* stops at the first state with h = 0, and it is optimal.

Result: on the small regions, the number of generated states falls from **5,489 → 294** (region 1), **82,279 → 996** (region 2) and **46,183 → 399** (region 3) compared with each robot's distance alone. Regions 4 and 5 (127 and 1,151 cells per maze) use only each robot's distance: 76,641 and 134,141 states. Altogether both parts run in **~0.5 s in CPython** and **~20 ms in C**.

| Candidate (Python, full process) | Idea | Time |
|---|---|---|
| **`best.py`** ✅ (revised) | P1: BFS + assignment; P2: A\* + exact tables for **pairs** of robots, identical robots merged | **0.55 s** both parts |
| `solve_a.py` (★1 submitted; ★2 confirmed) | P1: BFS + masks; P2: A\* with patterns of **3 robots** (backward BFS on the product of 3 compartments) | P1 0.04 s, P2 7.5 s (pypy3) |
| `solve_b.py` (★2 submitted; ★1 confirmed) | P1: scipy's Hungarian algorithm; P2: A\* with patterns of **2 robots** | P1 1 s, P2 4.5 s |

**Why part 2 took 11 minutes.** The night's log ([`run-log.md`](run-log.md)) shows that the first two part-2 solvers (launched at 00:00:40) returned nothing; solver B was **killed at 373 s** (code 137, probably out of memory), A was rewritten at 00:07 then 00:11, and the two pair/triple pattern versions finished in 4.5 s and 7.5 s. The first attempts' code wasn't kept (the template replaces its block at each launch); the figures above suggest the reason: a search without a good heuristic (a breadth-first search over position tuples, or A\* with each robot's distance alone) has to remember millions of Python states. What unblocked part 2 was the idea of **exact pair tables** (see [`notes.md`](notes.md), in French).

**The losing approaches.** Blind BFS over joint states (496,503, 4,709,173, 3,469,710, 1,539,861 and 912,167 reachable states up to the answer's depth, per region) and A\* with each robot's distance alone remain possible in C, but not in Python within the time of a race. An SQL A\* (see "Wrong tool") was tried and abandoned.

### Phase B: the same algorithm in 7 languages

All ports do as `best.py` does (see [`ports/README.md`](ports/README.md), in French): mixed-radix states, exact pair tables, A\* with f buckets. Each prints **exactly 57388498944 and 1097652175** on the input, the statement's example (48384 and 11424) and `tests/mini.txt`. No port dropped.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Compile |
|---|---|---|---|---|---|---|
| 🥇 **C** (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | **29.38 ms** | **29.30 ms** | 17,000 KiB | **20.78 ms** | 204 ms |
| **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | 33.20 ms | 33.13 ms | **15,360 KiB** | — | 11 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 33.87 ms | 33.78 ms | 16,964 KiB | 24.92 ms | 935 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 43.96 ms | 45.50 ms | 26,320 KiB | 26.48 ms | 2,791 ms (empty cache) |
| JavaScript (Node 24.22.3) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 163.05 ms | 256.77 ms | 79,948 KiB | 80.84 ms | — |
| Java (OpenJDK 21.0.13.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 179.75 ms | 328.47 ms | 72,420 KiB | 31.71 ms | 532 ms (`javac`) |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 465.89 ms | 465.73 ms | 243,238 KiB | 215.65 ms | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 505.23 ms | 505.09 ms | 29,292 KiB | 475.26 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 796.78 ms | 796.59 ms | 23,848 KiB | — | 378 ms |
| awk (mawk 1.3.4) — *wrong tool*, both parts | [`wrong-tool/icy.awk`](wrong-tool/icy.awk) | 3,766 ms | 3,765 ms | 34,716 KiB | — | — |
| SQL (sqlite3 3.46.1) — *wrong tool*, part 1 | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 22.92 ms | 22.85 ms | 6,350 KiB | — | — |

![Median wall time of the full process vs peak memory (RSS)](bench/efficacite.png)

**Fastest: C (29.4 ms); assembly and Rust follow at 33 ms, within noise of each other.** For once, **assembly is not first**: the computation weighs ~20 ms, much more than startup, and gcc `-O2` beats our hand-written assembly (same algorithm, no low-level tuning). SQL (22.9 ms) looks faster, but **it only does part 1** (a few walks over small trees), so it isn't comparable. **Most frugal in memory among complete solutions: assembly, 15,360 KiB** (static arrays reserved in `.bss` and touched; C and Rust at ~17,000 KiB); SQL (6,350 KiB) is lower, part 1 only.

**Java is 7th of 11 for the full process** (179.8 ms, 72 MB; 328 ms of CPU: the JIT and garbage collector run on other cores), but **4th in compute-only once warmed up** (31.7 ms, behind C 20.8, Rust 24.9 and Go 26.5). **PyPy** computes 2.2× faster than CPython (216 vs 475 ms) but narrowly loses on the full process (466 vs 505 ms, and 243 MB); last night it was **pypy3 that won the part-2 race** (7.48 s, per [`run-log.md`](run-log.md)). **COBOL is 27× slower than C** (797 ms), as on previous days (`OCCURS` table accesses recomputed, arithmetic through the runtime); **awk** (3.8 s) pays for its string-keyed associative arrays.

**How we measured.** On the real input (95 lines, 6,858 bytes). Each language ran **70 times** (7 rounds × 10; awk 28 times, 4 per round, given its 3.8 s), alternating languages every round. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`. Compilation was measured separately (5 times, Go with an empty cache). **A single pass** of the bench (Dec 10, around 5:45 AM Toronto time; 8 cores; load 0.7 at start, 1.4 at the end), unlike previous days where the second of two passes was published: differences of a few percent between C, assembly and Rust should be taken with caution. The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, JavaScript, Java and Python (python3 and PyPy) we also timed the computation *inside* the process: the file is already in memory, but region splitting and both parts are redone every time. 30 iterations warm up, then the median of 100 more (python3: 2 then 10; PyPy: 5 then 20). No equivalent measurement for assembly or COBOL.

**Limits, honestly.** One machine, one set of flags. The ports are a direct translation; they don't merge identical robots (none on the input). Size limits are those of the static arrays (16 robots, 4,096 cells per compartment, 16,384 buckets).

**A bug found by the fuzz.** In a pair of robots whose two mazes can't reach their shelters together, the pair table gives an "infinite" distance (2²⁹): never on the input, but 3 random inputs out of 100 hit it. The 7 ports then put the state in an f = 2²⁹ bucket and **stopped on an overflow**. Fix: a state with f ≥ 16,384 is a dead end and is dropped (exact: it never reaches the goal). `best.py` and awk didn't have this flaw.

### Wrong tool, right answer

Two solutions with no "normal" programming language, checked on the input, the example, `tests/mini.txt` and 100 random inputs:

1. **Pure SQL in SQLite, part 1** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Lines become a table of cells, neighbouring cells a table of edges; a guard checks that each compartment is a **tree** (edges = cells − robots). A **recursive CTE** walks each robot without ever stepping back to the previous cell: in a tree, each cell is then reached exactly once, at its exact distance (SQL has no queue and no "already seen"). A second recursive CTE picks the minimum-cost robots → shelters assignment, a third computes the product (SQLite has no `PRODUCT`). **23 ms.**
2. **awk, both parts** ([`wrong-tool/icy.awk`](wrong-tool/icy.awk)): the same A\* as the ports, in associative arrays, mask bits emulated by divisions. States (≤ 17¹² ≈ 5.8·10¹⁴) stay below 2⁵³: exact in doubles; array keys are formatted with `%.0f` (mawk would write `5.8e+14`). **3.8 s.**

**Why SQL doesn't do part 2.** I tried an A\* in a recursive CTE with a **sorted queue** (`ORDER BY f, g DESC`: SQLite pops rows in that order), the state being the text of the positions and successors correlated subqueries. It's correct, but SQL can't re-read its own table to deduplicate states, so the search replays millions of rows: region 1 takes 4 s, region 3 51 s, region 2 (12 robots) 6 minutes, and region 5 would need ~4 million rows. Abandoned; part 2 in SQL is not delivered.

### Visualization

![Preview: top, the first example region, part 1 (one path per robot) and part 2 (21-instruction broadcast); bottom, input region 4 with part-1 paths, and region 5 with the 493-instruction broadcast](viz/jour10-apercu.png)

Full animation: [`viz/jour10.gif`](viz/jour10.gif) (52 frames, 38 s). First the example, robot by robot (8 + 8 + 12 = 28 instructions), then in broadcast mode (21 instructions: the robots slide against the walls together). Then the real input: the 5 regions with their part-1 paths, then the broadcast replayed on region 4 (3 robots, 83 instructions) and on region 5 (2 robots in big mazes, 493 instructions). The instruction sequences come from a breadth-first search over joint states, independent of the A\*; the script [`viz/make_viz.py`](viz/make_viz.py) checks their lengths against `best.py`.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 9, 23:52:11 | Wait for midnight started; clock synchronized with the server (offset −20 ms, then −49 ms at 23:59:38) |
| 00:00:00.14 | Puzzle released; statement (T+0.092 s) and input (T+0.098 s) received; automatic extraction: low confidence, expected 48,384 |
| 00:00:15.3 | Part 1: A (BFS + masks) and B (scipy Hungarian) written and launched; **the example pairing is validated by running the solver** (low → high confidence); python3 and pypy3 in parallel |
| 00:00:15.45 | A done in 0.04 s (python3, 24 ms); B in 0.97 s; **they agree** |
| **00:00:16.52** | **★1 submitted (57388498944), accepted on the first try**, **16.5 s after midnight**; part-2 statement loaded 32 ms later |
| 00:00:40.4 | Part 2: A and B launched (first versions, code not kept); nothing finishes |
| 00:06:53.5 | **B killed** after 373 s (code 137) |
| 00:07:19.1 | A rewritten (31 lines); no result is logged for that version |
| 00:11:45.4 | A (3-robot patterns, 63 lines) and B (2-robot patterns, 64 lines) launched |
| 00:11:49.9 | B done in 4.48 s; A done at 00:11:52.9 in 7.48 s (pypy3 winning); **they agree** |
| **00:11:53.10** | **★2 submitted (1097652175), accepted on the first try**, **11 min 53.1 s after midnight** |
| Dec 10 morning | Phase B: ports verified, overflow bug fixed in all 7 ports, `solve_b.py` repaired, SQL and awk, cross-checks, fuzz, bench, animation, this write-up |

**Wrong answers: none.** One submission per part, two right answers. The night cost time, not a wrong answer: the too-slow solvers submitted nothing.

### Reproduce

```sh
./verify.sh                       # every solution, on the input, the example and tests/mini.txt (32 checks)
python3 tests/check_cross.py      # best.py vs an independent brute force (40 inputs) and vs solve_a / solve_b (15)
tests/fuzz.sh 100                 # random inputs: 7 ports, awk and SQL against best.py
python3 bench/bench.py            # full benchmark (wall, CPU, RSS, compute only; ≈ 13 min)
python3 viz/make_viz.py           # regenerates the GIF and the preview
ports/asm/run.sh input.txt        # one language at a time (each folder has its run.sh)
```

`example.txt` (the statement's three example regions), unpublished, holds the example. `solve_b.py` needs `scipy` and `numpy` (`pip install --user scipy`).
