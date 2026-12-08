# Jour 7 / Day 7 — *Lava Flows* (les coulées de lave)

![Claudia aux coulées de lave / Claudia at the Lava Flows](viz/claudia-jour07.png)

*🚂 Arrêt 7 du voyage de l'Avent de Claudia — « Lava Flows » · Stop 7 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 14 s, ★2 à 0 h 00 min 56 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) : **mode solo avec garde-fous** pour la partie 1, **repli en course A/B** pour la partie 2 ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train s'arrête au pied d'un volcan. Un tonneau d'*incertitude quantique* est enterré là, sous la cendre… et le lutin chargé de la pelle a oublié la pelle. Heureusement, il y a une pelle de secours, et le lutin garde collées dans son chapeau des **instructions pour la trouver** (notre input). Elles décrivent des **lieux en 2D**, chacun nommé par des majuscules, de trois façons :

- `A is at 10606,13707` : A est à ces coordonnées ;
- `B is +17,-161 from A` : B est à +17, −161 de A ;
- `D is between E and B` : D est **exactement au milieu** de E et B.

Notre input : 795 lignes, **893 noms**. Beaucoup ne sont jamais définis (295), d'autres le sont deux ou trois fois (183), et la plupart des instructions parlent d'autre chose que de la pelle. Non publié, comme le demande Advent of Code.

- **Partie 1.** Où est la pelle, `SHOVEL` ? **16535,17531**.
- **Partie 2.** Le tonneau est enterré sous un grand `X`. Où est `X` ? **13630,11827**. Le piège : X n'est **jamais défini**. Il n'apparaît qu'une fois, dans `FRJKTS is -112,-25 from X`.

L'exemple de l'énoncé (8 lignes, pelle en 10185,13797) passe pour toutes nos solutions ; il ne parle pas de X.

### L'approche gagnante

**Voir tout le fichier comme un système d'équations linéaires**, le même pour x et pour y :

- « at » : N − origine = (a, b) ; « from » : N − S = (dx, dy) ; « between » : **2N − A − B = 0** (écrit ainsi, un milieu n'introduit aucune fraction) ;
- un nom défini trois fois donne simplement trois équations : aucune n'écrase les autres.

`best.py` le résout en deux temps. D'abord, toutes les équations à deux termes (« at » et « from ») sont des **différences** : un **union-find pondéré** les absorbe, et chaque lieu devient « racine de sa classe + un décalage entier » (893 noms → 440 classes ; deux définitions incompatibles lèveraient une erreur). Restent les 341 « between », réécrites sur les racines : une **élimination de Gauss–Jordan exacte** (fractions Python) avec deux seconds membres, x et y. Le système a 439 inconnues pour un rang de 341 : **98 degrés de liberté**, donc beaucoup de lieux restent indéterminés. Un lieu n'est donné que si sa ligne réduite ne dépend d'aucune variable libre ; 612 lieux sur 893 le sont, dont la pelle et le X. Et X, finalement, c'est `JCKFKF` : FRJKTS est aussi `-112,-25 from JCKFKF`.

| Candidate (Python) | Idée | Temps (min de 7, processus déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | Union-find pondéré pour « at » / « from », puis Gauss–Jordan exact sur les 341 « between » ; les deux parties d'un coup | **11,7 ms** en tout |
| `solve_a.py` (★1 soumise, mode solo) | P1 : évaluation récursive de SHOVEL. P2 (cette nuit) : **propagation** « une seule inconnue par équation » → échec. P2 corrigée après coup : propagation, puis moindres carrés numpy + contrôle SVD que X est déterminé | P1 0,49 ms, P2 179 ms |
| `solve_b.py` (★2 soumise, repli A/B) | Gauss–Jordan exact en fractions sur les 893 noms, sans réduction préalable | P1 46 ms, P2 46 ms |

**Pourquoi c'est elle qui gagne :** cette nuit, c'est `solve_b.py` qui a donné l'étoile 2, et c'est la bonne idée : il faut une élimination. `best.py` garde l'élimination exacte mais la fait sur un système 2 fois plus petit (les « from » et les « at » sont réglés avant par l'union-find) : 4 fois plus rapide que solve_b, et les deux parties sortent de la même résolution. Elle vérifie aussi ce que les autres supposent : que les définitions répétées sont cohérentes, que les réponses sont entières et que le lieu demandé est vraiment déterminé.

**L'approche perdante : la propagation.** C'est l'idée naturelle (celle de l'exemple de l'énoncé) : tant qu'une équation n'a plus qu'une inconnue, on la calcule. Elle trouve la pelle (la 16ᵉ vague de 17), mais s'arrête avec 316 lieux connus sur 612 : toutes les équations restantes ont au moins deux inconnues. X est dans ce cas (`FRJKTS − X = (−112,−25)`, et FRJKTS n'est lui-même fixé que par une combinaison de plusieurs milieux). Cette nuit, `solve_a.py` est donc sorti de la course sur un **KeyError 'X'** en 0,04 s, et `solve_b.py` a gagné seul. Après coup, `solve_a.py` est corrigé avec une méthode indépendante de B (moindres carrés en flottants + SVD, puis arrondi contrôlé) : elle redonne 13630,11827. Leçon : « deux inconnues dans chaque équation » n'est pas « indéterminé ».

**Les vérifications de la révision critique** (détail dans [`notes.md`](notes.md)) : les 183 noms définis plusieurs fois sont cohérents ; les deux réponses sont entières ; X et SHOVEL ne dépendent d'aucune des 98 variables libres ; `solve_a.py` partie 1 prend la *dernière* définition de chaque nom, ce qui n'est juste que parce que tout est cohérent. **Prouvé comment :** un générateur ([`tests/gen.py`](tests/gen.py)) tire des lieux au hasard et écrit des instructions du même genre (noms répétés, noms jamais définis, X seulement cité) ; [`tests/fuzz.sh`](tests/fuzz.sh) compare `best.py`, le juge `solve_b.py` et la vérité sur 120 fichiers pour les 7 ports (X déterminé dans 24) et 60 pour SQL et awk : aucun écart. Plus [`tests/mini.txt`](tests/mini.txt), un petit cas fait maison où la propagation bloque (X fixé seulement par deux milieux de la même paire inconnue).

### Phase B : le même algorithme dans 7 langages

Tous les ports font comme `best.py` (voir [`ports/README.md`](ports/README.md)) : union-find pondéré, puis Gauss–Jordan sur les « between ». Pour rester exacts sans fractions, ils calculent **modulo un nombre premier p = 999 999 937** : tout tient dans des entiers 64 bits (produits < 10¹⁸, même en COBOL), et comme la vraie réponse est un entier bien plus petit que p/2, le résultat modulo p *est* la réponse. Chacun redonne **exactement 16535,17531 et 13630,11827** sur l'input, 10185,13797 et `?` sur l'exemple (pas de X), et 15,25 / 23,25 sur `tests/mini.txt`. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **1,90 ms** | **1,73 ms** | **1 408 KiB** | — | 10 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 2,09 ms | 1,91 ms | 2 836 KiB | **466 µs** | 153 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 2,31 ms | 2,11 ms | 3 416 KiB | 649 µs | 614 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 3,40 ms | 3,50 ms | 3 660 KiB | 955 µs | 2 532 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 17,34 ms | 17,11 ms | 13 732 KiB | — | 267 ms |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 30,44 ms | 30,27 ms | 12 480 KiB | 10 035 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 38,91 ms | 48,78 ms | 56 340 KiB | 7 041 µs | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 53,17 ms | 90,38 ms | 49 968 KiB | 964 µs | 450 ms (`javac`) |
| awk (mawk 1.3.4) | [`wrong-tool/gauss.awk`](wrong-tool/gauss.awk) | 278 ms | 278 ms | 16 128 KiB | — | — |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 5 579 ms | 5 578 ms | 52 384 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la septième fois**, avec 1,90 ms du lancement à la sortie et 1 408 KiB de mémoire max (sans libc, tableaux statiques ; la RSS monte par rapport aux jours précédents parce que la matrice 341 × 441 touche 1,2 Mo). Mais honnêtement, **son avance sur le C est dans le bruit** : 1,90 ms contre 2,09 ms en médiane, avec des plages qui se recouvrent (1,51–2,92 contre 1,66–2,96 ms). **Java est 8ᵉ sur 10 au processus complet** (53 ms, 50 Mo ; 90 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs), derrière Node et Python. Une fois réchauffé (1 000 itérations), **son calcul seul (964 µs) est 4ᵉ sur 6, à égalité avec Go (955 µs)**, à deux fois le C (466 µs) et derrière Rust (649 µs), mais 7 fois plus rapide que Node (7 041 µs) et 10 fois plus que Python (10 035 µs). Le COBOL ne fait que 8 fois le temps du C : beaucoup d'arithmétique, mais très peu de calcul réel.

**Où passe le temps.** L'élimination est extrêmement creuse : sur l'input, il n'y a que **6 760 mises à jour de coefficients** en tout (compté dans une copie instrumentée du port C). Le temps des ports va donc surtout à la mise à zéro et au balayage de la matrice dense (341 × 441 entiers de 64 bits, 1,2 Mo, refaite à chaque appel) et au découpage du texte, pas à l'arithmétique modulaire. Au processus complet, le calcul (≈ 0,5 ms en C) pèse peu à côté du démarrage : la JVM, Node, l'interpréteur Python ou SQLite. Node paie en plus ses multiplications coupées en deux (`mul()`, pour rester sous 2⁵³) et Python ses fractions exactes.

**Comment on a mesuré.** Sur l'input réel (22 018 octets, 795 lignes). Chaque langage a roulé **70 fois** (7 rondes × 10), SQL **7 fois** (1 par ronde, 5,6 s chacune), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,41 au départ et 1,27 à la fin, le 7 décembre vers 0 h 21 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais le découpage des lignes, l'union-find, la matrice, l'élimination et les deux réponses sont refaits à chaque fois. 1 000 itérations réchauffent (important pour le JIT), puis on prend la médiane de 1 000 autres (Python : 50 puis 200). Chaque itération doit redonner la même réponse. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Une seule machine, un seul jeu de flags (pas de réglages JVM, pas de Graal Native Image). Les ports ne sont pas identiques au détail près : C et l'assembleur ont une table de hachage maison et des tableaux statiques, Rust, Go, Java et JavaScript une `HashMap` et des tableaux alloués à chaque appel ; `best.py` est en fractions exactes et creuses, les ports en modulaire dense. Les écarts de moins de 20 % entre voisins du tableau (asm et C, Go et Java en calcul seul) ne sont pas significatifs.

**Le COBOL** découpe chaque ligne avec `UNSTRING … DELIMITED BY ALL SPACE` en six mots, lit les nombres signés avec `FUNCTION NUMVAL`, et code chaque nom en base 27 (`FUNCTION ORD`) pour une table de hachage `OCCURS 16384`. La matrice est une table `MROW OCCURS 1024` × `MV OCCURS 1026` en `PIC S9(18) COMP-5`, et chaque réduction modulo p passe par `DIVIDE … GIVING … REMAINDER`. **Les pièges du jour :** `COL`, `CF` et `BY` sont des mots réservés de GnuCOBOL (renommés `KOL`, `KF`, `BBY`) ; et le premier choix de p (2³¹ − 1) donnait des produits à 19 chiffres, trop grands pour `S9(18)`, d'où p = 999 999 937 < 10⁹ dans tous les ports.

### Mauvais outil, bonne réponse

Deux solutions sans langage de programmation « normal », vérifiées sur l'input, l'exemple, `tests/mini.txt` et 60 fichiers aléatoires :

1. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Les lignes sont découpées avec `substr` / `instr`. Une **CTE récursive** (en `UNION`, donc sans doublons : un cycle cohérent ne crée rien de neuf) parcourt les arêtes « at » / « from » dans les deux sens et donne, pour chaque lieu, sa classe et son décalage (racine = le plus petit nom atteint ; `'@'` < `'A'`, donc l'origine gagne). Les « between » deviennent une matrice creuse `m(e, v, c)`. Puis l'élimination de Gauss–Jordan… **par un trigger récursif** : SQLite interdit les CTE dans un trigger, et une CTE récursive ne voit qu'une ligne à la fois, mais un trigger `AFTER INSERT ON tic` peut choisir un pivot, éliminer sa variable de toutes les autres lignes (sans division : ligne ← c_p·ligne − c_i·ligne_p, modulo p), puis s'insérer une nouvelle ligne dans `tic` pour se relancer. 341 appels imbriqués. Le seul inverse modulaire, à la fin, est une puissance p − 2 par une CTE récursive. **5,6 s**. *Le piège :* sans division, la ligne pivot est remultipliée par les pivots suivants ; il faut relire son coefficient **actuel** à la fin, pas celui du moment où elle a été choisie (la première version donnait 89357002,439099924).
2. **awk** ([`wrong-tool/gauss.awk`](wrong-tool/gauss.awk)) : le même union-find et le même Gauss–Jordan, avec des tableaux associatifs. awk ne connaît que les doubles : on calcule modulo **94 906 249**, le plus grand premier tel que P² + 2P < 2⁵³, pour que chaque `a·b + c` reste un entier exact. Un deuxième premier, au passage, qui confirme les ports. **278 ms**.

### Visualisation

![Aperçu : les 612 lieux déterminés ; en or la chaîne de dérivation de la pelle (en haut à droite), en bleu les lieux trouvés par propagation, en orange ceux trouvés par l'élimination de Gauss, et le X rouge au pied du volcan](viz/jour07-apercu.png)

Animation complète : [`viz/jour07.gif`](viz/jour07.gif) (39 images, 22 s). D'abord le plan vide. Puis les 122 lieux « at » se posent (vague 0), et la propagation avance vague après vague : 68, 41, 30… lieux, jusqu'à un seul par vague. La 16ᵉ vague pose la pelle : sa chaîne de dérivation s'allume en or (partie 1). Puis plus rien : 316 lieux, X toujours inconnu, c'est le `KeyError 'X'` de la nuit. Enfin l'élimination de Gauss fait tomber les 296 autres lieux déterminés, du plus loin au plus près de X, et le X apparaît au pied du volcan (partie 2). Le script [`viz/make_viz.py`](viz/make_viz.py) refait la propagation et l'élimination avec `best.py` et vérifie qu'elles s'accordent et retrouvent les deux réponses.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 6 déc., 23 h 51 min 23 s | Attente de minuit lancée ; horloge synchronisée avec le serveur (écart −23 ms, puis +13 ms à 23 h 59 min 38 s) |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé (T+0,4 s) et input (T+0,6 s) reçus ; exemple extrait automatiquement de l'énoncé (attendu : 10185,13797) |
| 0 h 00 min 14,3 s | Partie 1 : **mode solo**, solveur A seul (évaluation récursive de SHOVEL), fini en 0,03 s ; garde-fous OK (exemple vérifié, réponse plausible, extraction fiable) |
| **0 h 00 min 14,5 s** | **★1 soumise (16535,17531), acceptée du premier coup**, **14 s après minuit** |
| 0 h 00 min 14,5 s | Énoncé de la partie 2 chargé 27 ms après le verdict ; il ne donne aucun exemple |
| 0 h 00 min 56,6 s | Partie 2 : **repli en course A/B**, solveurs A et B lancés ensemble |
| 0 h 00 min 56,6 s | A hors course après 0,04 s : `KeyError 'X'` (la propagation bloque) ; B (Gauss exact) fini en 0,07 s, seul valide |
| **0 h 00 min 56,7 s** | **★2 soumise (13630,11827), acceptée du premier coup**, **56 s après minuit** |
| 0 h 01 à 0 h 25 | Phase B : correction de `solve_a.py`, révision critique, `best.py`, 7 ports, SQL et awk, fuzz, banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses. La course A/B a fait son travail : le solveur A a planté proprement (pas de mauvaise réponse soumise) et B a pris le relais.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input, l'exemple et tests/mini.txt (32 vérifications)
tests/fuzz.sh 120 /tmp/aoc07_c   # fichiers aléatoires : best.py, le juge et les commandes données
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 3 min, dont SQL 40 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (les 8 lignes de l'exemple de l'énoncé), non publié, contient l'exemple.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:14, ★2 at 00:00:56 (Toronto time). No rejected answer.
> Solved, checked and submitted on its own by an AI agent (Grok Bot): **solo mode with guardrails** for part 1, **A/B race fallback** for part 2; see the [repository README](../README.md).

### The puzzle, in a nutshell

The train stops at the foot of a volcano. A barrel of *quantum uncertainty* is buried there under the ash… and the elf in charge of the shovel forgot the shovel. Luckily there's an emergency backup shovel, and the elf keeps **instructions to find it** taped inside his hat (our input). They describe **2D locations**, each named with capital letters, in three ways:

- `A is at 10606,13707`: A is at those coordinates;
- `B is +17,-161 from A`: B is +17, −161 away from A;
- `D is between E and B`: D is **exactly halfway** between E and B.

Our input: 795 lines, **893 names**. Many are never defined (295), others are defined two or three times (183), and most instructions are about things other than the shovel. Not published, as Advent of Code requests.

- **Part 1.** Where is the `SHOVEL`? **16535,17531**.
- **Part 2.** The barrel is buried under a giant `X`. Where is `X`? **13630,11827**. The catch: X is **never defined**. It shows up only once, in `FRJKTS is -112,-25 from X`.

The puzzle's example (8 lines, shovel at 10185,13797) passes for all our solutions; it says nothing about X.

### The winning approach

**Treat the whole file as a system of linear equations**, the same one for x and for y:

- "at": N − origin = (a, b); "from": N − S = (dx, dy); "between": **2N − A − B = 0** (written that way, a midpoint introduces no fraction);
- a name defined three times simply gives three equations: none overwrites the others.

`best.py` solves it in two steps. First, every two-term equation ("at" and "from") is a **difference**: a **weighted union-find** absorbs them all, and each location becomes "root of its class + an integer offset" (893 names → 440 classes; two incompatible definitions would raise an error). What's left are the 341 "between" lines, rewritten on the roots: an **exact Gauss–Jordan elimination** (Python fractions) with two right-hand sides, x and y. The system has 439 unknowns and rank 341: **98 degrees of freedom**, so many locations stay undetermined. A location is reported only if its reduced row depends on no free variable; 612 of the 893 are, including the shovel and the X. And X turns out to be `JCKFKF`: FRJKTS is also `-112,-25 from JCKFKF`.

| Candidate (Python) | Idea | Time (min of 7, process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | Weighted union-find for "at" / "from", then exact Gauss–Jordan on the 341 "between" lines; both parts at once | **11.7 ms** total |
| `solve_a.py` (★1 submitted, solo mode) | P1: recursive evaluation of SHOVEL. P2 (tonight): **propagation**, "one unknown per equation" → failed. P2 fixed afterwards: propagation, then numpy least squares + an SVD check that X is determined | P1 0.49 ms, P2 179 ms |
| `solve_b.py` (★2 submitted, A/B fallback) | Exact Gauss–Jordan in fractions over all 893 names, with no prior reduction | P1 46 ms, P2 46 ms |

**Why it wins:** tonight `solve_b.py` won star 2, and it had the right idea: you need an elimination. `best.py` keeps the exact elimination but runs it on a system half the size (the "from" and "at" lines are handled beforehand by the union-find): 4 times faster than solve_b, and both parts come out of the same solve. It also checks what the others assume: that repeated definitions agree, that the answers are integers, and that the requested location really is determined.

**The losing approach: propagation.** It's the natural idea (the one the puzzle's example walks through): as long as an equation has a single unknown left, compute it. It finds the shovel (wave 16 of 17), but stops with 316 of the 612 determined locations: every remaining equation has at least two unknowns. X is one of them (`FRJKTS − X = (−112,−25)`, and FRJKTS itself is only pinned down by a combination of several midpoints). So tonight `solve_a.py` dropped out of the race with a **KeyError 'X'** after 0.04 s, and `solve_b.py` won alone. Afterwards, `solve_a.py` was fixed with a method independent of B (floating-point least squares + SVD, then a checked rounding): it gives 13630,11827 again. Lesson: "two unknowns in every equation" doesn't mean "undetermined".

**Critical review checks** (details in [`notes.md`](notes.md), in French): the 183 names defined several times are consistent; both answers are integers; X and SHOVEL depend on none of the 98 free variables; `solve_a.py` part 1 uses the *last* definition of each name, which is only right because everything is consistent. **How it was proven:** a generator ([`tests/gen.py`](tests/gen.py)) draws random locations and writes instructions of the same kind (repeated names, never-defined names, X only referenced); [`tests/fuzz.sh`](tests/fuzz.sh) compares `best.py`, the `solve_b.py` judge and the ground truth on 120 files for the 7 ports (X determined in 24) and 60 for SQL and awk: no discrepancy. Plus [`tests/mini.txt`](tests/mini.txt), a small home-made case where propagation gets stuck (X fixed only by two midpoints of the same unknown pair).

### Phase B: the same algorithm in 7 languages

All ports do what `best.py` does (see [`ports/README.md`](ports/README.md), in French): weighted union-find, then Gauss–Jordan on the "between" lines. To stay exact without fractions, they compute **modulo a prime p = 999,999,937**: everything fits in 64-bit integers (products < 10¹⁸, even in COBOL), and since the true answer is an integer far smaller than p/2, the result modulo p *is* the answer. Each one gives **exactly 16535,17531 and 13630,11827** on the input, 10185,13797 and `?` on the example (no X), and 15,25 / 23,25 on `tests/mini.txt`. No port was dropped.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **1.90 ms** | **1.73 ms** | **1,408 KiB** | — | 10 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 2.09 ms | 1.91 ms | 2,836 KiB | **466 µs** | 153 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 2.31 ms | 2.11 ms | 3,416 KiB | 649 µs | 614 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 3.40 ms | 3.50 ms | 3,660 KiB | 955 µs | 2,532 ms (empty cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 17.34 ms | 17.11 ms | 13,732 KiB | — | 267 ms |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 30.44 ms | 30.27 ms | 12,480 KiB | 10,035 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 38.91 ms | 48.78 ms | 56,340 KiB | 7,041 µs | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 53.17 ms | 90.38 ms | 49,968 KiB | 964 µs | 450 ms (`javac`) |
| awk (mawk 1.3.4) | [`wrong-tool/gauss.awk`](wrong-tool/gauss.awk) | 278 ms | 278 ms | 16,128 KiB | — | — |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 5,579 ms | 5,578 ms | 52,384 KiB | — | — |

![Median full-process wall time vs max memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the seventh time**, with 1.90 ms from launch to exit and 1,408 KiB of max memory (no libc, static arrays; RSS is up from previous days because the 341 × 441 matrix touches 1.2 MB). But honestly, **its lead over C is within the noise**: 1.90 ms vs 2.09 ms median, with overlapping ranges (1.51–2.92 vs 1.66–2.96 ms). **Java is 8th of 10 as a full process** (53 ms, 50 MB; 90 ms of CPU because the JIT and the garbage collector run on other cores), behind Node and Python. Once warmed up (1,000 iterations), **its compute-only time (964 µs) is 4th of 6, tied with Go (955 µs)**, twice C (466 µs) and behind Rust (649 µs), but 7 times faster than Node (7,041 µs) and 10 times faster than Python (10,035 µs). COBOL is only 8 times C's time: lots of arithmetic statements, but very little actual computation.

**Where the time goes.** The elimination is extremely sparse: on the input there are only **6,760 coefficient updates** in total (counted in an instrumented copy of the C port). So the ports spend their time mostly zeroing and scanning the dense matrix (341 × 441 64-bit integers, 1.2 MB, rebuilt on every call) and splitting the text, not on modular arithmetic. As a full process, the computation (≈ 0.5 ms in C) weighs little next to start-up: the JVM, Node, the Python interpreter or SQLite. Node also pays for its split multiplications (`mul()`, to stay under 2⁵³) and Python for its exact fractions.

**How it was measured.** On the real input (22,018 bytes, 795 lines). Each language ran **70 times** (7 rounds × 10), SQL **7 times** (1 per round, 5.6 s each), alternating languages each round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`: they are the target process's numbers, not the Python harness's. Builds were timed separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.41 at the start and 1.27 at the end, on December 7 around 00:21 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but line splitting, the union-find, the matrix, the elimination and both answers are redone each time. 1,000 iterations warm up (important for JITs), then the median of 1,000 more is taken (Python: 50 then 200). Every iteration must give the same answer. No equivalent measurement in assembly (high-resolution clock without libc) or COBOL.

**Limits, honestly.** One machine, one set of flags (no JVM tuning, no Graal Native Image). The ports are not identical in every detail: C and assembly use a home-made hash table and static arrays, Rust, Go, Java and JavaScript a `HashMap` and arrays allocated on every call; `best.py` uses exact sparse fractions, the ports dense modular arithmetic. Gaps under 20% between neighbours in the table (assembly and C, Go and Java compute-only) are not significant.

**The COBOL** splits each line into six words with `UNSTRING … DELIMITED BY ALL SPACE`, reads signed numbers with `FUNCTION NUMVAL`, and encodes each name in base 27 (`FUNCTION ORD`) for an `OCCURS 16384` hash table. The matrix is an `MROW OCCURS 1024` × `MV OCCURS 1026` table of `PIC S9(18) COMP-5`, and every reduction modulo p goes through `DIVIDE … GIVING … REMAINDER`. **Today's traps:** `COL`, `CF` and `BY` are GnuCOBOL reserved words (renamed `KOL`, `KF`, `BBY`); and the first choice of p (2³¹ − 1) gave 19-digit products, too large for `S9(18)`, hence p = 999,999,937 < 10⁹ in every port.

### Wrong tool, right answer

Two solutions without a "normal" programming language, checked on the input, the example, `tests/mini.txt` and 60 random files:

1. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Lines are split with `substr` / `instr`. A **recursive CTE** (with `UNION`, so no duplicates: a consistent cycle adds nothing new) walks the "at" / "from" edges both ways and gives each location its class and offset (root = smallest name reached; `'@'` < `'A'`, so the origin wins). The "between" lines become a sparse matrix `m(e, v, c)`. Then the Gauss–Jordan elimination… **with a recursive trigger**: SQLite forbids CTEs inside triggers, and a recursive CTE only sees one row at a time, but an `AFTER INSERT ON tic` trigger can pick a pivot, eliminate its variable from every other row (division-free: row ← c_p·row − c_i·row_p, modulo p), then insert a new row into `tic` to fire itself again. 341 nested calls. The only modular inverse, at the end, is a power p − 2 computed by a recursive CTE. **5.6 s**. *The trap:* without division, the pivot row gets multiplied again by later pivots; its **current** coefficient must be read at the end, not the one it had when it was chosen (the first version printed 89357002,439099924).
2. **awk** ([`wrong-tool/gauss.awk`](wrong-tool/gauss.awk)): the same union-find and Gauss–Jordan with associative arrays. awk only has doubles, so it works modulo **94,906,249**, the largest prime with P² + 2P < 2⁵³, so that every `a·b + c` stays an exact integer. A second prime, incidentally, which confirms the ports. **278 ms**.

### Visualization

![Preview: the 612 determined locations; in gold the shovel's derivation chain (top right), in blue the locations found by propagation, in orange those found by Gaussian elimination, and the red X at the foot of the volcano](viz/jour07-apercu.png)

Full animation: [`viz/jour07.gif`](viz/jour07.gif) (39 frames, 22 s). First the empty map. Then the 122 "at" locations land (wave 0), and propagation moves on wave after wave: 68, 41, 30… locations, down to one per wave. Wave 16 places the shovel: its derivation chain lights up in gold (part 1). Then nothing more: 316 locations, X still unknown — that's tonight's `KeyError 'X'`. Finally, Gaussian elimination drops the other 296 determined locations, from farthest to closest to X, and the X appears at the foot of the volcano (part 2). The script [`viz/make_viz.py`](viz/make_viz.py) redoes the propagation and the elimination with `best.py` and checks that they agree and find both answers.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 6, 23:51:23 | Wait for midnight started; clock synced with the server (offset −23 ms, then +13 ms at 23:59:38) |
| 00:00:00 | Puzzle released; statement (T+0.4 s) and input (T+0.6 s) received; example extracted automatically from the statement (expected: 10185,13797) |
| 00:00:14.3 | Part 1: **solo mode**, solver A alone (recursive evaluation of SHOVEL), done in 0.03 s; guardrails OK (example checked, plausible answer, reliable extraction) |
| **00:00:14.5** | **★1 submitted (16535,17531), accepted on the first try**, **14 s after midnight** |
| 00:00:14.5 | Part 2 statement loaded 27 ms after the verdict; it gives no example |
| 00:00:56.6 | Part 2: **A/B race fallback**, solvers A and B started together |
| 00:00:56.6 | A out of the race after 0.04 s: `KeyError 'X'` (propagation gets stuck); B (exact Gauss) done in 0.07 s, the only valid one |
| **00:00:56.7** | **★2 submitted (13630,11827), accepted on the first try**, **56 s after midnight** |
| 00:01 to 00:25 | Phase B: fixing `solve_a.py`, critical review, `best.py`, 7 ports, SQL and awk, fuzzing, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two right answers. The A/B race did its job: solver A crashed cleanly (no wrong answer submitted) and B took over.

### Reproduce

```sh
./verify.sh                 # every solution, on the input, the example and tests/mini.txt (32 checks)
tests/fuzz.sh 120 /tmp/aoc07_c   # random files: best.py, the judge and the given commands
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 3 min, SQL 40 s of it)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
```

`example.txt` (the puzzle's 8 example lines), not published, holds the example.
