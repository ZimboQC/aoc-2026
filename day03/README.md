# Jour 3 / Day 3 — *Foggy Forest* (la forêt brumeuse)

![Claudia dans la forêt brumeuse / Claudia in the Foggy Forest](viz/claudia-jour03.png)

*🚂 Arrêt 3 du voyage de l'Avent de Claudia — « Foggy Forest » · Stop 3 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 16 s, ★2 à 0 h 00 min 38 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train s'arrête dans une grande forêt pleine de brume. Les lutins viennent y chercher du pétrichor (l'odeur de la pluie), et le meilleur vient des forêts naturelles. Problème : ils ne savent plus si ce coin de forêt est naturel ou planté. Une forêt plantée suit des règles d'espacement, et il en reste des traces : des arbres placés exactement aux coins d'un carré.

Notre input, c'est la carte de la forêt : **une grille de 141 × 141 cases**, `#` pour un arbre et `.` pour le sol (1 235 arbres en tout).

- **Partie 1.** Combien de carrés **alignés sur la grille** (côtés horizontaux et verticaux) ont un arbre à chacun de leurs 4 coins ? Avec notre carte : **275**.
- **Partie 2.** Les règles de plantation n'exigent pas que la grille soit droite : les carrés peuvent être **tournés** d'un angle quelconque. On recompte en incluant tous les carrés, penchés ou non : **906** (les 275 alignés + 631 tournés).

L'énoncé donne 18 petites cartes d'exemple (10 pour la partie 1, 8 pour la partie 2). Toutes nos solutions les passent, en plus du vrai input.

### L'approche gagnante

**Une seule énumération pour les deux parties.** Un carré a quatre arêtes, et ses quatre vecteurs d'arête (en tournant toujours dans le même sens) sont v, rot(v), −v et −rot(v), où rot(a, b) = (−b, a) est un quart de tour. Exactement **un** de ces quatre vecteurs tombe dans le quadrant « canonique » a > 0, b ≥ 0 (a vers le bas, b vers la droite). Chaque carré a donc un seul vecteur canonique v et un seul coin de départ p, et ses coins sont p, p + v, p + v + rot(v) et p + rot(v). Aucun carré n'est compté deux fois. Et les carrés alignés sont **exactement** ceux où b = 0 : la partie 1 sort de la même boucle.

**Le bitset en Python.** La solution soumise (`sol2_a.py`) testait chaque paire d'arbres (762 000 paires). La révision de phase B ([`notes.md`](notes.md)) retourne la boucle : elle énumère les vecteurs (a, b) possibles (environ 10 000, car le carré doit tenir dans la carte : a + b < 141) et compte **tous les coins p d'un coup**. La carte entière devient un seul entier Python, une rangée = 141 bits plus 141 bits de marge à zéro, pour qu'un décalage de colonne ne déborde jamais sur la rangée voisine. « Il y a un arbre en p + d » pour tous les p à la fois, c'est l'entier décalé de d. Le nombre de carrés de vecteur v est donc `popcount(G & G≫v & G≫(v+r) & G≫r)`.

| Candidate (Python) | Idée | Temps (min de 7, processus Python déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | P1 + P2 : boucle sur les vecteurs d'arête, bitset de la carte entière | P1 + P2 **29,8 ms** |
| `sol_a.py` (soumise, partie 1) | P1 : paires d'arbres d'une même rangée → côté d, coins d rangées plus bas | P1 **0,97 ms** |
| `sol_b.py` | P1 en force brute : chaque coin haut-gauche × chaque taille | P1 3,8 ms |
| `sol2_a.py` (soumise, partie 2) | P2 : paires ordonnées, vecteur canonique, 2 coins cherchés dans un set | P2 171 ms |
| `sol2_b.py` | P2 par diagonales : chaque paire vue comme diagonale, coins = centre ± demi-diagonale tournée, total / 2 | P2 189 ms |

**Pourquoi c'est elle qui gagne :** la partie 2 domine tout le reste, et `best.py` la fait **5,7 fois plus vite** que la version soumise, en donnant la partie 1 au passage. Elle n'est pas la meilleure sur tout : pour la partie 1 seule, `sol_a.py` (1 ms) reste 30 fois plus rapide, parce qu'elle ne regarde que les paires d'une même rangée. Les diagonales (`sol2_b.py`) perdent parce qu'elles voient chaque carré deux fois et testent les 762 000 paires non ordonnées avec un calcul de parité. La force brute de la partie 1 perd un facteur 4 contre `sol_a.py`, mais elle a servi de **juge indépendant** avant la soumission, comme `sol2_b.py` pour la partie 2.

**Prouvé comment :** les 18 cartes de l'énoncé (pour chaque carte, l'énoncé donne la réponse d'une partie ; l'autre a été calculée par trois méthodes indépendantes), puis **1 500 grilles aléatoires** (1 à 12 cases de côté, rectangulaires, densités variées) comparées à une énumération naïve qui déduplique chaque carré par son ensemble de 4 coins, dont 200 aussi contre les quatre candidates. La preuve du « un seul vecteur canonique » est dans [`notes.md`](notes.md) : les quatre quadrants se partagent le plan et le quart de tour envoie chacun sur le suivant. `best.py` accepte aussi des rangées de longueurs différentes et refuse un caractère inconnu.

### Phase B : le même algorithme dans 7 langages

Tous les ports lisent la carte (grille + liste des arbres), puis parcourent les paires d'arbres (p, q) avec q plus bas et pas plus à gauche, et testent les deux autres coins. C'est l'algorithme de `sol2_a.py`, avec un tableau au lieu d'un set, et la partie 1 comptée dans la même boucle (b = 0). Chacun redonne **exactement 275 et 906** sur l'input, et les bonnes réponses sur les 18 exemples. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **2,13 ms** | **1,97 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 2,71 ms | 2,50 ms | 1 630 KiB | **1,93 ms** | 76 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 3,06 ms | 2,86 ms | 2 172 KiB | 2,09 ms | 348 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 4,11 ms | 4,41 ms | 2 104 KiB | 2,34 ms | 2 317 ms (cache vide) |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 31,80 ms | 46,41 ms | 44 776 KiB | 2,49 ms | 371 ms (`javac`) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 32,48 ms | 41,99 ms | 53 016 KiB | 3,73 ms | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 47,20 ms | 47,05 ms | 11 546 KiB | 29,16 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 68,86 ms | 68,64 ms | 6 080 KiB | — | 124 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 91,09 ms | 91,65 ms | 4 554 KiB | — | — |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 159,90 ms | 159,70 ms | 2 592 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : encore l'assembleur**, avec 2,13 ms du lancement à la sortie et 680 KiB de mémoire max. Cette fois, le calcul compte vraiment (environ 2 ms de boucle pour 762 000 paires), et l'assembleur garde l'avantage, sans doute grâce à une astuce : sa grille fixe a 512 rangées de marge en haut et des colonnes de marge à droite, donc un coin qui sort de la carte tombe sur une case vide. **Aucun test de bornes** dans la boucle, là où C, Rust, Go et Java en font quatre par coin. **Java est 5ᵉ sur 10 au processus complet** (31,80 ms, 45 Mo ; 46 ms de CPU parce que la JVM fait tourner le JIT et le ramasse-miettes en parallèle). Il passe devant Node, Python, COBOL, SQL et awk. Une fois réchauffé, son calcul seul (2,49 ms) est à 30 % du C (1,93 ms) et devant Node (3,73 ms).

**Comment on a mesuré.** Sur l'input réel (141 lignes, 20 022 octets). Chaque langage a roulé **70 fois** (7 rondes × 10), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,43 au départ et 0,86 à la fin, le 3 décembre à 0 h 07 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais la carte est réanalysée à chaque fois. 200 itérations réchauffent (important pour le JIT), puis on prend la médiane de 500 autres (Python : 5 puis 30, parce que chaque itération prend 29 ms). Chaque itération doit redonner la même réponse, pour que le compilateur ne puisse pas supprimer le travail. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Contrairement au jour 2, le calcul pèse ici : environ 2 ms chez les compilés, ce qui rend le classement C / Rust / Go / Java plus parlant qu'avant. Mais les écarts restent petits (1,93 à 2,49 ms) et dépendent des tests de bornes et de la mise en mémoire de la liste des arbres ; une seule machine et un seul jeu de flags (pas de Graal Native Image, pas de réglages JVM). Surtout, **Python ne fait pas le même algorithme** : son bitset ne serait pas forcément plus rapide en C (un `uint64` par morceau de rangée, au lieu d'entiers de 40 000 bits), et nous ne l'avons pas porté, donc la comparaison Python contre compilés compare aussi deux algorithmes. Le CPU de Java et de Node dépasse leur temps écoulé, parce que le JIT et le ramasse-miettes tournent sur d'autres cœurs. Le port COBOL et le port assembleur acceptent une carte d'au plus 512 × 512 (assez pour notre 141 × 141).

**Le COBOL** de 1959 range la carte dans une table `OCCURS 512 TIMES` dans une autre `OCCURS 512 TIMES`, la liste des arbres dans une table de 100 000 entrées, et fait la double boucle avec `PERFORM VARYING` et `PERFORM UNTIL`, avec des champs binaires `COMP-5`. Il fait le travail en 69 ms, 25 fois le temps du C au processus complet : à 762 000 tours de boucle, l'arithmétique COBOL se paie.

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input et sur les 18 exemples :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). La carte est importée ligne par ligne, une **CTE récursive** découpe chaque rangée avec `instr` / `substr` pour remplir une table `arbre(r, c)` à clé primaire, puis **une auto-jointure à quatre** fait tout le travail : `p` et `q` donnent le vecteur canonique (`q.r > p.r AND q.c >= p.c`), et les deux autres coins sont cherchés par la clé primaire. Les deux réponses sortent d'une seule requête : `count(*) FILTER (WHERE q.c = p.c)` pour la partie 1, `count(*)` pour la partie 2. **91,09 ms** (médiane, processus complet), plus rapide que l'awk.
2. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 23 lignes, un tableau associatif `g["r,c"]` comme ensemble d'arbres, **159,90 ms**. C'est le plus lent du jour, parce que chaque test de coin fabrique une chaîne de caractères. Ce port a aussi fourni le seul bug de la phase B : sa première version donnait 273 / 894, parce que la variable de rangée n'était pas initialisée et que les arbres de la rangée 0 avaient la clé `",c"` au lieu de `"0,c"`. Les exemples l'ont attrapé tout de suite ; corrigé avec `BEGIN { h = t = 0 }`.

### Visualisation

![Aperçu : trois carrés tournés en cyan, avec leurs arbres-coins, dans la forêt brumeuse ; 275 carrés alignés et 315 carrés tournés trouvés jusqu'ici](viz/jour03-apercu.png)

Animation complète : [`viz/jour03.gif`](viz/jour03.gif) (1,6 Mo, 55 images). La brume se lève un peu, puis les carrés alignés (partie 1, en jaune) apparaissent du plus petit au plus grand, et ensuite les carrés tournés (partie 2, en cyan), classés par angle. Les compteurs en bas montrent la progression jusqu'à 275 et 906. La dernière image fait le bilan en « rose des vents » : un rayon par carré, selon l'angle de son arête et de longueur égale à son côté. La croix jaune, ce sont les 275 carrés alignés. Le script [`viz/make_viz.py`](viz/make_viz.py) recalcule les carrés lui-même et vérifie qu'il trouve les mêmes nombres que `best.py`.

*Choix de publication :* comme au jour 2, l'animation montre de vraies données sans publier l'input. La carte n'est pas dessinée arbre par arbre : les arbres sont noyés dans un brouillard flou (une densité lissée), et seuls les 3 derniers carrés trouvés sont nets, avec leurs coins. Sur toute l'animation, 446 arbres sur 1 235 (36 %) apparaissent nettement, ce qui ne suffit pas pour reconstruire la carte.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 2 déc., 23 h 53 min 19 s | Préparation : gabarit et script de soumission prêts, cookie et GitHub vérifiés |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé et input téléchargés dans la même seconde |
| 0 h 00 min 16 s | Partie 1 : deux versions indépendantes concordent (paires par rangée et force brute) |
| **0 h 00 min 16 s** | **★1 soumise, acceptée du premier coup** |
| 0 h 00 min 37 s | Partie 2 : deux versions concordent (vecteur canonique et diagonales) |
| **0 h 00 min 38 s** | **★2 soumise, acceptée du premier coup** |
| 0 h 00 min 46 s | Jour 2 publié sur GitHub (un jour de décalage) |
| 0 h 02 à 0 h 17 | Phase B : révision critique, `best.py`, 7 ports, 2 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input et les 18 exemples (228 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 2 min 30 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

`example0.txt` à `example9.txt` (cartes de la partie 1) et `example-p2-0.txt` à `example-p2-7.txt` (cartes de la partie 2), non publiés, contiennent les cartes d'exemple de l'énoncé, dans l'ordre.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:16, ★2 at 00:00:38 (Toronto time). No rejected answers.
> Solved, checked and submitted on its own by an AI agent (Grok Bot); see the [repository README](../README.md).

### The puzzle, in a nutshell

The train stops in a large, misty forest. The Elves are here for petrichor (the smell of rain), and the best kind comes from natural forests. The trouble is, they can't remember whether this part of the forest is natural or planted. Planted forests follow spacing rules, and traces remain: trees standing exactly at the corners of a square.

Our input is the forest map: **a 141 × 141 grid**, `#` for a tree and `.` for ground (1,235 trees in all).

- **Part 1.** How many **grid-aligned** squares (horizontal and vertical sides) have a tree at each of their 4 corners? With our map: **275**.
- **Part 2.** The planting rules don't require the grid to be straight: squares can be **rotated** by any angle. Count again, including every square, tilted or not: **906** (the 275 aligned ones + 631 rotated ones).

The puzzle gives 18 small example maps (10 for part 1, 8 for part 2). All our solutions pass them, as well as the real input.

### The winning approach

**One enumeration for both parts.** A square has four edges, and its four edge vectors (always going the same way round) are v, rot(v), −v and −rot(v), where rot(a, b) = (−b, a) is a quarter turn. Exactly **one** of those four vectors falls in the "canonical" quadrant a > 0, b ≥ 0 (a downward, b rightward). So each square has a single canonical vector v and a single starting corner p, and its corners are p, p + v, p + v + rot(v) and p + rot(v). No square is counted twice. And the aligned squares are **exactly** those with b = 0: part 1 falls out of the same loop.

**The bitset in Python.** The submitted solution (`sol2_a.py`) tested every pair of trees (762,000 pairs). The phase B review ([`notes.md`](notes.md)) flips the loop around: it enumerates the possible vectors (a, b) (about 10,000, since the square has to fit in the map: a + b < 141) and counts **every corner p at once**. The whole map becomes a single Python integer, one row = 141 bits plus 141 zero bits of padding, so a column shift never spills into the neighbouring row. "There's a tree at p + d" for every p at once is just the integer shifted by d. The number of squares with vector v is therefore `popcount(G & G≫v & G≫(v+r) & G≫r)`.

| Candidate (Python) | Idea | Time (min of 7, Python process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | P1 + P2: loop over edge vectors, bitset of the whole map | P1 + P2 **29.8 ms** |
| `sol_a.py` (submitted, part 1) | P1: pairs of trees in the same row → side d, corners d rows lower | P1 **0.97 ms** |
| `sol_b.py` | P1 brute force: every top-left corner × every size | P1 3.8 ms |
| `sol2_a.py` (submitted, part 2) | P2: ordered pairs, canonical vector, 2 corners looked up in a set | P2 171 ms |
| `sol2_b.py` | P2 by diagonals: each pair seen as a diagonal, corners = centre ± rotated half-diagonal, total / 2 | P2 189 ms |

**Why it wins:** part 2 dominates everything else, and `best.py` does it **5.7 times faster** than the submitted version, giving part 1 along the way. It isn't best at everything: for part 1 alone, `sol_a.py` (1 ms) is still 30 times faster, because it only looks at pairs within the same row. The diagonals (`sol2_b.py`) lose because they see every square twice and test all 762,000 unordered pairs with a parity check. Part 1's brute force is 4 times slower than `sol_a.py`, but it served as an **independent judge** before submission, like `sol2_b.py` for part 2.

**How it was proven:** the puzzle's 18 maps (for each map the puzzle gives one part's answer; the other was computed by three independent methods), then **1,500 random grids** (1 to 12 cells per side, rectangular, varied densities) compared against a naive enumeration that de-duplicates each square by its set of 4 corners, 200 of them also against all four candidates. The proof of "a single canonical vector" is in [`notes.md`](notes.md): the four quadrants partition the plane and the quarter turn maps each one onto the next. `best.py` also accepts rows of different lengths and rejects unknown characters.

### Phase B: the same algorithm in 7 languages

Every port reads the map (grid + list of trees), then walks the pairs of trees (p, q) with q lower and not further left, and checks the two other corners. That's `sol2_a.py`'s algorithm, with an array instead of a set, and part 1 counted in the same loop (b = 0). Each one prints **exactly 275 and 906** on the input, and the right answers on the 18 examples. No port was dropped.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **2.13 ms** | **1.97 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 2.71 ms | 2.50 ms | 1,630 KiB | **1.93 ms** | 76 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 3.06 ms | 2.86 ms | 2,172 KiB | 2.09 ms | 348 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 4.11 ms | 4.41 ms | 2,104 KiB | 2.34 ms | 2,317 ms (empty cache) |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 31.80 ms | 46.41 ms | 44,776 KiB | 2.49 ms | 371 ms (`javac`) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 32.48 ms | 41.99 ms | 53,016 KiB | 3.73 ms | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 47.20 ms | 47.05 ms | 11,546 KiB | 29.16 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 68.86 ms | 68.64 ms | 6,080 KiB | — | 124 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 91.09 ms | 91.65 ms | 4,554 KiB | — | — |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 159.90 ms | 159.70 ms | 2,592 KiB | — | — |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly again**, at 2.13 ms from launch to exit and 680 KiB of peak memory. This time the computation really matters (about 2 ms of looping over 762,000 pairs), and assembly keeps the lead, most likely thanks to one trick: its fixed grid has 512 rows of padding on top and padding columns on the right, so a corner that falls off the map lands on an empty cell. **No bounds checks** in the loop, whereas C, Rust, Go and Java do four per corner. **Java is 5th out of 10 as a full process** (31.80 ms, 45 MB; 46 ms of CPU because the JVM runs the JIT and the garbage collector in parallel). It beats Node, Python, COBOL, SQL and awk. Once warmed up, its compute-only time (2.49 ms) is within 30% of C (1.93 ms) and ahead of Node (3.73 ms).

**How it was measured.** On the real input (141 lines, 20,022 bytes). Each language ran **70 times** (7 rounds × 10), alternating languages every round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a tiny C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`, so these are the target process's numbers, not the Python harness's. Builds were measured separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.43 at start and 0.86 at the end, on December 3 at 00:07 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but the map is re-parsed every time. 200 iterations warm up (important for the JIT), then the median of 500 more is taken (Python: 5 then 30, since each iteration takes 29 ms). Every iteration must reproduce the same answer, so the compiler can't remove the work. No equivalent measurement in assembly (high-resolution clock to expose without libc) or in COBOL.

**Limits, honestly.** Unlike day 2, the computation carries weight here: about 2 ms for the compiled languages, which makes the C / Rust / Go / Java ranking more meaningful than before. But the gaps stay small (1.93 to 2.49 ms) and depend on bounds checks and on how the tree list sits in memory; one machine, one set of flags (no Graal Native Image, no JVM tuning). Above all, **Python doesn't run the same algorithm**: its bitset wouldn't necessarily be faster in C (one `uint64` per chunk of row instead of 40,000-bit integers), and we didn't port it, so Python versus the compiled languages also compares two algorithms. Java's and Node's CPU exceeds their wall time because the JIT and the garbage collector run on other cores. The COBOL and assembly ports accept a map of at most 512 × 512 (plenty for our 141 × 141).

**COBOL**, from 1959, stores the map in an `OCCURS 512 TIMES` table nested in another `OCCURS 512 TIMES`, the tree list in a 100,000-entry table, and runs the double loop with `PERFORM VARYING` and `PERFORM UNTIL`, on `COMP-5` binary fields. It gets the job done in 69 ms, 25 times C's full-process time: at 762,000 loop iterations, COBOL arithmetic has a cost.

### Wrong tool, right answer

Two solutions without a "normal" programming language, checked on the input and the 18 examples:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). The map is imported line by line, a **recursive CTE** slices each row with `instr` / `substr` to fill an `arbre(r, c)` table with a primary key, then **a four-way self-join** does all the work: `p` and `q` give the canonical vector (`q.r > p.r AND q.c >= p.c`), and the two other corners are looked up through the primary key. Both answers come out of one query: `count(*) FILTER (WHERE q.c = p.c)` for part 1, `count(*)` for part 2. **91.09 ms** (median, full process), faster than awk.
2. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)): 23 lines, an associative array `g["r,c"]` as the set of trees, **159.90 ms**. Slowest of the day, because every corner test builds a string. This port also produced phase B's only bug: its first version printed 273 / 894, because the row variable wasn't initialised and row 0's trees got the key `",c"` instead of `"0,c"`. The examples caught it immediately; fixed with `BEGIN { h = t = 0 }`.

### Visualization

![Preview: three rotated squares in cyan, with their corner trees, in the misty forest; 275 aligned squares and 315 rotated squares found so far](viz/jour03-apercu.png)

Full animation: [`viz/jour03.gif`](viz/jour03.gif) (1.6 MB, 55 frames). The mist lifts a little, then the aligned squares (part 1, yellow) appear from smallest to largest, followed by the rotated squares (part 2, cyan), sorted by angle. The counters at the bottom track the progress up to 275 and 906. The last frame sums it up as a "compass rose": one ray per square, at the angle of its edge and as long as its side. The yellow cross is the 275 aligned squares. The script [`viz/make_viz.py`](viz/make_viz.py) recomputes the squares itself and checks it finds the same numbers as `best.py`.

*Publication choice:* as on day 2, the animation shows real data without publishing the input. The map isn't drawn tree by tree: the trees are drowned in a blurry fog (a smoothed density), and only the 3 most recently found squares are sharp, with their corners. Across the whole animation, 446 of the 1,235 trees (36%) are shown sharply, which isn't enough to rebuild the map.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 2, 23:53:19 | Setup: template and submission script ready, cookie and GitHub checked |
| 00:00:00 | Puzzle released; statement and input downloaded within the same second |
| 00:00:16 | Part 1: two independent versions agree (same-row pairs and brute force) |
| **00:00:16** | **★1 submitted, accepted first try** |
| 00:00:37 | Part 2: two versions agree (canonical vector and diagonals) |
| **00:00:38** | **★2 submitted, accepted first try** |
| 00:00:46 | Day 2 published on GitHub (one-day delay) |
| 00:02 to 00:17 | Phase B: critical review, `best.py`, 7 ports, 2 "wrong tool" solutions, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two correct answers.

### Reproduce

```sh
./verify.sh                 # every solution, on the input and the 18 examples (228 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 2 min 30 s)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
```

`example0.txt` to `example9.txt` (part 1 maps) and `example-p2-0.txt` to `example-p2-7.txt` (part 2 maps), not published, hold the puzzle's example maps, in order.
