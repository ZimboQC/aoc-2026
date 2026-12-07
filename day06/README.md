# Jour 6 / Day 6 — *Obscured Airfield* (l'aérodrome dans le brouillard)

![Claudia à l'aérodrome dans le brouillard / Claudia at the Obscured Airfield](viz/claudia-jour06.png)

*🚂 Arrêt 6 du voyage de l'Avent de Claudia — « Obscured Airfield » · Stop 6 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 13,7 s, ★2 à 0 h 00 min 31,1 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot), en **mode solo avec garde-fous** ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train arrive à un aérodrome noyé dans la tempête. Les lutins y installent un nouveau balisage : une **grande grille carrée de lumières**, chaque lumière reliée par un fil à ses voisines de gauche, de droite, du dessus et du dessous. Problème : tout est **emmêlé**. Le manuel (notre input) ne dit que **qui est relié à qui** : une ligne `7-8` veut dire « la lumière 7 est reliée à la 8 », `5-7,6,2` « la 5 est reliée à la 7, à la 6 et à la 2 ». Aucune position.

Notre input : 1 579 lignes, **1 681 lumières** (une grille 41 × 41) et 3 280 fils. Non publié, comme le demande Advent of Code.

- **Partie 1.** Quelle lumière est **exactement au milieu** de la grille ? **1072**.
- **Partie 2.** La grille démêlée, il faut encore la **tourner ou la retourner** (les voisines sont à 1 l'une de l'autre) puis la poser pour que les lumières 1, 2 et 3 tombent en (47,30), (29,59) et (56,35). Où se trouve alors la lumière 2026 ? **31,38**.

L'exemple de l'énoncé (une grille 3 × 3, centre 6, lumière 7 en 12,22) passe aussi pour toutes nos solutions.

### L'approche gagnante

**Déplier la grille une seule fois, depuis un coin.** Dans une grille, les quatre coins sont les seules lumières à 2 fils, les bords en ont 3 et l'intérieur 4. On pose un coin en (0,0) et un de ses voisins à sa droite. La rangée 0 suit le bord : le suivant d'une lumière du bord est son voisin à moins de 4 fils qui n'est pas le précédent. Ensuite, chaque case (r, j) est **le seul voisin de la case du dessus** qui n'est ni deux cases plus haut, ni à côté de la case du dessus. Une rangée après l'autre, les 1 681 lumières trouvent leur place, chacune vérifiée (exactement un candidat). La partie 1 est alors la case (20, 20). Pour la partie 2, on essaie les **8 orientations** possibles d'un carré (4 rotations × miroir ou pas) : la lumière 1 fixe la translation, les lumières 2 et 3 disent si c'est la bonne. Une seule convient, et elle donne la position de 2026.

| Candidate (Python) | Idée | Temps (min de 7, processus déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | Une seule reconstruction de la grille, en O(n), pour les deux parties | **1,7 ms** en tout (lecture comprise) |
| `solve_a.py` (soumise, mode solo) | P1 : un BFS depuis **chaque** lumière, on garde celle dont la plus lointaine est la plus proche (le centre). P2 : distances depuis deux coins voisins → coordonnées, puis 8 orientations | P1 843 ms, P2 2,3 ms |
| `solve_b.py` (juge, phase B) | P1 : on **épluche** l'anneau extérieur, puis le suivant… jusqu'au dernier. P2 : **trilatération** depuis 1, 2, 3 + cohérence entre voisins | P1 1,0 ms, P2 104 ms |

**Pourquoi c'est elle qui gagne :** cette nuit, `solve_a.py` a suffi. Sa partie 1 est quadratique (1 681 parcours en largeur, 0,88 s), mais c'était la plus rapide à écrire et elle a été soumise dès que les garde-fous ont passé. En phase B, `best.py` garde l'idée « coordonnées puis 8 orientations » et remplace les 1 681 BFS par un seul dépliage : 500 fois plus rapide sur la partie 1, et une seule structure (la grille) pour les deux parties.

**Les approches perdantes, et ce qu'elles nous ont appris.**
- L'**excentricité minimale** (A, partie 1) est juste, mais elle refait tout le travail 1 681 fois.
- La **trilatération** seule (B, partie 2) ne suffit pas : en distance de Manhattan, les « cercles » sont des losanges aux côtés plats, et trois d'entre eux peuvent se croiser sur tout un segment. Pour 2026, 19 points conviennent ; 952 lumières sur 1 681 sont ambiguës. Il a fallu ajouter une **cohérence d'arc** (un candidat ne survit que si chaque voisin garde un candidat à distance 1) pour que tout se résolve. Juste, mais 60 fois plus lent que `best.py`.
- L'**épluchage** (B, partie 1) est joli et rapide (1 ms) mais ne sert qu'à la partie 1.

**Les vérifications de la révision critique** (détail dans [`notes.md`](notes.md)) : c'est bien une grille pleine (1 681 = 41², degrés 4 / 156 / 1 521) ; k est impair, donc il y a un vrai centre ; le pas est bien 1 (les distances du graphe entre 1, 2 et 3 valent 47, 14 et 51, exactement les distances de Manhattan entre leurs cibles) ; 1, 2, 3 ne sont pas alignés, donc une seule orientation convient ; partir d'un autre coin donne les mêmes réponses. **Prouvé comment :** 400 grilles aléatoires (côté impair de 31 à 55, ID mélangés, orientation au hasard, lignes et sens des fils mélangés) comparées à la vérité connue, puis 150 fichiers aléatoires passés à tous les ports et aux deux « mauvais outils », plus une variante de l'input où chaque fil est écrit dans les deux sens : aucun écart.

### Phase B : le même algorithme dans 7 langages

Tous les ports font le même dépliage que `best.py` (voir [`ports/README.md`](ports/README.md)) : un tableau de 4 voisins par lumière, indexé par l'ID ; le coin au plus petit ID ; la rangée 0 le long du bord ; puis la règle « seul voisin du dessus qui n'est ni deux cases plus haut, ni à côté » ; enfin les 8 matrices. Chacun redonne **exactement 1072 et 31,38** sur l'input, et 6 / 12,22 sur l'exemple (2e argument `ex`). Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,41 ms** | **0,34 ms** | **680 KiB** | — | 9 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0,87 ms | 0,70 ms | 1 790 KiB | **68 µs** | 108 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0,95 ms | 0,81 ms | 2 310 KiB | 97 µs | 447 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1,71 ms | 1,84 ms | 2 368 KiB | 122 µs | 2 236 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 4,86 ms | 4,67 ms | 5 420 KiB | — | 218 ms |
| awk (mawk 1.3.4) | [`wrong-tool/unfold.awk`](wrong-tool/unfold.awk) | 7,91 ms | 7,70 ms | 3 484 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 19,91 ms | 19,70 ms | 12 260 KiB | 1 724 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 26,32 ms | 27,34 ms | 46 546 KiB | 543 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 31,39 ms | 41,35 ms | 43 874 KiB | 100 µs | 403 ms (`javac`) |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 31,47 ms | 31,22 ms | 6 058 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la sixième fois**, avec 0,41 ms du lancement à la sortie et 680 KiB de mémoire max : pas de libc, pas d'éditeur de liens dynamique, des tableaux statiques. **Java est 9ᵉ sur 10 au processus complet** (31,39 ms, 43 Mo ; 41 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs), à égalité avec SQLite. Mais une fois réchauffé (1 000 itérations), **son calcul seul (100 µs) est 3ᵉ**, au coude à coude avec Rust (97 µs) et devant Go (122 µs) et Node (543 µs) ; seul le C (68 µs) est nettement devant. Dans un premier passage du banc, Java (91 µs) était même passé devant Rust (101 µs) : à cette échelle, les deux s'échangent la place d'une mesure à l'autre. Rust paie probablement ses allocations : il crée ses tableaux (`Vec`) à chaque appel, là où le C réutilise des tableaux statiques ; nous ne l'avons pas creusé. Le COBOL ne fait cette fois que 5,6 fois le temps du C : peu d'arithmétique, surtout des accès à des tables.

**Comment on a mesuré.** Sur l'input réel (21 057 octets). Chaque langage a roulé **70 fois** (7 rondes × 10), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,23 au départ et 1,09 à la fin, le 6 décembre vers 0 h 15 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais la lecture des lignes, la construction des voisins, le dépliage et les deux parties sont refaits à chaque fois. 1 000 itérations réchauffent (important pour le JIT), puis on prend la médiane de 1 000 autres (Python : 50 puis 200). Chaque itération doit redonner la même réponse. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Le calcul est court (70 à 120 µs chez les compilés et la JVM réchauffée), donc le classement au processus complet mesure surtout le **démarrage** : chargement de la JVM, de Node, de l'interpréteur Python ou de SQLite. L'input fait 21 Ko : la lecture compte pour beaucoup (dans `best.py`, environ la moitié du temps). Les ports ne sont pas identiques au détail près : C et l'assembleur gardent des tableaux statiques de 65 536 entrées, Rust, Go, Java et JavaScript allouent des tableaux à la taille du plus grand ID à chaque appel ; JavaScript découpe le texte avec des expressions régulières, d'où son retard en calcul seul. Une seule machine, un seul jeu de flags (pas de Graal Native Image, pas de réglages JVM). Les mesures « calcul seul » ne sont pas comparables entre langages au-delà de quelques dizaines de pour cent.

**Le COBOL** lit chaque ligne dans un `PIC X(512)`, découpe les nombres caractère par caractère (`FUNCTION ORD`), range les voisins dans une table `LUM OCCURS 8191 TIMES` avec `VOISIN OCCURS 4 TIMES`, et les 8 matrices sont une seule chaîne `"+1+0+0+1+0-1…"` relue par `REDEFINES` en chiffres signés. **Le piège du jour :** la première version affichait 156 au lieu de 1072. En COBOL, `CASE-G((K / 2) * K + (K / 2) + 1)` garde la décimale de 41 / 2 = 20,5 dans le calcul intermédiaire, puis tronque à la fin : on tombait sur la mauvaise case. Corrigé avec une vraie division entière (`DIVIDE K BY 2 GIVING DEMI`).

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input, l'exemple et les 150 fichiers aléatoires :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Une CTE récursive découpe les lignes en arêtes. Puis une idée qui n'a besoin d'aucune coordonnée : en avançant de `prev` vers `cur`, la case suivante **tout droit** est le voisin de `cur` qui n'a **qu'un seul** voisin commun avec `prev` (une case de côté en a deux : `cur` et la case en diagonale). Une table `droit(prev, cur, nxt)` se calcule par une simple jointure qui compte les chemins de longueur 2. Ensuite, une CTE récursive avance tout droit le long de la rangée 0, et une deuxième descend **toutes les colonnes à la fois**. La grille entière sort en O(n) lignes ; la partie 1 est un `WHERE r = k/2 AND j = k/2`, la partie 2 une jointure avec les 8 matrices écrites en `VALUES`. **31,47 ms**.
2. **awk** ([`wrong-tool/unfold.awk`](wrong-tool/unfold.awk)) : 49 lignes, le même dépliage que `best.py` avec des tableaux associatifs (`v[u, i]` = i-ème voisin). **7,91 ms**, plus rapide que Python, Node, Java et SQLite au processus complet.

### Visualisation

![Aperçu : la grille 41 × 41 dépliée et orientée ; les cibles des lumières 1, 2, 3 sont marquées d'une croix, le centre (partie 1) en vert et la lumière 2026 (partie 2) en jaune](viz/jour06-apercu.png)

Animation complète : [`viz/jour06.gif`](viz/jour06.gif) (1,1 Mo, 44 images). Au départ, les 1 681 lumières sont jetées au hasard avec leurs 3 280 fils : c'est l'emmêlement du manuel. Puis la grille se déplie depuis un coin : la rangée 0 longe le bord, et les rangées suivantes quittent le fouillis trois par trois pour prendre leur place (coins en rouge, bords en orange, intérieur en bleu). La case du milieu s'allume (partie 1). Enfin, la grille tourne d'un quart de tour jusqu'à sa vraie orientation : les lumières 1, 2 et 3 tombent sur leurs croix, et on lit la position de la lumière 2026 (partie 2). Le script [`viz/make_viz.py`](viz/make_viz.py) refait le dépliage avec `best.py` et vérifie qu'il retrouve les deux réponses.

*Choix d'animation :* `best.py` part du coin au plus petit ID ; avec lui, la grille sort par hasard déjà dans la bonne orientation (matrice identité), et l'étape de rotation n'aurait rien montré. L'animation part donc du coin au plus grand ID (mêmes réponses, vérifié). Les positions du fouillis initial sont aléatoires ; elles ne disent rien de l'input.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 5 déc., 23 h 55 min 46 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart +2 ms, puis −29 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé (T+0,5 s) et input (T+0,6 s) reçus ; exemple extrait automatiquement de l'énoncé (attendu : 6) |
| 0 h 00 min 12,7 s | Partie 1 : **mode solo**, solveur A seul (BFS depuis chaque lumière), fini en 0,88 s ; garde-fous OK (exemple vérifié, réponse plausible, extraction fiable) |
| **0 h 00 min 13,7 s** | **★1 soumise (1072), acceptée du premier coup**, T+13,7 s |
| 0 h 00 min 13,8 s | Énoncé de la partie 2 chargé 23 ms après le verdict |
| 0 h 00 min 31,0 s | Partie 2 : mode solo, solveur A (coordonnées par deux coins + 8 orientations), fini en 0,02 s ; garde-fous OK |
| **0 h 00 min 31,1 s** | **★2 soumise (31,38), acceptée du premier coup**, T+31,1 s |
| 0 h 01 à 0 h 20 | Phase B : juge indépendant, révision critique, `best.py`, 7 ports, SQL et awk, banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. Pas de repli en course A/B cette nuit : les garde-fous du mode solo ont passé les deux fois.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input et l'exemple (22 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 30 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh ; ajouter « ex » pour l'exemple)
```

`example.txt` (les 7 lignes de l'exemple de l'énoncé), non publié, contient l'exemple.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:13.7, ★2 at 00:00:31.1 (Toronto time). No rejected answer.
> Solved, checked and submitted on its own by an AI agent (Grok Bot), in **solo mode with guardrails**; see the [repository README](../README.md).

### The puzzle, in a nutshell

The train reaches an airfield lost in the storm. The elves are installing new lighting: a **large square grid of lights**, each light wired to its left, right, top and bottom neighbours. The catch: everything is **tangled**. The manual (our input) only says **which light is wired to which**: a line `7-8` means "light 7 is connected to light 8", `5-7,6,2` means "light 5 is connected to 7, 6 and 2". No positions at all.

Our input: 1,579 lines, **1,681 lights** (a 41 × 41 grid) and 3,280 wires. Not published, as Advent of Code requests.

- **Part 1.** Which light is **exactly in the middle** of the grid? **1072**.
- **Part 2.** Once untangled, the grid must still be **rotated or flipped** (neighbours are 1 apart) and placed so that lights 1, 2 and 3 land on (47,30), (29,59) and (56,35). Where is light 2026 then? **31,38**.

The puzzle's example (a 3 × 3 grid, centre 6, light 7 at 12,22) passes for all our solutions too.

### The winning approach

**Unfold the grid once, starting from a corner.** In a grid, the four corners are the only lights with 2 wires; edges have 3 and the interior 4. Put a corner at (0,0) and one of its neighbours to its right. Row 0 follows the edge: the next edge light is the neighbour with fewer than 4 wires that isn't the previous one. After that, each cell (r, j) is **the only neighbour of the cell above** that is neither two cells up nor beside the cell above. Row after row, all 1,681 lights find their place, each one checked (exactly one candidate). Part 1 is then cell (20, 20). For part 2, try the **8 possible orientations** of a square (4 rotations × mirrored or not): light 1 fixes the translation, lights 2 and 3 tell whether it's the right one. Only one fits, and it gives the position of 2026.

| Candidate (Python) | Idea | Time (min of 7, process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | A single O(n) grid reconstruction for both parts | **1.7 ms** total (parsing included) |
| `solve_a.py` (submitted, solo mode) | P1: a BFS from **every** light, keep the one whose farthest light is closest (the centre). P2: distances from two adjacent corners → coordinates, then 8 orientations | P1 843 ms, P2 2.3 ms |
| `solve_b.py` (judge, phase B) | P1: **peel** the outer ring, then the next… down to the last light. P2: **trilateration** from 1, 2, 3 + consistency between neighbours | P1 1.0 ms, P2 104 ms |

**Why it wins:** tonight, `solve_a.py` was enough. Its part 1 is quadratic (1,681 breadth-first searches, 0.88 s), but it was the quickest to write and it was submitted as soon as the guardrails passed. In phase B, `best.py` keeps the "coordinates, then 8 orientations" idea and replaces the 1,681 BFS runs with a single unfold: 500 times faster on part 1, and a single structure (the grid) for both parts.

**The losing approaches, and what they taught us.**
- **Minimum eccentricity** (A, part 1) is correct, but it redoes all the work 1,681 times.
- **Trilateration** alone (B, part 2) is not enough: in Manhattan distance, "circles" are diamonds with flat sides, and three of them can meet along a whole segment. For 2026, 19 points fit; 952 of the 1,681 lights are ambiguous. An **arc-consistency** pass was needed (a candidate survives only if every neighbour keeps a candidate at distance 1) for everything to resolve. Correct, but 60 times slower than `best.py`.
- **Peeling** (B, part 1) is neat and fast (1 ms) but only helps with part 1.

**Checks from the critical review** (details in [`notes.md`](notes.md), in French): it really is a full grid (1,681 = 41², degrees 4 / 156 / 1,521); k is odd, so there is a true centre; the step really is 1 (graph distances between 1, 2 and 3 are 47, 14 and 51, exactly the Manhattan distances between their targets); 1, 2, 3 are not collinear, so only one orientation fits; starting from another corner gives the same answers. **How it was proven:** 400 random grids (odd side from 31 to 55, shuffled IDs, random orientation, shuffled lines and wire directions) compared with the known truth, then 150 random files run through every port and both "wrong tools", plus a variant of the input where every wire is written both ways: no mismatch.

### Phase B: the same algorithm in 7 languages

Every port does the same unfold as `best.py` (see [`ports/README.md`](ports/README.md)): an array of 4 neighbours per light, indexed by ID; the corner with the smallest ID; row 0 along the edge; then the rule "only neighbour of the cell above that is neither two cells up nor beside it"; finally the 8 matrices. Each one prints **exactly 1072 and 31,38** on the input, and 6 / 12,22 on the example (second argument `ex`). No port was dropped.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.41 ms** | **0.34 ms** | **680 KiB** | — | 9 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0.87 ms | 0.70 ms | 1,790 KiB | **68 µs** | 108 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0.95 ms | 0.81 ms | 2,310 KiB | 97 µs | 447 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1.71 ms | 1.84 ms | 2,368 KiB | 122 µs | 2,236 ms (empty cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 4.86 ms | 4.67 ms | 5,420 KiB | — | 218 ms |
| awk (mawk 1.3.4) | [`wrong-tool/unfold.awk`](wrong-tool/unfold.awk) | 7.91 ms | 7.70 ms | 3,484 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 19.91 ms | 19.70 ms | 12,260 KiB | 1,724 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 26.32 ms | 27.34 ms | 46,546 KiB | 543 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 31.39 ms | 41.35 ms | 43,874 KiB | 100 µs | 403 ms (`javac`) |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 31.47 ms | 31.22 ms | 6,058 KiB | — | — |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the sixth time**, with 0.41 ms from launch to exit and 680 KiB of peak memory: no libc, no dynamic linker, static arrays. **Java is 9th of 10 on the full process** (31.39 ms, 43 MB; 41 ms of CPU, because the JIT and the garbage collector run on other cores), tied with SQLite. But once warmed up (1,000 iterations), **its compute-only time (100 µs) is 3rd**, neck and neck with Rust (97 µs) and ahead of Go (122 µs) and Node (543 µs); only C (68 µs) is clearly ahead. In a first pass of the benchmark, Java (91 µs) even beat Rust (101 µs): at this scale the two swap places from one measurement to the next. Rust probably pays for its allocations: it creates its arrays (`Vec`) on every call, where C reuses static arrays; we didn't dig further. COBOL is only 5.6 times slower than C this time: little arithmetic, mostly table lookups.

**How it was measured.** On the real input (21,057 bytes). Each language ran **70 times** (7 rounds × 10), alternating languages every round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`: they are the target process's numbers, not the Python harness's. Build time was measured separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.23 at the start and 1.09 at the end, December 6 around 00:15 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but parsing the lines, building the neighbour table, unfolding and both parts are redone every time. 1,000 iterations warm up (important for the JIT), then the median of 1,000 more is taken (Python: 50 then 200). Every iteration must give the same answer. No equivalent measurement for assembly (a high-resolution clock to expose without libc) or COBOL.

**Limits, honestly.** The computation is short (70 to 120 µs for compiled languages and the warmed-up JVM), so the full-process ranking mostly measures **start-up**: loading the JVM, Node, the Python interpreter or SQLite. The input is 21 KB: parsing matters a lot (about half the time in `best.py`). The ports are not identical in every detail: C and assembly keep static 65,536-entry arrays, while Rust, Go, Java and JavaScript allocate arrays sized to the largest ID on every call; JavaScript splits the text with regular expressions, hence its lag in compute only. One machine, one set of flags (no Graal Native Image, no JVM tuning). Compute-only numbers are not comparable across languages beyond a few tens of percent.

**The COBOL** reads each line into a `PIC X(512)`, splits numbers character by character (`FUNCTION ORD`), stores neighbours in a `LUM OCCURS 8191 TIMES` table with `VOISIN OCCURS 4 TIMES`, and the 8 matrices are a single string `"+1+0+0+1+0-1…"` read back through `REDEFINES` as signed digits. **Today's trap:** the first version printed 156 instead of 1072. In COBOL, `CASE-G((K / 2) * K + (K / 2) + 1)` keeps the decimal part of 41 / 2 = 20.5 in the intermediate result and only truncates at the end: it landed on the wrong cell. Fixed with a real integer division (`DIVIDE K BY 2 GIVING DEMI`).

### Wrong tool, right answer

Two solutions without a "normal" programming language, checked on the input, the example and the 150 random files:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). A recursive CTE splits the lines into edges. Then an idea that needs no coordinates at all: moving from `prev` to `cur`, the next cell **straight ahead** is the neighbour of `cur` that has **only one** common neighbour with `prev` (a cell to the side has two: `cur` and the diagonal cell). A `droit(prev, cur, nxt)` table comes from a plain join that counts length-2 paths. A recursive CTE then walks straight along row 0, and a second one walks down **every column at once**. The whole grid comes out in O(n) rows; part 1 is a `WHERE r = k/2 AND j = k/2`, part 2 a join with the 8 matrices written as `VALUES`. **31.47 ms**.
2. **awk** ([`wrong-tool/unfold.awk`](wrong-tool/unfold.awk)): 49 lines, the same unfold as `best.py` with associative arrays (`v[u, i]` = i-th neighbour). **7.91 ms**, faster than Python, Node, Java and SQLite on the full process.

### Visualization

![Preview: the 41 × 41 grid unfolded and oriented; the targets of lights 1, 2, 3 are marked with a cross, the centre (part 1) in green and light 2026 (part 2) in yellow](viz/jour06-apercu.png)

Full animation: [`viz/jour06.gif`](viz/jour06.gif) (1.1 MB, 44 frames). At first, the 1,681 lights are thrown at random with their 3,280 wires: the manual's tangle. Then the grid unfolds from a corner: row 0 follows the edge, and the next rows leave the mess three at a time to take their place (corners in red, edges in orange, interior in blue). The middle cell lights up (part 1). Finally, the grid turns a quarter turn into its true orientation: lights 1, 2 and 3 land on their crosses, and you read the position of light 2026 (part 2). The script [`viz/make_viz.py`](viz/make_viz.py) redoes the unfold with `best.py` and checks it finds both answers.

*Animation choice:* `best.py` starts from the corner with the smallest ID; from there, the grid happens to come out already in the right orientation (identity matrix), and the rotation step would have shown nothing. So the animation starts from the corner with the largest ID (same answers, checked). The positions in the initial tangle are random; they reveal nothing about the input.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 5, 23:55:46 | Wait for midnight started; clock synced with the server (offset +2 ms, then −29 ms at 23:59:38) |
| 00:00:00 | Puzzle released; statement (T+0.5 s) and input (T+0.6 s) received; example extracted automatically from the statement (expected: 6) |
| 00:00:12.7 | Part 1: **solo mode**, solver A alone (BFS from every light), done in 0.88 s; guardrails OK (example checked, plausible answer, reliable extraction) |
| **00:00:13.7** | **★1 submitted (1072), accepted first try**, T+13.7 s |
| 00:00:13.8 | Part 2 statement loaded 23 ms after the verdict |
| 00:00:31.0 | Part 2: solo mode, solver A (coordinates from two corners + 8 orientations), done in 0.02 s; guardrails OK |
| **00:00:31.1** | **★2 submitted (31,38), accepted first try**, T+31.1 s |
| 00:01 to 00:20 | Phase B: independent judge, critical review, `best.py`, 7 ports, SQL and awk, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two correct answers. No fallback to an A/B race tonight: the solo-mode guardrails passed both times.

### Reproduce

```sh
./verify.sh                 # every solution, on the input and the example (22 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 30 s)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh; add "ex" for the example)
```

`example.txt` (the puzzle's 7 example lines), not published, holds the example.
