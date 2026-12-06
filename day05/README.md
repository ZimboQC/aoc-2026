# Jour 5 / Day 5 — *Rhythmic Factory* (l'usine rythmique)

![Claudia à l'usine rythmique / Claudia at the Rhythmic Factory](viz/claudia-jour05.png)

*🚂 Arrêt 5 du voyage de l'Avent de Claudia — « Rhythmic Factory » · Stop 5 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 14 s, ★2 à 0 h 00 min 22 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train s'arrête devant une usine qui produit de la *fumée magique*. Dans une salle, des lutins n'arrivent pas à régler un **micro-ondes « fancy »** : ses boutons sont bizarres. L'écran affiche d'abord `0`, et chaque bouton transforme le nombre affiché :

- `[A]` ajoute les chiffres de A à droite (`3` puis `33`) ; si l'écran montre 0, il devient A ;
- `[*A]` multiplie par A, `[/A]` divise par A (arrondi vers le bas) ;
- `[A->B]` remplace chaque chiffre A par B (`101` → `808` avec `[1->8]`) ;
- `[oct]` réécrit le nombre en octal (`123` → `173`) ;
- `[bksp]` efface le dernier chiffre (`26` → `2` → `0`).

Notre input : **une seule ligne de 9 boutons** (non publiée, comme le demande Advent of Code).

- **Partie 1.** Somme de tous les nombres **différents** qu'on peut obtenir en **au plus 3 pressions** : **24395** (84 nombres, le plus grand est 999).
- **Partie 2.** Avec autant de pressions qu'on veut, mais l'écran n'a que **4 chiffres** : un bouton qui ferait dépasser 9999 ne fait rien. Somme de tous les nombres atteignables : **41656435** (8 933 nombres sur 10 000).

L'énoncé donne un exemple de 6 boutons (4268 et 35332647). Toutes nos solutions le passent, en plus du vrai input.

### L'approche gagnante

**Un parcours en largeur (BFS) sur les valeurs de l'écran.** Un bouton ne dépend que du nombre affiché : l'état du micro-ondes, c'est juste ce nombre. On part de 0, on applique chaque bouton à chaque valeur de la couche courante, et on garde les nouvelles. La partie 1 s'arrête après 3 couches ; la partie 2 continue jusqu'à ce que plus rien de neuf n'apparaisse, avec au plus 10 000 valeurs possibles (0 à 9999). Ici, il y a 12 couches après 0, et les couches 0 à 3 sont exactement la partie 1.

`best.py` est la version révisée de la gagnante de la nuit (`solve_a.py`) : même algorithme, mais chaque bouton est « compilé » une fois en petite fonction (au lieu de redécouper la chaîne `"1->9"` à chaque pression), et la partie 2 utilise un `bytearray` de 10 000 cases et une liste qui sert de file.

| Candidate (Python) | Idée | Temps (min de 7, processus déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | BFS par couches (P1) puis BFS fermé sur 0..9999 (P2), boutons en fermetures, `bytearray` | P1 **0,02 ms**, P2 **7,3 ms** |
| `solve_a.py` (soumise, gagnante des deux courses) | Le même BFS, `press` qui relit la chaîne du bouton, `set` + `deque` | P1 0,03 ms, P2 13,8 ms |
| `solve_b.py` (juge, pypy3) | P1 : DFS récursif sur toutes les suites de ≤ 3 boutons ; P2 : point fixe, on rebalaie 0..9999 tant que quelque chose change | P1 0,13 ms, P2 46,6 ms (sous CPython) |

**Pourquoi c'est elle qui gagne :** le BFS ne visite chaque valeur qu'une fois (environ 80 000 pressions en tout), alors que le point fixe de `solve_b.py` rebalaie les 10 000 cases à chaque passe. La nuit, `solve_a.py` a fini en 0,02 s (partie 1) et 0,04 s (partie 2), avant `solve_b.py` sous pypy3 (0,11 s et 0,28 s, démarrage compris) : A a soumis, B a confirmé. En phase B, `best.py` divise encore la partie 2 par deux (13,8 → 7,3 ms) sans rien changer à la logique.

**Le point d'attention : les zéros de tête.** `[A->B]` se fait en texte, puis on relit le nombre avec `int()`. Si un remplacement écrivait un 0 au début (`[1->0]` sur `12` → « 02 »), on lirait 2 ; l'énoncé ne dit pas si l'écran garderait « 02 ». **Ça ne change rien pour nous** : les deux boutons de remplacement de notre input n'écrivent jamais de 0 (vérifié sur les 10 000 valeurs : aucun cas). `[bksp]` = division entière par 10, conforme aux exemples de l'énoncé, et `[0->8]` sur 0 donne bien 8.

**Prouvé comment :** la justesse du BFS vient de ce que l'état est la seule valeur affichée (voir [`notes.md`](notes.md)). Ensuite, **1 500 jeux de boutons aléatoires** (de tous les types) ont été comparés entre `best.py` et `solve_a.py`, dont 300 aussi avec `solve_b.py`. Enfin, **150 fichiers aléatoires** (ajouts à plusieurs chiffres, `[*0]`, remplacements vers 0 compris) ont été passés à tous les ports et aux trois « mauvais outils » : aucun écart.

### Phase B : le même algorithme dans 7 langages

Tous les ports font le même BFS que `best.py`, mais calculent les boutons **en entier, chiffre par chiffre** (reste et quotient par 10, ou par 8 pour l'octal), sans passer par du texte. Chacun redonne **exactement 24395 et 41656435** sur l'input, et 4268 / 35332647 sur l'exemple. Aucun port retiré. Seule limite : dans les ports, `[A->B]` est limité à un chiffre de chaque côté (le cas de l'énoncé et de notre input) ; autre chose est refusé avec une erreur.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,78 ms** | **0,68 ms** | **680 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 1,16 ms | 0,96 ms | 1 724 KiB | 409 µs | 83 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 1,18 ms | 1,02 ms | 2 192 KiB | **302 µs** | 453 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 2,01 ms | 2,14 ms | 2 240 KiB | 418 µs | 2 149 ms (cache vide) |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 25,19 ms | 25,01 ms | 3 484 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 25,46 ms | 25,22 ms | 11 812 KiB | 7 431 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 27,69 ms | 39,00 ms | 44 508 KiB | 463 µs | 367 ms (`javac`) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 29,24 ms | 36,49 ms | 50 162 KiB | 1 507 µs | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 33,77 ms | 33,47 ms | 5 652 KiB | — | 159 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 52,91 ms | 52,61 ms | 6 620 KiB | — | — |
| jq 1.7 | [`wrong-tool/micro.jq`](wrong-tool/micro.jq) | 956,46 ms | 955,94 ms | 4 960 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la cinquième fois**, avec 0,78 ms du lancement à la sortie et 680 KiB de mémoire max : pas de libc, pas d'éditeur de liens dynamique, des tableaux statiques. **Java est 7ᵉ sur 11 au processus complet** (27,69 ms, 44 Mo ; 39 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs), juste derrière Python et awk. Une fois réchauffé, son calcul seul (463 µs) est à 13 % du C (409 µs) et bat Node de loin (1 507 µs). Surprise du jour : **Rust est le plus rapide en calcul seul** (302 µs, 26 % de mieux que le C) avec le même algorithme ; l'écart tient probablement à la façon dont chaque compilateur traduit le `match`/`switch` des six genres de boutons, nous ne l'avons pas creusé. Le COBOL est cette fois 29 fois plus lent que le C : environ 80 000 pressions, chacune avec des `DIVIDE … REMAINDER` sur des champs de 18 chiffres.

**Comment on a mesuré.** Sur l'input réel (50 octets). Chaque langage a roulé **70 fois** (7 rondes × 10), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,63 au départ et 1,13 à la fin, le 5 décembre vers 0 h 13 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais la lecture des boutons, la partie 1 et la partie 2 sont refaites à chaque fois. 200 itérations réchauffent (important pour le JIT), puis on prend la médiane de 500 autres (Python : 20 puis 100). Chaque itération doit redonner la même réponse. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Le calcul est court (0,3 à 0,5 ms chez les compilés et la JVM réchauffée), donc le classement au processus complet mesure surtout le **démarrage** : chargement de la JVM, de Node, de l'interpréteur Python ou de jq. L'input fait 50 octets : rien ne teste la lecture de gros fichiers. Python ne fait pas exactement la même chose que les ports : il passe par des chaînes (`str`, `int`) pour `[A->B]` et `[oct]`, alors que les ports font de l'arithmétique ; le JavaScript garde ses boutons dans de petits tableaux et cherche dans la partie 1 avec `includes`, d'où son retard en calcul seul. Une seule machine, un seul jeu de flags (pas de Graal Native Image, pas de réglages JVM). Les mesures « calcul seul » ne sont pas comparables entre langages au-delà de quelques dizaines de pour cent. Enfin, la limite d'un chiffre pour `[A->B]` dans les ports est un choix de simplicité, pas une exigence de l'énoncé.

**Le COBOL** de 1959 lit la ligne dans un `PIC X(4096)`, repère chaque `[` par référence modifiée `LIGNE(WS-I:1)`, range les boutons dans une table `OCCURS 64 TIMES` et fait la partie 2 avec une vraie file (`FQ OCCURS 10000 TIMES`) et un tableau `ATTEINT`. L'octal et le remplacement de chiffres passent par `DIVIDE W BY 8 GIVING W REMAINDER RESTE` : le COBOL a toujours su faire de l'arithmétique décimale, c'est même sa spécialité.

### Mauvais outil, bonne réponse

Trois solutions sans langage de programmation « normal », vérifiées sur l'input, l'exemple et les 150 fichiers aléatoires :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Une CTE récursive découpe la ligne en boutons. Un bouton appliqué à v, c'est une seule expression `CASE` : l'ajout est une concaténation de texte, `[A->B]` un `replace()`, `[oct]` un `printf('%o', v)`, puis `CAST(… AS INTEGER)`. Partie 1 : CTE récursive `(v, profondeur)` arrêtée à 3, puis `sum(DISTINCT v)`. Partie 2 : une table d'arêtes v → w pour les 10 000 valeurs, puis une CTE récursive en **`UNION`** (pas `UNION ALL`) : SQLite écarte tout seul les valeurs déjà vues, c'est un BFS qui s'arrête quand plus rien n'est neuf. **52,91 ms**. La première version appliquait les boutons directement dans la CTE récursive, via une sous-requête : SQLite l'a refusée (« circular reference: r »), d'où la table d'arêtes calculée avant.
2. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 29 lignes, tout en texte comme l'énoncé (`gsub` pour le remplacement, `sprintf("%o")` pour l'octal), tableaux associatifs pour « déjà vu ». **25,19 ms**, plus rapide que Python, Java et Node au processus complet.
3. **jq** ([`wrong-tool/micro.jq`](wrong-tool/micro.jq)), un outil fait pour filtrer du JSON : l'octal est une petite fonction récursive, le BFS un `until` sur un objet `{vu, q, h}`. Ça marche, mais c'est le plus lent du jour : **956 ms**, parce que chaque ajout à la file recopie des données immuables.

### Visualisation

![Aperçu : la grille 100 × 100 des valeurs 0 à 9999, colorées selon la couche du BFS où elles sont atteintes ; à droite, l'écran du micro-ondes et l'histogramme des couches](viz/jour05-apercu.png)

Animation complète : [`viz/jour05.gif`](viz/jour05.gif) (0,3 Mo, 27 images). Les 10 000 valeurs de l'écran forment une grille 100 × 100 (la valeur v en colonne v mod 100, rangée v div 100). On part de 0, en haut à gauche. À chaque pression de plus, les valeurs atteintes pour la première fois s'allument en blanc, puis prennent la couleur de leur couche (du bleu au rouge). Les couches 0 à 3 sont la partie 1. À droite, l'écran du micro-ondes affiche la plus grande valeur de la nouvelle couche, et l'histogramme montre la vague : 1, 3, 14, 66, 334, 1 029, 2 263, 2 793, puis elle retombe jusqu'à 1. Après 12 pressions, plus rien de neuf : 8 933 cases allumées, 1 067 restent noires pour toujours, et la somme des cases allumées est la partie 2. Le script [`viz/make_viz.py`](viz/make_viz.py) refait le BFS et vérifie qu'il retrouve les deux réponses de `best.py`.

*Choix de publication :* la liste des boutons est tout l'input ; elle n'est ni dessinée ni écrite. Seuls les résultats du parcours sont montrés.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 4 déc., 23 h 50 min 57 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart −7 ms, puis −18 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé (T+0,4 s) et input (T+0,5 s) reçus |
| 0 h 00 min 13 s | Partie 1 : course A/B ; A (BFS par couches) finit en 0,02 s, B (DFS, pypy3) concorde 0,05 s plus tard |
| **0 h 00 min 14 s** | **★1 soumise (A), acceptée du premier coup**, T+14 s |
| 0 h 00 min 21 s | Partie 2 : course A/B ; A (BFS plafonné à 9999) finit en 0,04 s, B (point fixe) concorde à 0,28 s |
| **0 h 00 min 22 s** | **★2 soumise (A), acceptée du premier coup**, T+22 s |
| 0 h 00 min 46 s | Jour 4 publié sur GitHub (un jour de décalage) |
| 0 h 01 à 0 h 16 | Phase B : révision critique, `best.py`, 7 ports, 3 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. Le solveur A a gagné les deux courses.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input et l'exemple (26 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 1 min 45 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (la ligne de boutons de l'énoncé), non publié, contient l'exemple.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:14, ★2 at 00:00:22 (Toronto time). No rejected answer.
> Solved, checked and submitted on its own by an AI agent (Grok Bot); see the [repository README](../README.md).

### The puzzle, in a nutshell

The train stops at a factory that makes *magic smoke*. In one room, elves can't work out a **"fancy" microwave**: its buttons are strange. The screen starts at `0`, and each button transforms the displayed number:

- `[A]` appends the digits of A (`3` then `33`); if the screen shows 0, it becomes A;
- `[*A]` multiplies by A, `[/A]` divides by A (rounded down);
- `[A->B]` replaces every digit A with B (`101` → `808` with `[1->8]`);
- `[oct]` rewrites the number in octal (`123` → `173`);
- `[bksp]` erases the last digit (`26` → `2` → `0`).

Our input: **a single line of 9 buttons** (not published, as Advent of Code requests).

- **Part 1.** Sum of all the **distinct** numbers reachable in **at most 3 presses**: **24395** (84 numbers, the largest is 999).
- **Part 2.** As many presses as you like, but the screen only has **4 digits**: a button that would go past 9999 does nothing. Sum of every reachable number: **41656435** (8,933 numbers out of 10,000).

The puzzle gives a 6-button example (4268 and 35332647). All our solutions pass it, on top of the real input.

### The winning approach

**A breadth-first search (BFS) over the screen values.** A button only depends on the displayed number: the microwave's state is just that number. Start from 0, apply every button to every value of the current layer, keep the new ones. Part 1 stops after 3 layers; part 2 goes on until nothing new appears, with at most 10,000 possible values (0 to 9999). Here there are 12 layers after 0, and layers 0 to 3 are exactly part 1.

`best.py` is the revised version of the night's winner (`solve_a.py`): same algorithm, but each button is "compiled" once into a small function (instead of re-splitting the string `"1->9"` on every press), and part 2 uses a 10,000-cell `bytearray` and a list that doubles as the queue.

| Candidate (Python) | Idea | Time (min of 7, process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | Layered BFS (P1), then closed BFS over 0..9999 (P2), buttons as closures, `bytearray` | P1 **0.02 ms**, P2 **7.3 ms** |
| `solve_a.py` (submitted, won both races) | Same BFS, `press` re-reads the button string, `set` + `deque` | P1 0.03 ms, P2 13.8 ms |
| `solve_b.py` (judge, pypy3) | P1: recursive DFS over every sequence of ≤ 3 buttons; P2: fixed point, re-sweep 0..9999 while anything changes | P1 0.13 ms, P2 46.6 ms (under CPython) |

**Why it wins:** the BFS visits each value once (about 80,000 presses in all), while `solve_b.py`'s fixed point re-sweeps all 10,000 cells on every pass. During the night, `solve_a.py` finished in 0.02 s (part 1) and 0.04 s (part 2), ahead of `solve_b.py` under pypy3 (0.11 s and 0.28 s, start-up included): A submitted, B confirmed. In phase B, `best.py` halves part 2 again (13.8 → 7.3 ms) without changing the logic.

**The point to watch: leading zeros.** `[A->B]` works on text, then the number is read back with `int()`. If a replacement wrote a leading 0 (`[1->0]` on `12` → "02"), we would read 2; the puzzle doesn't say whether the screen would keep "02". **It makes no difference for us**: our input's two replacement buttons never write a 0 (checked on all 10,000 values: no case). `[bksp]` = integer division by 10, matching the puzzle's examples, and `[0->8]` on 0 does give 8.

**Proven how:** the BFS is exact because the state is only the displayed value (see [`notes.md`](notes.md)). Then **1,500 random button sets** (of every kind) were compared between `best.py` and `solve_a.py`, 300 of them also against `solve_b.py`. Finally, **150 random files** (multi-digit appends, `[*0]`, replacements to 0 included) went through every port and the three "wrong tools": no mismatch.

### Phase B: the same algorithm in 7 languages

Every port runs the same BFS as `best.py`, but computes the buttons **in integers, digit by digit** (remainder and quotient by 10, or by 8 for octal), without going through text. Each one gives **exactly 24395 and 41656435** on the input, and 4268 / 35332647 on the example. No port removed. One limit: in the ports, `[A->B]` is restricted to one digit on each side (the case in the puzzle and in our input); anything else is rejected with an error.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.78 ms** | **0.68 ms** | **680 KiB** | — | 7 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 1.16 ms | 0.96 ms | 1,724 KiB | 409 µs | 83 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 1.18 ms | 1.02 ms | 2,192 KiB | **302 µs** | 453 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 2.01 ms | 2.14 ms | 2,240 KiB | 418 µs | 2,149 ms (empty cache) |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 25.19 ms | 25.01 ms | 3,484 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 25.46 ms | 25.22 ms | 11,812 KiB | 7,431 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 27.69 ms | 39.00 ms | 44,508 KiB | 463 µs | 367 ms (`javac`) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 29.24 ms | 36.49 ms | 50,162 KiB | 1,507 µs | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 33.77 ms | 33.47 ms | 5,652 KiB | — | 159 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 52.91 ms | 52.61 ms | 6,620 KiB | — | — |
| jq 1.7 | [`wrong-tool/micro.jq`](wrong-tool/micro.jq) | 956.46 ms | 955.94 ms | 4,960 KiB | — | — |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the fifth time**, with 0.78 ms from launch to exit and 680 KiB peak memory: no libc, no dynamic linker, static arrays. **Java is 7th of 11 on the full process** (27.69 ms, 44 MB; 39 ms of CPU, because the JIT and the garbage collector run on other cores), just behind Python and awk. Once warmed up, its compute-only time (463 µs) is within 13% of C (409 µs) and far ahead of Node (1,507 µs). Surprise of the day: **Rust is the fastest on compute only** (302 µs, 26% better than C) with the same algorithm; the gap probably comes from how each compiler translates the `match`/`switch` over the six button kinds, which we didn't dig into. COBOL is 29 times slower than C this time: about 80,000 presses, each with `DIVIDE … REMAINDER` on 18-digit fields.

**How it was measured.** On the real input (50 bytes). Each language ran **70 times** (7 rounds × 10), alternating languages every round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`: these are the target process's figures, not the Python harness's. Builds were timed separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.63 at the start and 1.13 at the end, on December 5 around 00:13 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw figures are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but button parsing, part 1 and part 2 are redone each time. 200 iterations warm up (important for the JIT), then the median of 500 more is taken (Python: 20 then 100). Each iteration must give the same answer. No equivalent measurement in assembly (a high-resolution clock without libc) or in COBOL.

**Limits, honestly.** The computation is short (0.3 to 0.5 ms for the compiled languages and the warmed-up JVM), so the full-process ranking mostly measures **start-up**: loading the JVM, Node, the Python interpreter or jq. The input is 50 bytes: nothing here tests reading large files. Python doesn't do exactly the same thing as the ports: it goes through strings (`str`, `int`) for `[A->B]` and `[oct]`, whereas the ports do arithmetic; the JavaScript port keeps its buttons in small arrays and searches part 1 with `includes`, hence its lag on compute only. One machine, one set of flags (no Graal Native Image, no JVM tuning). Compute-only figures aren't comparable across languages beyond a few tens of percent. Finally, the one-digit limit for `[A->B]` in the ports is a simplicity choice, not a puzzle requirement.

**COBOL**, from 1959, reads the line into a `PIC X(4096)`, finds each `[` through reference modification `LIGNE(WS-I:1)`, stores the buttons in an `OCCURS 64 TIMES` table and runs part 2 with a real queue (`FQ OCCURS 10000 TIMES`) and an `ATTEINT` array. Octal and digit replacement go through `DIVIDE W BY 8 GIVING W REMAINDER RESTE`: COBOL has always been good at decimal arithmetic, it's its specialty.

### Wrong tool, right answer

Three solutions without a "normal" programming language, checked on the input, the example and the 150 random files:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). A recursive CTE splits the line into buttons. A button applied to v is a single `CASE` expression: append is text concatenation, `[A->B]` a `replace()`, `[oct]` a `printf('%o', v)`, then `CAST(… AS INTEGER)`. Part 1: a recursive CTE `(v, depth)` stopped at 3, then `sum(DISTINCT v)`. Part 2: an edge table v → w for the 10,000 values, then a recursive CTE with **`UNION`** (not `UNION ALL`): SQLite discards already-seen values on its own, so it is a BFS that stops when nothing is new. **52.91 ms**. The first version applied the buttons directly inside the recursive CTE, through a subquery: SQLite rejected it ("circular reference: r"), hence the edge table computed first.
2. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)): 29 lines, all in text like the puzzle (`gsub` for replacement, `sprintf("%o")` for octal), associative arrays for "already seen". **25.19 ms**, faster than Python, Java and Node on the full process.
3. **jq** ([`wrong-tool/micro.jq`](wrong-tool/micro.jq)), a tool made for filtering JSON: octal is a small recursive function, the BFS an `until` over an object `{vu, q, h}`. It works, but it's the slowest of the day: **956 ms**, because every push onto the queue copies immutable data.

### Visualization

![Preview: the 100 × 100 grid of values 0 to 9999, coloured by the BFS layer where they are reached; on the right, the microwave screen and the layer histogram](viz/jour05-apercu.png)

Full animation: [`viz/jour05.gif`](viz/jour05.gif) (0.3 MB, 27 frames). The screen's 10,000 values form a 100 × 100 grid (value v in column v mod 100, row v div 100). We start from 0, top left. With each extra press, the values reached for the first time light up in white, then take their layer's colour (from blue to red). Layers 0 to 3 are part 1. On the right, the microwave screen shows the largest value of the new layer, and the histogram shows the wave: 1, 3, 14, 66, 334, 1,029, 2,263, 2,793, then it falls back to 1. After 12 presses nothing new appears: 8,933 cells lit, 1,067 stay dark forever, and the sum of the lit cells is part 2. The script [`viz/make_viz.py`](viz/make_viz.py) redoes the BFS and checks it finds both of `best.py`'s answers.

*Publication choice:* the list of buttons is the whole input; it is neither drawn nor written. Only the results of the search are shown.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 4, 23:50:57 | Wait for midnight started; clock synced with the server (offset −7 ms, then −18 ms at 23:59:38) |
| 00:00:00 | Puzzle released; statement (T+0.4 s) and input (T+0.5 s) received |
| 00:00:13 | Part 1: A/B race; A (layered BFS) finishes in 0.02 s, B (DFS, pypy3) agrees 0.05 s later |
| **00:00:14** | **★1 submitted (A), accepted first try**, T+14 s |
| 00:00:21 | Part 2: A/B race; A (BFS capped at 9999) finishes in 0.04 s, B (fixed point) agrees at 0.28 s |
| **00:00:22** | **★2 submitted (A), accepted first try**, T+22 s |
| 00:00:46 | Day 4 published on GitHub (one-day delay) |
| 00:01 to 00:16 | Phase B: critical review, `best.py`, 7 ports, 3 "wrong tool" solutions, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two correct answers. Solver A won both races.

### Reproduce

```sh
./verify.sh                 # every solution, on the input and the example (26 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 1 min 45 s)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
```

`example.txt` (the puzzle's button line), not published, holds the example.
