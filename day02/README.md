# Jour 2 / Day 2 — *Fulminating Farmland* (la ferme fulminante)

![Claudia à la ferme fulminante / Claudia at the Fulminating Farmland](viz/claudia-jour02.png)

*🚂 Arrêt 2 du voyage de l'Avent de Claudia — « Fulminating Farmland » · Stop 2 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 12 s, ★2 à 0 h 00 min 25 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train de Noël s'arrête à une ferme qui récolte… le tonnerre. Des lutins y bricolent un robot qui arrose et désherbe en suivant des balises de couleur. Les balises se répètent à l'infini dans le même ordre de six couleurs : rouge, orange, jaune, vert, bleu, violet (`roygbv`), et le robot part d'une balise rouge.

Notre input, c'est le programme du robot : **une ligne de 917 lettres**, une couleur par instruction (aucun vert dans le nôtre). Pour chaque lettre, le robot avance jusqu'à la **prochaine** balise de cette couleur.

- **Partie 1.** Quelle distance le robot parcourt-il en suivant le programme tel quel ? Viser la couleur juste devant coûte 1 ; viser la couleur où il est déjà coûte 6 (il faut faire le tour). Avec notre programme : **3 341**.
- **Partie 2.** Le programme ne fait pas aller le robot assez loin. On a le droit de **réordonner** les lettres, et le truc des lutins est d'être gourmand : à chaque pas, prendre l'instruction restante qui fait le **plus long** saut (6 si possible, sinon 5, et ainsi de suite). Résultat : **5 497**.

L'énoncé donne 8 petits programmes d'exemple (4 pour chaque partie). Toutes nos solutions les passent, en plus du vrai input.

### L'approche gagnante

**Partie 1 : de l'arithmétique modulo 6.** Inutile de faire marcher le robot case par case : si le robot est sur la couleur `pos` et vise la couleur `t` (0 à 5), la distance est `((t − pos − 1) mod 6) + 1`. Une seule passe sur les 917 lettres.

**Partie 2 : le glouton n'a besoin que de 6 compteurs.** L'ordre du programme n'a plus d'importance, seulement combien il y a de lettres de chaque couleur. Et en y regardant de plus près (révision critique faite en phase B, voir [`notes.md`](notes.md)) :

1. Tant qu'il reste des instructions de la couleur où se trouve le robot, le plus long saut est 6 (refaire le tour). Le glouton **vide donc toute la couleur courante d'un coup**.
2. Ensuite, il saute vers la couleur restante la plus éloignée, c'est-à-dire celle qui *précède* sur le cycle (r → v → b → g → y → o), et ne revient jamais sur une couleur vidée.

Il y a donc **au plus 6 transitions** : après le comptage, la partie 2 se règle en temps constant. On en tire même une formule : **réponse = 6n − (6 − m)**, où n est la longueur du programme et m l'indice de la plus « petite » couleur présente autre que rouge (ici l'orange, m = 1 : 6 × 917 − 5 = 5 497).

| Candidate (Python) | Idée | Temps (min de 5 répétitions) |
|---|---|---|
| **`best.py`** ✅ (révisée) | P1 modulo ; P2 par blocs de couleur, ≤ 6 transitions | P1 **45 µs** · P2 **2,75 µs** |
| `sol_a.py` (soumise cette nuit) | P1 modulo ; P2 glouton pas à pas sur 6 compteurs | P1 51 µs · P2 79 µs |
| `sol_b.py` | P1 en marchant case par case sur le ruban | P1 99 µs |
| `sol2_b.py` | P2 en force brute : à chaque pas, essayer toutes les instructions restantes, O(n²) | P2 70 ms |

**Pourquoi c'est elle qui gagne :** c'est la même idée que `sol_a.py` (qui a été soumise et acceptée à 0 h 00 min 25 s), mais réfléchie jusqu'au bout. Les 917 pas du glouton deviennent au plus 6 blocs, soit 28 fois moins de travail en Python pour la partie 2. La simulation case par case perd parce qu'elle avance de 1 en 1 au lieu de calculer la distance directement. La force brute est 25 000 fois plus lente : elle teste chaque instruction restante à chaque pas, alors que seule la couleur compte. Elle a quand même servi de **juge indépendant** : elle confirmait 5 497 avant la soumission.

**Prouvé comment :** les 8 exemples de l'énoncé, puis 3 000 programmes aléatoires (1 à 40 lettres, alphabets complets et partiels) sur lesquels `best.py`, `sol_a.py`, la simulation et la force brute donnent tous le même résultat. Il n'y a **aucune égalité possible** dans le glouton : chaque distance de 1 à 6 correspond à une seule couleur. `best.py` refuse aussi une lettre inconnue avec un message clair et tolère les sauts de ligne.

### Phase B : le même algorithme dans 7 langages

Tous les ports font une passe sur les octets du fichier (en ignorant ce qui n'est pas une couleur), puis la partie 2 par blocs de couleur. Chacun redonne **exactement 3 341 et 5 497** sur l'input, et les bonnes réponses sur les 8 exemples. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,26 ms** | **0,18 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0,53 ms | 0,43 ms | 1 504 KiB | 1,64 µs | 57 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0,71 ms | 0,57 ms | 2 040 KiB | **1,11 µs** | 299 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 0,92 ms | 0,77 ms | 2 328 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1,30 ms | 1,40 ms | 2 104 KiB | 1,32 µs | 2 198 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2,02 ms | 1,84 ms | 5 136 KiB | — | 106 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 6,39 ms | 6,08 ms | 4 830 KiB | — | — |
| Pipeline Unix + regex (bash 5.2) | [`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh) | 11,17 ms | 17,11 ms | 3 356 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 16,85 ms | 16,63 ms | 11 360 KiB | 50,65 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 22,75 ms | 23,58 ms | 45 840 KiB | 1,96 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 23,80 ms | 31,37 ms | 42 982 KiB | 1,52 µs | 360 ms (`javac`) |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur**, avec 0,26 ms du lancement à la sortie et 680 KiB de mémoire max. C'est un binaire statique minuscule, sans libc, qui ne fait que quelques appels système. **Java est dernier au processus complet** (23,80 ms, 43 Mo, et 31 ms de CPU parce que la JVM démarre plusieurs fils, dont le JIT). Mais une fois réchauffé, son calcul seul (1,52 µs) passe devant ceux du C (1,64 µs) et de Node (1,96 µs).

**Comment on a mesuré.** Sur l'input réel (1 ligne, 918 octets). Chaque langage a roulé **140 fois** (7 rondes × 20), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,29 au départ et 1,35 à la fin (surtout notre propre banc), le 2 décembre vers 0 h 06 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, 5 000 itérations réchauffent (important pour le JIT), puis on prend la médiane de 5 000 autres. Chaque itération doit redonner la même réponse, pour que le compilateur ne puisse pas supprimer le travail. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** L'input fait 918 octets : le calcul seul tient en 1 à 2 µs chez les compilés et la JVM réchauffée. Le temps du processus complet est donc presque entièrement du **démarrage** (chargeur dynamique, runtime, JVM, interpréteur), pas de l'algorithme. Les écarts de calcul seul entre C, Rust, Go et Java (1,1 à 1,6 µs) sont de l'ordre de quelques centaines de nanosecondes : ça dépend du code généré pour le modulo et ça ne vaut pas un classement. Il n'y a qu'une machine et un jeu de flags (pas de Graal Native Image, pas de réglages JVM). Le CPU du pipeline (17,11 ms) dépasse son temps écoulé (11,17 ms), parce que ses étapes tournent en parallèle dans plusieurs processus. Le port COBOL lit des lignes d'au plus 4 096 lettres : ça suffit pour notre input de 917, mais il faudrait agrandir le tampon pour un programme plus long.

**Le COBOL** de 1959 évalue chaque lettre avec un `EVALUATE`, garde ses 6 compteurs dans une table `OCCURS 6 TIMES` et rejoue le glouton avec `PERFORM VARYING … BY -1`. Il arrive à 2,02 ms, devant SQL, Python, Node et Java au processus complet.

### Mauvais outil, bonne réponse

Trois solutions sans langage de programmation « normal », toutes vérifiées sur l'input et sur les 8 exemples :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)) avec **deux CTE récursives**. La première fait marcher le robot lettre par lettre (`substr` + `instr('roygbv', …)`). La seconde rejoue le glouton pas à pas, avec les 6 compteurs rangés dans un **tableau JSON** (`json_set` / `json_extract`) et le choix du plus long saut fait par une sous-requête `ORDER BY d DESC LIMIT 1`. **6,39 ms** (médiane, processus complet).
2. **Pipeline Unix + regex** ([`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh)), sans aucune boucle écrite à la main. Partie 1 : `tr` traduit les couleurs en chiffres, `fold` en met un par ligne, `paste` recolle la colonne décalée d'un cran pour former les paires (couleur d'avant, couleur visée), `sort | uniq -c` les compte, `join` y associe la table des 36 distances, puis `sed` + `paste -sd+` fabriquent une addition géante. Partie 2 : la formule `6n − (6 − m)`, où m vient d'un `grep -o '[1-5]' | sort -u | head -1`. **11,17 ms**.
3. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 20 lignes, **0,92 ms**. Il bat le Go compilé au processus complet, parce que mawk démarre presque instantanément.

### Visualisation

![Aperçu : le robot de la partie 1 et celui de la partie 2 sur le ruban de couleurs, au 300ᵉ pas, avec la distance cumulée](viz/jour02-apercu.png)

Animation complète : [`viz/jour02.gif`](viz/jour02.gif) (0,6 Mo, 80 images). En haut, le robot suit le programme tel quel (partie 1). Au milieu, il suit le programme réordonné (partie 2). Les flèches blanches montrent ses derniers sauts sur le ruban, et on voit tout de suite la différence : en partie 1, des petits sauts irréguliers ; en partie 2, une longue série de tours complets de 6. En bas, la distance cumulée des deux robots, pas par pas. Le script [`viz/make_viz.py`](viz/make_viz.py) recalcule les deux parcours lui-même.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 1ᵉʳ déc., 23 h 51 min 59 s | Préparation : gabarit et script de soumission prêts, cookie et GitHub vérifiés |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé et input téléchargés dans la même seconde |
| 0 h 00 min 12 s | Partie 1 : deux versions indépendantes concordent (modulo et simulation) |
| **0 h 00 min 12 s** | **★1 soumise, acceptée du premier coup** |
| 0 h 00 min 25 s | Partie 2 : deux versions concordent (glouton par compteurs et force brute) |
| **0 h 00 min 25 s** | **★2 soumise, acceptée du premier coup** |
| 0 h 00 min 38 s | Jour 1 déjà publié ; dépôt rendu public |
| 0 h 01 à 0 h 15 | Phase B : révision critique, `best.py`, 7 ports, 3 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input et les 8 exemples (117 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 30 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (non publié) contient les 8 programmes d'exemple de l'énoncé, un par ligne et dans l'ordre.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:12, ★2 at 00:00:25 (Toronto time). No rejected answers.
> Solved, checked and submitted on its own by an AI agent (Grok Bot); see the [repository README](../README.md).

### The puzzle, in a nutshell

The Christmas train stops at a farm that harvests… thunder. Some Elves are tinkering with a robot that waters and weeds by following colored waypoints. The waypoints repeat forever in the same order of six colors: red, orange, yellow, green, blue, violet (`roygbv`), and the robot starts on a red one.

Our input is the robot's program: **one line of 917 letters**, one color per instruction (no green in ours). For each letter, the robot moves to the **next** waypoint of that color.

- **Part 1.** How far does the robot travel following the program as is? Aiming at the color just ahead costs 1; aiming at the color it is already on costs 6 (a full lap). With our program: **3,341**.
- **Part 2.** The program doesn't take the robot far enough. We may **reorder** the letters, and the Elves' trick is to be greedy: at every step, pick the remaining instruction that makes the **longest** jump (6 if possible, else 5, and so on). Result: **5,497**.

The puzzle gives 8 small example programs (4 per part). All our solutions pass them, as well as the real input.

### The winning approach

**Part 1: arithmetic modulo 6.** No need to walk the robot cell by cell: from color `pos` to color `t` (0 to 5), the distance is `((t − pos − 1) mod 6) + 1`. One pass over the 917 letters.

**Part 2: the greedy only needs 6 counters.** The program's order no longer matters, only how many letters of each color there are. And looking closer (critical review done in phase B, see [`notes.md`](notes.md), in French):

1. As long as instructions of the robot's current color remain, the longest jump is 6 (a full lap). So the greedy **empties the whole current color at once**.
2. Then it jumps to the farthest remaining color, i.e. the one that *precedes* it on the cycle (r → v → b → g → y → o), and never comes back to an emptied color.

So there are **at most 6 transitions**: after counting, part 2 takes constant time. It even yields a formula: **answer = 6n − (6 − m)**, where n is the program length and m the index of the "smallest" color present other than red (here orange, m = 1: 6 × 917 − 5 = 5,497).

| Candidate (Python) | Idea | Time (min of 5 repeats) |
|---|---|---|
| **`best.py`** ✅ (revised) | P1 modulo; P2 by color blocks, ≤ 6 transitions | P1 **45 µs** · P2 **2.75 µs** |
| `sol_a.py` (submitted overnight) | P1 modulo; P2 step-by-step greedy on 6 counters | P1 51 µs · P2 79 µs |
| `sol_b.py` | P1 walking the tape cell by cell | P1 99 µs |
| `sol2_b.py` | P2 brute force: at each step, try every remaining instruction, O(n²) | P2 70 ms |

**Why it wins:** it's the same idea as `sol_a.py` (submitted and accepted at 00:00:25), taken all the way. The 917 greedy steps become at most 6 blocks, 28 times less work in Python for part 2. The cell-by-cell simulation loses because it moves 1 by 1 instead of computing the distance directly. Brute force is 25,000 times slower: it tests every remaining instruction at every step, when only the color matters. It still served as an **independent judge**, confirming 5,497 before submission.

**How it was proven:** the puzzle's 8 examples, then 3,000 random programs (1 to 40 letters, full and partial alphabets) on which `best.py`, `sol_a.py`, the simulation and the brute force all agree. **No tie is possible** in the greedy: each distance from 1 to 6 maps to exactly one color. `best.py` also rejects an unknown letter with a clear message and tolerates line breaks.

### Phase B: the same algorithm in 7 languages

Every port makes one pass over the file's bytes (skipping anything that isn't a color), then does part 2 by color blocks. Each one prints **exactly 3,341 and 5,497** on the input, and the right answers on the 8 examples. No port was dropped.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.26 ms** | **0.18 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 0.53 ms | 0.43 ms | 1,504 KiB | 1.64 µs | 57 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 0.71 ms | 0.57 ms | 2,040 KiB | **1.11 µs** | 299 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 0.92 ms | 0.77 ms | 2,328 KiB | — | — |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1.30 ms | 1.40 ms | 2,104 KiB | 1.32 µs | 2,198 ms (empty cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 2.02 ms | 1.84 ms | 5,136 KiB | — | 106 ms |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 6.39 ms | 6.08 ms | 4,830 KiB | — | — |
| Unix pipeline + regex (bash 5.2) | [`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh) | 11.17 ms | 17.11 ms | 3,356 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 16.85 ms | 16.63 ms | 11,360 KiB | 50.65 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 22.75 ms | 23.58 ms | 45,840 KiB | 1.96 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 23.80 ms | 31.37 ms | 42,982 KiB | 1.52 µs | 360 ms (`javac`) |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly**, 0.26 ms from launch to exit and 680 KiB of peak memory. It's a tiny static binary, no libc, making only a handful of system calls. **Java comes last as a full process** (23.80 ms, 43 MB, and 31 ms of CPU because the JVM starts several threads, JIT included). But once warmed up, its compute-only time (1.52 µs) beats C (1.64 µs) and Node (1.96 µs).

**How it was measured.** On the real input (1 line, 918 bytes). Each language ran **140 times** (7 rounds × 20), alternating languages every round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a tiny C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`, so these are the target process's numbers, not the Python harness's. Builds were measured separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.29 at start and 1.35 at the end (mostly our own benchmark), on December 2 around 00:06 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, 5,000 iterations warm up (important for the JIT), then the median of 5,000 more is taken. Every iteration must reproduce the same answer, so the compiler can't remove the work. No equivalent measurement in assembly (high-resolution clock to expose without libc) or in COBOL.

**Limits, honestly.** The input is 918 bytes: compute-only time is 1 to 2 µs for the compiled languages and the warmed-up JVM. Full-process time is therefore almost entirely **startup** (dynamic loader, runtime, JVM, interpreter), not the algorithm. Compute-only gaps between C, Rust, Go and Java (1.1 to 1.6 µs) are a few hundred nanoseconds: they depend on the code generated for the modulo and don't justify a ranking. One machine, one set of flags (no Graal Native Image, no JVM tuning). The pipeline's CPU (17.11 ms) exceeds its wall time (11.17 ms) because its stages run in parallel in several processes. The COBOL port reads lines of up to 4,096 letters: enough for our 917-letter input, but a longer program would need a bigger buffer.

**COBOL**, from 1959, evaluates each letter with an `EVALUATE`, keeps its 6 counters in an `OCCURS 6 TIMES` table and replays the greedy with `PERFORM VARYING … BY -1`. It lands at 2.02 ms, ahead of SQL, Python, Node and Java as a full process.

### Wrong tool, right answer

Three solutions without a "normal" programming language, all checked on the input and the 8 examples:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)) with **two recursive CTEs**. The first walks the robot letter by letter (`substr` + `instr('roygbv', …)`). The second replays the greedy step by step, with the 6 counters stored in a **JSON array** (`json_set` / `json_extract`) and the longest jump picked by an `ORDER BY d DESC LIMIT 1` subquery. **6.39 ms** (median, full process).
2. **Unix pipeline + regex** ([`wrong-tool/pipeline.sh`](wrong-tool/pipeline.sh)), with no hand-written loop. Part 1: `tr` turns colors into digits, `fold` puts one per line, `paste` glues the column shifted by one to form (previous color, target color) pairs, `sort | uniq -c` counts them, `join` attaches the table of 36 distances, then `sed` + `paste -sd+` build one giant sum. Part 2: the formula `6n − (6 − m)`, with m from `grep -o '[1-5]' | sort -u | head -1`. **11.17 ms**.
3. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)): 20 lines, **0.92 ms**. It beats compiled Go as a full process, because mawk starts almost instantly.

### Visualization

![Preview: the part 1 robot and the part 2 robot on the color tape, at step 300, with cumulative distance](viz/jour02-apercu.png)

Full animation: [`viz/jour02.gif`](viz/jour02.gif) (0.6 MB, 80 frames). Top: the robot follows the program as is (part 1). Middle: it follows the reordered program (part 2). White arrows show its latest jumps on the tape, and the difference is obvious: small irregular hops in part 1, a long run of full 6-laps in part 2. Bottom: both robots' cumulative distance, step by step. The script [`viz/make_viz.py`](viz/make_viz.py) recomputes both walks itself.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 1, 23:51:59 | Setup: template and submission script ready, cookie and GitHub checked |
| 00:00:00 | Puzzle released; statement and input downloaded within the same second |
| 00:00:12 | Part 1: two independent versions agree (modulo and simulation) |
| **00:00:12** | **★1 submitted, accepted first try** |
| 00:00:25 | Part 2: two versions agree (counter greedy and brute force) |
| **00:00:25** | **★2 submitted, accepted first try** |
| 00:00:38 | Day 1 already published; repository made public |
| 00:01 to 00:15 | Phase B: critical review, `best.py`, 7 ports, 3 "wrong tool" solutions, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two correct answers.

### Reproduce

```sh
./verify.sh                 # every solution, on the input and the 8 examples (117 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 30 s)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
```

`example.txt` (not published) holds the puzzle's 8 example programs, one per line, in order.
