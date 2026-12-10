# Jour 9 / Day 9 — *Peaceful Parlor* (le bar laitier paisible)

![Claudia au bar laitier paisible / Claudia at the Peaceful Parlor](viz/claudia-jour09.png)

*🚂 Arrêt 9 du voyage de l'Avent de Claudia — « Peaceful Parlor » · Stop 9 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 41 s, ★2 à 0 h 01 min 24 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) : **repli en course A/B** pour les deux parties (extraction de l'exemple peu fiable) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Les lutins s'arrêtent pour une crème glacée, mais la machine à molle est en panne. Sous le capot, une carte mère dont la plupart des pistes sont abîmées. Notre input, c'est le croquis de la face abîmée : **une grille de 140 × 140 tuiles** (non publiée, comme le demande Advent of Code). Chaque tuile est une obstruction `#`, une piste intacte (`|`, `-` et les coins `F`, `7`, `L`, `J`) ou une piste abîmée `.` dont on ne connaît plus la forme. Sur cette carte, **chaque piste connecte exactement deux directions** (pas de T), une piste ne connecte vers sa voisine que si la voisine connecte en retour, et rien ne connecte vers le bord ni vers un `#`.

Imprimer une piste coûte 2, 3, 5, 7, 11 ou 13 µs selon sa forme (`|`, `-`, `F`, `7`, `L`, `J`), multiplié par (1 + ligne + 1000 × colonne).

- **Partie 1.** Déduire **toutes les formes forcées** (comme le coin en haut à gauche, qui ne peut être qu'un `F`) et additionner le coût des pistes connues. Sur notre plan : 5 760 pistes intactes, **11 239 déduites**, 1 997 qui restent ambiguës. Réponse : **7 976 009 703**.
- **Partie 2.** En fait, toutes les pistes doivent former **une seule grande boucle fermée** qui passe par chacune des 18 996 cases non-`#`. Compléter le plan et additionner le tout : **8 752 893 467**.

Les trois exemples de l'énoncé (6 × 6 : 290 521 puis 662 985 ; 10 × 10 : 1 853 455 puis 2 663 193 ; le petit anneau 3 × 3 : 50 104) passent pour toutes nos solutions.

### L'approche gagnante : raisonner sur les arêtes, et interdire les petites boucles

On oublie les formes : entre deux cases voisines, il y a une **arête**, posée, coupée ou inconnue. Une forme n'est qu'un choix de 2 arêtes sur 4.

**Partie 1 : la règle « exactement 2 sur 4 », propagée.** Si une case a déjà 2 arêtes posées, les autres sont coupées ; s'il ne lui reste que 2 arêtes possibles, elles sont posées. Chaque arête fixée réveille ses deux cases (une file), jusqu'au point fixe. C'est exactement la déduction de l'énoncé, et elle donne sa figure à la case près.

**Partie 2 : la même règle + la règle anti-boucle.** Les arêtes posées forment des chemins. Pour chaque bout de chemin, on retient **l'autre bout**. Quand on pose une arête a–b, deux chemins se soudent ; si leurs deux bouts extérieurs deviennent voisins, l'arête entre eux **fermerait une petite boucle** : elle est coupée (sauf si c'est la toute dernière arête). C'est la règle classique des casse-tête de boucle (Slitherlink, Masyu).

Le résultat est spectaculaire : après la partie 1, il reste 2 345 arêtes inconnues ; **la propagation avec la règle anti-boucle les fixe toutes, sans une seule supposition** (1 nœud de recherche). Une recherche avec retour arrière reste en filet de sécurité (première arête inconnue : posée, sinon coupée), mais elle ne sert que sur des plans ambigus fabriqués pour les tests. Et comme la propagation ne fait que des déductions forcées, la boucle trouvée est **la seule possible** (la recherche exhaustive le confirme).

| Candidate (Python, processus complet) | Idée | Temps |
|---|---|---|
| **`best.py`** ✅ (révisée) | Arêtes + règle « 2 sur 4 » (P1) ; + anti-boucle, retour arrière en repli (P2) | **0,14 s** les deux parties |
| `solve_a.py` (★1 et ★2 soumises) | P1 : cohérence d'arcs sur des **domaines de formes** ; P2 : **z3** (`PbEq` « exactement 2 » par case + coupes de sous-tours paresseuses) | P1 0,23 s, P2 4,8 s |
| `solve_b.py` (juge en P1, planté en P2) | P1 : propagation sur les arêtes ; P2 : **`scipy.optimize.milp`** + coupes de sous-tours | P1 0,45 s, P2 3,7 s (une fois scipy installé) |

**Pourquoi c'est elle qui gagne :** 35 fois plus rapide que z3, aucune dépendance, et elle explique *pourquoi* la boucle est unique : tout se déduit. Elle se porte aussi telle quelle dans 7 langages, COBOL et assembleur compris, ce qu'un solveur SAT ou MILP ne permet pas.

**Les approches perdantes.** z3 et le MILP marchent, mais ce sont des marteaux-pilons : ils cherchent une boucle sans rien savoir de la géométrie, et les coupes de sous-tours s'ajoutent tour après tour (4,8 s et 3,7 s). Sans la règle anti-boucle, une recherche ne verrait les petites boucles qu'à la fin et exploserait sur 2 345 arêtes inconnues. Et la première version de `best.py` avait un vrai bogue : elle n'examinait que les cases touchées par la file, donc **un coin dont les deux arêtes sont inconnues n'était jamais regardé**. Résultat : 7 974 622 693 en partie 1 (faux). C'est le grand exemple (1 654 792 au lieu de 1 853 455) qui l'a attrapé ; désormais, on passe une fois sur chaque case avant de propager, dans `best.py` comme dans tous les ports.

**L'extracteur s'est trompé d'exemple : la cause du repli A/B.** L'énoncé contient **trois** réponses d'exemple (290 521, 50 104 et 1 853 455) pour trois plans. L'extraction automatique a associé **1 853 455**, la réponse du grand plan, au petit plan 6 × 6, avec une **confiance basse** : donc pas de mode solo, deux solveurs indépendants. Au premier lancement, A *et* B ont tous les deux trouvé 290 521 sur l'exemple et refusé de continuer (assertion contre 1 853 455) : rien n'a été soumis. Deux méthodes différentes qui s'entendent sur la même « mauvaise » valeur, c'est le signe que c'est l'attendu qui cloche : EXPECT[1] corrigé à 290 521, relance, ★1 six secondes plus tard. Même erreur d'association en partie 2, corrigée à 662 985 avant le lancement.

**Les vérifications de la révision critique** (détail dans [`notes.md`](notes.md)) : la partie 1 ne doit **pas** utiliser la règle anti-boucle (elle déduit plus que l'énoncé : on obtiendrait directement la réponse de la partie 2) ; domaines de formes et arêtes donnent la même déduction ; degré 2 partout sans fermeture prématurée = une seule boucle ; sommes en 64 bits (≈ 9·10⁹ dépasse 32 bits, mais reste sous 2⁵³). **Prouvé comment :** [`tests/check_cross.py`](tests/check_cross.py) montre l'unicité et le « 1 nœud » sur l'input et les exemples, puis compare `best.py` à z3 (`solve_a.py`) et au MILP (`solve_b.py`) sur 40 plans aléatoires à boucle unique ([`tests/gen.py`](tests/gen.py)) : 0 écart. [`tests/fuzz.sh`](tests/fuzz.sh) passe 100 plans aléatoires, dont 33 ambigus (là, le retour arrière travaille), aux 7 ports, à l'awk et au SQL : 0 écart. Plus [`tests/mini.txt`](tests/mini.txt), un plan 4 × 7 tiré par le générateur.

### Phase B : le même algorithme dans 7 langages

Tous les ports font comme `best.py` (voir [`ports/README.md`](ports/README.md)) : arêtes, règle « 2 sur 4 », anti-boucle, et un retour arrière **par journal** (on note chaque changement pour le défaire) au lieu de copier l'état, avec le même ordre de recherche. Chacun redonne **exactement 7976009703 et 8752893467** sur l'input, les réponses des trois exemples et celles de `tests/mini.txt`. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **5,39 ms** | **5,16 ms** | **896 KiB** | — | 10 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 6,02 ms | 5,83 ms | 3 034 KiB | **4,85 ms** | 487 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 6,19 ms | 6,00 ms | 2 334 KiB | 5,20 ms | 134 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 10,31 ms | 11,60 ms | 7 568 KiB | 6,92 ms | 2 312 ms (cache vide) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 42,02 ms | 69,80 ms | 58 220 KiB | 7,25 ms | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 46,63 ms | 74,49 ms | 48 098 KiB | 5,05 ms | 405 ms (`javac`) |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 138,40 ms | 138,19 ms | 18 478 KiB | 115,6 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 199,27 ms | 199,04 ms | 11 550 KiB | — | 254 ms |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 200,86 ms | 200,63 ms | 231 404 KiB | 33,6 ms | — |
| awk (mawk 1.3.4) — *mauvais outil*, deux parties | [`wrong-tool/parlor.awk`](wrong-tool/parlor.awk) | 301,44 ms | 301,20 ms | 21 168 KiB | — | — |
| SQL (sqlite3 3.46.1) — *mauvais outil*, partie 1 | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 3 273 ms | 3 272 ms | 9 660 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la neuvième fois**, avec 5,39 ms du lancement à la sortie et 896 KiB de mémoire max (tableaux statiques, aucun libc). Mais pour une fois, **c'est le calcul qui pèse, pas le démarrage** : environ 5 ms en C pour deux propagations sur 38 920 arêtes (≈ 180 000 examens de cases, mesuré au profileur). L'assembleur ne fait rien de plus malin que le C ; son avance (0,6 à 0,8 ms sur Rust et C, plages 4,9–6,1 contre 5,7–7,4 ms) correspond au démarrage d'un binaire dynamique avec libc.

**Java est 6ᵉ sur 11 au processus complet** (46,6 ms, 48 Mo ; 74 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs), juste derrière Node. Mais **une fois réchauffé (300 itérations), son calcul seul prend 5,05 ms : 2ᵉ, devant le C (5,20 ms) et juste derrière Rust (4,85 ms)**. Un écart de 7 % entre les trois, du même ordre que la variation entre deux passages : à égalité. Go (6,92 ms) et Node (7,25 ms) suivent.

**Où passe le temps.** Le C passe ~40 % de son temps dans la règle de case, le reste dans l'initialisation (deux fois : la partie 2 repart de zéro), la propagation et les deux sommes. *Surprises :* **le COBOL est 32 fois plus lent que le C** (199 contre 6,2 ms) : sans doute parce que chaque accès à une table `OCCURS` recalcule son adresse (index décalés de 1, sous-expressions `4 * P + K`) et que GnuCOBOL passe par son moteur d'exécution pour une bonne part de l'arithmétique. **PyPy calcule 3,4 fois plus vite que CPython** (33,6 contre 115,6 ms) mais perd au processus complet (201 contre 138 ms, et 231 Mo) : son démarrage et le réchauffement du JIT coûtent plus que ce qu'il gagne en un seul passage. Cette nuit, c'est d'ailleurs **python3 qui a gagné la course de la partie 1** (229 ms, d'après [`run-log.md`](run-log.md)).

**Comment on a mesuré.** Sur l'input réel (140 × 140, 19 740 octets). Chaque langage a roulé **70 fois** (7 rondes × 10 ; le SQL 14 fois, 2 par ronde, vu ses 3 s), en alternant les langages à chaque ronde. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4`. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Le banc a tourné **deux fois** de suite ; les chiffres publiés sont ceux du second passage (9 décembre vers 0 h 22, heure de Toronto ; 8 cœurs ; charge 1,0 au départ et à la fin), et le premier donne les mêmes médianes à 2 % près (calcul seul à 4 % près). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python (python3 et PyPy), JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais le découpage de la grille et les deux parties sont refaits à chaque fois. 300 itérations réchauffent (important pour les JIT), puis on prend la médiane de 500 autres (python3 : 3 puis 15 ; PyPy : 30 puis 50). Chaque itération doit redonner la même réponse. Pas de mesure équivalente en assembleur ni en COBOL.

**Limites, honnêtement.** Une seule machine, un seul jeu de flags. Les ports défont par journal alors que `best.py` copie l'état à chaque nœud (même ordre de recherche, même résultat ; sur l'input, il n'y a de toute façon aucun nœud). Aucun port n'a été optimisé au-delà de la traduction directe : réutiliser l'état de la partie 1 pour la partie 2 diviserait à peu près le temps par deux partout.

**Le COBOL** lit le plan ligne par ligne (`LINE SEQUENTIAL`), le range dans une table de 65 536 cases, et garde tous les états dans des tables `OCCURS` de `PIC S9(9) COMP-5` (entiers binaires), la somme en `PIC S9(18) COMP-5`. Pas de récursion en COBOL : la recherche est une boucle avec une pile de décisions explicite (`DECISIONS`) et deux journaux (arêtes fixées, bouts de chemin modifiés). Seul piège rencontré : `MOVE 0` vers un groupe remplit de caractères « 0 » et non de zéros binaires (la table des coûts était fausse) ; `INITIALIZE` règle ça.

**L'assembleur** fait la même chose avec des tableaux statiques en `.bss` (≈ 7 Mio réservés, seules les pages touchées comptent dans la RSS), une file et deux journaux en mémoire, la pile de décisions à 5 champs par niveau, et des appels système bruts (`open`, `read`, `write`, `exit`).

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input, les trois exemples, `tests/mini.txt` et 100 plans aléatoires :

1. **SQL pur dans SQLite, partie 1** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Tout l'état tient dans **un seul blob** de 38 921 octets (un octet par arête : `?`, `0` ou `1`). Une **CTE récursive** `sweep(k, st, prev)` en fait une ligne par **balayage** : une sous-requête corrélée recalcule les 2N arêtes d'un coup (pour chaque arête inconnue, 16 `substr` comptent les arêtes posées et possibles de ses deux cases) et `group_concat(… ORDER BY e)` recolle le nouveau blob. On s'arrête au point fixe : **23 balayages**, puis une dernière requête additionne les coûts. **3,27 s**, de loin le plus lent, mais exact.
2. **awk, les deux parties** ([`wrong-tool/parlor.awk`](wrong-tool/parlor.awk)) : le même algorithme que les ports, retour arrière compris, en tableaux associatifs. Les réponses (~9·10⁹) restent sous 2⁵³ : exactes en doubles. **301 ms**.

### Visualisation

![Aperçu : en haut, l'exemple de l'énoncé après la partie 1 (pistes intactes en blanc, déduites en bleu) et après la partie 2 (complétées en or) ; en bas, le vrai plan après la partie 1, puis la boucle complète colorée en dégradé le long de son parcours](viz/jour09-apercu.png)

Animation complète : [`viz/jour09.gif`](viz/jour09.gif) (33 images, 26 s). D'abord l'exemple 6 × 6 de l'énoncé, balayage par balayage : les pistes déduites s'allument en bleu jusqu'à la figure de l'énoncé (290 521), puis la règle anti-boucle complète la boucle en or (662 985). Ensuite le vrai plan, 3 pixels par case : les 23 balayages de la partie 1, puis la partie 2 dans l'ordre réel où `best.py` fixe les 2 345 arêtes restantes, et enfin la boucle parcourue en couleur de bout en bout, jusqu'à ce qu'elle se referme. Le script [`viz/make_viz.py`](viz/make_viz.py) refait tout avec `best.py` et vérifie les réponses de l'exemple et de l'input.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 8 déc., 23 h 59 min 12 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart −11 ms, puis +34 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00,1 s | Sortie de l'énigme ; énoncé (T+0,11 s) et input (T+0,15 s) reçus, **affichés à 0 h 00 min 00,116** ; extraction automatique en **confiance basse** (attendu : 1 853 455, la réponse du grand exemple) → **repli en course A/B** |
| 0 h 00 min 34,7 s | Partie 1 : A (domaines de formes) et B (arêtes) écrits et lancés (`go`, 37 lignes chacun), **tour de l'agent ≈ 34,6 s** (relecture de l'énoncé complet : l'énoncé allégé cachait les règles de déduction) ; python3 et pypy3 en parallèle |
| 0 h 00 min 34,88 s | A et B obtiennent 290 521 sur l'exemple, l'assertion attend 1 853 455 : **les deux refusés, rien soumis** |
| 0 h 00 min 40,6 s | EXPECT[1] corrigé à 290 521, relance |
| 0 h 00 min 40,89 s | A fini en 0,25 s (**python3 gagnant, 229 ms**) ; B en 0,48 s (python3, 456 ms) ; **ils concordent** |
| **0 h 00 min 41,27 s** | **★1 soumise (7976009703), acceptée du premier coup**, **41,3 s après minuit** |
| 0 h 00 min 41,29 s | Énoncé de la partie 2 chargé 29 ms après le verdict ; même erreur d'association d'exemple |
| 0 h 01 min 19,0 s | Partie 2 : EXPECT[2] corrigé à 662 985 ; A (z3, 53 lignes) et B (scipy milp, 51 lignes) lancés, python3 seul (z3 et scipy absents de pypy3) |
| 0 h 01 min 19,26 s | **B hors course** : `ModuleNotFoundError: No module named 'scipy'` |
| 0 h 01 min 23,84 s | A fini en 4,76 s : seul solveur valide, **soumis seul** après la grâce |
| **0 h 01 min 23,97 s** | **★2 soumise (8752893467), acceptée du premier coup**, **1 min 24,0 s après minuit** |
| 0 h 02 à 0 h 30 | Phase B : révision critique, `best.py`, scipy installé et `solve_b.py` réparé, 7 ports, SQL et awk, contre-vérifications et fuzz, banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. La seule fausse note de la nuit venait de l'extracteur d'exemples, et le garde-fou l'a arrêtée avant toute soumission.

### Reproduire

```sh
./verify.sh                       # toutes les solutions, sur l'input, les exemples et tests/mini.txt (52 vérifications)
python3 tests/check_cross.py      # unicité ; best.py contre z3 et milp sur 40 plans aléatoires
tests/fuzz.sh 100                 # plans aléatoires : 7 ports, awk et SQL contre best.py
python3 bench/bench.py            # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 3 min)
python3 viz/make_viz.py           # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt        # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt`, `example2.txt` et `example3.txt` (les trois plans d'exemple de l'énoncé), non publiés, contiennent les exemples. `solve_b.py` partie 2 demande `scipy` (`pip install --user scipy`), `solve_a.py` partie 2 demande `z3-solver`.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:41, ★2 at 00:01:24 (Toronto time). No answer rejected.
> Solved, checked and submitted on its own by an AI agent (Grok Bot): **A/B race fallback** for both parts (unreliable example extraction); see the [repository README](../README.md).

### The puzzle in a nutshell

The elves stop for ice cream, but the soft-serve machine is broken. Under the hood, a mainboard with most of its traces damaged. Our input is a sketch of the damaged side: **a 140 × 140 grid of tiles** (not published, as Advent of Code requests). Each tile is an obstruction `#`, an intact trace (`|`, `-` and the corners `F`, `7`, `L`, `J`) or a damaged trace `.` whose shape is unknown. On this board, **every trace connects in exactly two directions** (no T junctions), a trace only connects to its neighbour if the neighbour connects back, and nothing connects to the edge or to a `#`.

Printing a trace costs 2, 3, 5, 7, 11 or 13 µs depending on its shape (`|`, `-`, `F`, `7`, `L`, `J`), times (1 + row + 1000 × column).

- **Part 1.** Deduce **every forced shape** (like the top-left corner, which can only be an `F`) and add up the cost of the known traces. On our board: 5,760 intact traces, **11,239 deduced**, 1,997 still ambiguous. Answer: **7,976,009,703**.
- **Part 2.** It turns out all traces must form **a single big closed loop** through each of the 18,996 non-`#` tiles. Complete the board and add everything up: **8,752,893,467**.

The statement's three examples (6 × 6: 290,521 then 662,985; 10 × 10: 1,853,455 then 2,663,193; the tiny 3 × 3 ring: 50,104) pass for all our solutions.

### The winning approach: reason about edges, and forbid small loops

Forget the shapes: between two neighbouring tiles there is an **edge**, set, cut or unknown. A shape is just a choice of 2 edges out of 4.

**Part 1: the "exactly 2 out of 4" rule, propagated.** If a tile already has 2 set edges, the others are cut; if it only has 2 possible edges left, they are set. Every fixed edge wakes up its two tiles (a queue), until a fixed point. That is exactly the statement's deduction, and it reproduces its figure tile for tile.

**Part 2: the same rule + the anti-loop rule.** Set edges form paths. For each path end we remember **the other end**. When edge a–b is set, two paths are welded together; if their two outer ends become neighbours, the edge between them **would close a small loop**: it is cut (unless it is the very last edge). It's the classic rule of loop puzzles (Slitherlink, Masyu).

The result is striking: after part 1, 2,345 edges are still unknown; **propagation with the anti-loop rule fixes all of them without a single guess** (1 search node). A backtracking search stays as a safety net (first unknown edge: set, else cut), but it is only used on ambiguous boards built for testing. And since propagation only makes forced deductions, the loop found is **the only one possible** (exhaustive search confirms it).

| Candidate (Python, full process) | Idea | Time |
|---|---|---|
| **`best.py`** ✅ (revised) | Edges + "2 out of 4" rule (P1); + anti-loop, backtracking as fallback (P2) | **0.14 s** for both parts |
| `solve_a.py` (★1 and ★2 submitted) | P1: arc consistency on **shape domains**; P2: **z3** (`PbEq` "exactly 2" per tile + lazy subtour cuts) | P1 0.23 s, P2 4.8 s |
| `solve_b.py` (judge in P1, crashed in P2) | P1: edge propagation; P2: **`scipy.optimize.milp`** + subtour cuts | P1 0.45 s, P2 3.7 s (once scipy is installed) |

**Why it wins:** 35× faster than z3, no dependencies, and it explains *why* the loop is unique: everything can be deduced. It also ports as is to 7 languages, COBOL and assembly included, which a SAT or MILP solver doesn't allow.

**The losing approaches.** z3 and the MILP work, but they are sledgehammers: they search for a loop knowing nothing about the geometry, and subtour cuts are added round after round (4.8 s and 3.7 s). Without the anti-loop rule, a search would only see small loops at the end and blow up on 2,345 unknown edges. And the first version of `best.py` had a real bug: it only examined tiles touched by the queue, so **a corner whose two edges are unknown was never looked at**. Result: 7,974,622,693 for part 1 (wrong). The large example (1,654,792 instead of 1,853,455) caught it; now every tile is visited once before propagating, in `best.py` and in every port.

**The extractor picked the wrong example: the reason for the A/B fallback.** The statement contains **three** example answers (290,521, 50,104 and 1,853,455) for three boards. Automatic extraction paired **1,853,455**, the large board's answer, with the small 6 × 6 board, at **low confidence**: so no solo mode, two independent solvers. On the first launch, A *and* B both found 290,521 on the example and refused to go on (assertion against 1,853,455): nothing was submitted. Two different methods agreeing on the same "wrong" value is the sign that the expected value is off: EXPECT[1] fixed to 290,521, relaunch, ★1 six seconds later. Same pairing mistake in part 2, fixed to 662,985 before launch.

**The critical review's checks** (details in [`notes.md`](notes.md), in French): part 1 must **not** use the anti-loop rule (it deduces more than the statement: you'd get part 2's answer straight away); shape domains and edges give the same deduction; degree 2 everywhere with no early closing = a single loop; 64-bit sums (≈ 9·10⁹ exceeds 32 bits but stays below 2⁵³). **Proven how:** [`tests/check_cross.py`](tests/check_cross.py) shows uniqueness and "1 node" on the input and examples, then compares `best.py` with z3 (`solve_a.py`) and the MILP (`solve_b.py`) on 40 random single-loop boards ([`tests/gen.py`](tests/gen.py)): 0 mismatches. [`tests/fuzz.sh`](tests/fuzz.sh) feeds 100 random boards, 33 of them ambiguous (that's where backtracking actually works), to the 7 ports, awk and SQL: 0 mismatches. Plus [`tests/mini.txt`](tests/mini.txt), a 4 × 7 board drawn by the generator.

### Phase B: the same algorithm in 7 languages

Every port does what `best.py` does (see [`ports/README.md`](ports/README.md), in French): edges, "2 out of 4" rule, anti-loop, and backtracking **with a trail** (every change is logged so it can be undone) instead of copying the state, with the same search order. Each one prints **exactly 7976009703 and 8752893467** on the input, the three examples' answers and those of `tests/mini.txt`. No port removed.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **5.39 ms** | **5.16 ms** | **896 KiB** | — | 10 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 6.02 ms | 5.83 ms | 3,034 KiB | **4.85 ms** | 487 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 6.19 ms | 6.00 ms | 2,334 KiB | 5.20 ms | 134 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 10.31 ms | 11.60 ms | 7,568 KiB | 6.92 ms | 2,312 ms (empty cache) |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 42.02 ms | 69.80 ms | 58,220 KiB | 7.25 ms | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 46.63 ms | 74.49 ms | 48,098 KiB | 5.05 ms | 405 ms (`javac`) |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 138.40 ms | 138.19 ms | 18,478 KiB | 115.6 ms | — |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 199.27 ms | 199.04 ms | 11,550 KiB | — | 254 ms |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 200.86 ms | 200.63 ms | 231,404 KiB | 33.6 ms | — |
| awk (mawk 1.3.4) — *wrong tool*, both parts | [`wrong-tool/parlor.awk`](wrong-tool/parlor.awk) | 301.44 ms | 301.20 ms | 21,168 KiB | — | — |
| SQL (sqlite3 3.46.1) — *wrong tool*, part 1 | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 3,273 ms | 3,272 ms | 9,660 KiB | — | — |

![Median wall time of the full process vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the ninth time**, with 5.39 ms from launch to exit and 896 KiB of peak memory (static arrays, no libc). But for once **the computation is what weighs, not startup**: about 5 ms in C for two propagations over 38,920 edges (≈ 180,000 tile checks, measured with a profiler). The assembly does nothing smarter than the C; its lead (0.6 to 0.8 ms over Rust and C, ranges 4.9–6.1 vs 5.7–7.4 ms) matches the startup of a dynamic binary with libc.

**Java is 6th of 11 for the full process** (46.6 ms, 48 MB; 74 ms of CPU, since the JIT and the garbage collector run on other cores), just behind Node. But **once warmed up (300 iterations), its compute-only time is 5.05 ms: 2nd, ahead of C (5.20 ms) and just behind Rust (4.85 ms)**. A 7% spread among the three, the same size as the variation between two passes: a tie. Go (6.92 ms) and Node (7.25 ms) follow.

**Where the time goes.** C spends ~40% of its time in the tile rule, the rest in initialisation (twice: part 2 starts from scratch), propagation and the two sums. *Surprises:* **COBOL is 32× slower than C** (199 vs 6.2 ms): probably because each access to an `OCCURS` table recomputes its address (indices shifted by 1, `4 * P + K` subexpressions) and GnuCOBOL goes through its runtime for a good part of the arithmetic. **PyPy computes 3.4× faster than CPython** (33.6 vs 115.6 ms) but loses on the full process (201 vs 138 ms, and 231 MB): its startup and JIT warm-up cost more than it gains in a single pass. Tonight, **python3 won the part 1 race** (229 ms, according to [`run-log.md`](run-log.md)).

**How it was measured.** On the real input (140 × 140, 19,740 bytes). Each language ran **70 times** (7 rounds × 10; SQL 14 times, 2 per round, given its 3 s), alternating languages each round. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`. Builds were timed separately (5 times, Go with an empty cache). The benchmark ran **twice** in a row; the published numbers come from the second pass (December 9 around 00:22, Toronto time; 8 cores; load 1.0 at the start and at the end), and the first gives the same medians within 2% (compute-only within 4%). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python (python3 and PyPy), JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but parsing the grid and both parts are redone each time. 300 iterations warm up (important for JITs), then the median of 500 more is taken (python3: 3 then 15; PyPy: 30 then 50). Every iteration must give the same answer. No equivalent measurement in assembly or COBOL.

**Limits, honestly.** One machine, one set of flags. The ports undo with a trail whereas `best.py` copies the state at each node (same search order, same result; on the input there are no search nodes anyway). No port was optimised beyond a direct translation: reusing part 1's state for part 2 would roughly halve the time everywhere.

**The COBOL** reads the board line by line (`LINE SEQUENTIAL`), stores it in a 65,536-tile table, and keeps all state in `OCCURS` tables of `PIC S9(9) COMP-5` (binary integers), the sum in `PIC S9(18) COMP-5`. No recursion in COBOL: the search is a loop with an explicit decision stack (`DECISIONS`) and two trails (fixed edges, modified path ends). The only trap: `MOVE 0` to a group item fills it with "0" characters, not binary zeros (the cost table was wrong); `INITIALIZE` fixes that.

**The assembly** does the same with static arrays in `.bss` (≈ 7 MiB reserved, only touched pages count in RSS), an in-memory queue and two trails, a 5-field-per-level decision stack, and raw system calls (`open`, `read`, `write`, `exit`).

### Wrong tool, right answer

Two solutions without a "normal" programming language, checked on the input, the three examples, `tests/mini.txt` and 100 random boards:

1. **Pure SQL in SQLite, part 1** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). The whole state fits in **one blob** of 38,921 bytes (one byte per edge: `?`, `0` or `1`). A **recursive CTE** `sweep(k, st, prev)` makes one row per **sweep**: a correlated subquery recomputes all 2N edges at once (for each unknown edge, 16 `substr` calls count the set and possible edges of its two tiles) and `group_concat(… ORDER BY e)` glues the new blob back together. It stops at the fixed point: **23 sweeps**, then one last query adds up the costs. **3.27 s**, by far the slowest, but exact.
2. **awk, both parts** ([`wrong-tool/parlor.awk`](wrong-tool/parlor.awk)): the same algorithm as the ports, backtracking included, with associative arrays. The answers (~9·10⁹) stay below 2⁵³: exact in doubles. **301 ms**.

### Visualization

![Preview: at the top, the statement's example after part 1 (intact traces in white, deduced in blue) and after part 2 (completed in gold); at the bottom, the real board after part 1, then the complete loop coloured with a gradient along its path](viz/jour09-apercu.png)

Full animation: [`viz/jour09.gif`](viz/jour09.gif) (33 frames, 26 s). First the statement's 6 × 6 example, sweep by sweep: deduced traces light up in blue until the statement's figure (290,521), then the anti-loop rule completes the loop in gold (662,985). Then the real board, 3 pixels per tile: part 1's 23 sweeps, then part 2 in the actual order in which `best.py` fixes the 2,345 remaining edges, and finally the loop travelled in colour from end to end until it closes. The script [`viz/make_viz.py`](viz/make_viz.py) redoes everything with `best.py` and checks the example's and the input's answers.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 8, 23:59:12 | Wait for midnight started; clock synced with the server (offset −11 ms, then +34 ms at 23:59:38) |
| 00:00:00.1 | Puzzle released; statement (T+0.11 s) and input (T+0.15 s) received, **displayed at 00:00:00.116**; automatic extraction at **low confidence** (expected: 1,853,455, the large example's answer) → **A/B race fallback** |
| 00:00:34.7 | Part 1: A (shape domains) and B (edges) written and launched (`go`, 37 lines each), **agent turn ≈ 34.6 s** (full statement re-read: the trimmed statement hid the deduction rules); python3 and pypy3 in parallel |
| 00:00:34.88 | A and B get 290,521 on the example, the assertion expects 1,853,455: **both rejected, nothing submitted** |
| 00:00:40.6 | EXPECT[1] fixed to 290,521, relaunch |
| 00:00:40.89 | A done in 0.25 s (**python3 won, 229 ms**); B in 0.48 s (python3, 456 ms); **they agree** |
| **00:00:41.27** | **★1 submitted (7976009703), accepted on the first try**, **41.3 s after midnight** |
| 00:00:41.29 | Part 2 statement loaded 29 ms after the verdict; same example-pairing mistake |
| 00:01:19.0 | Part 2: EXPECT[2] fixed to 662,985; A (z3, 53 lines) and B (scipy milp, 51 lines) launched, python3 only (z3 and scipy missing from pypy3) |
| 00:01:19.26 | **B out of the race**: `ModuleNotFoundError: No module named 'scipy'` |
| 00:01:23.84 | A done in 4.76 s: only valid solver, **submitted alone** after the grace period |
| **00:01:23.97** | **★2 submitted (8752893467), accepted on the first try**, **1 min 24.0 s after midnight** |
| 00:02 to 00:30 | Phase B: critical review, `best.py`, scipy installed and `solve_b.py` repaired, 7 ports, SQL and awk, cross-checks and fuzzing, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two right answers. The night's only false note came from the example extractor, and the guardrail stopped it before any submission.

### Reproduce

```sh
./verify.sh                       # every solution, on the input, the examples and tests/mini.txt (52 checks)
python3 tests/check_cross.py      # uniqueness; best.py vs z3 and milp on 40 random boards
tests/fuzz.sh 100                 # random boards: 7 ports, awk and SQL against best.py
python3 bench/bench.py            # full benchmark (wall, CPU, RSS, compute only; ≈ 3 min)
python3 viz/make_viz.py           # regenerates the GIF and the preview
ports/asm/run.sh input.txt        # one language at a time (each folder has its run.sh)
```

`example.txt`, `example2.txt` and `example3.txt` (the statement's three example boards), not published, hold the examples. `solve_b.py` part 2 needs `scipy` (`pip install --user scipy`), `solve_a.py` part 2 needs `z3-solver`.
