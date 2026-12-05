# Jour 4 / Day 4 — *Perilous Pier* (le quai périlleux)

![Claudia sur le quai périlleux / Claudia on the Perilous Pier](viz/claudia-jour04.png)

*🚂 Arrêt 4 du voyage de l'Avent de Claudia — « Perilous Pier » · Stop 4 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 15 s, ★2 à 0 h 00 min 28 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Le train s'arrête au port ultrasecret du pôle Nord, devant des conteneurs. Les lutins y cherchent une livraison de paraboles, mais la tempête a abîmé les **codes-barres** des conteneurs. Un code-barres est une suite de couleurs : rouge `r`, orange `o`, jaune `y`, vert `g`, bleu `b` et violet `v`. Une couleur illisible est notée `?`.

Il faut tout réimprimer. L'imprimante facture **par instruction** : on lui donne une courte liste de couleurs, et elle la **répète** jusqu'à la longueur voulue. Avec `rgb`, elle imprime `rgbrgbrgbr`. Les `?` peuvent recevoir n'importe quelle couleur. Le coût minimal d'un code-barres, c'est donc sa **plus petite période** p : en le repliant en rangées de largeur p, chaque colonne ne doit contenir qu'**une seule couleur connue**.

Notre input : **4 047 lignes** de 2 à 8 caractères, 20 000 caractères en tout, dont 66 % de `?`.

- **Partie 1.** Somme des coûts minimaux de toutes les lignes : **8064**.
- **Partie 2.** Surprise : les sauts de ligne étaient parasites, tout le document est **un seul** code-barres de 20 000 caractères. Sa plus petite période : **1640**.

L'énoncé donne un exemple par partie (16 et 16). Toutes nos solutions les passent, en plus du vrai input.

### L'approche gagnante

**Une seule fonction pour les deux parties.** `period(s)` essaie p = 1, 2, 3, … Pour chaque p, la colonne r du repli, c'est la tranche `s[r::p]` : Python la découpe en C, sans boucle. On enlève les `?` avec `replace`, et la colonne est cohérente si elle est vide ou si sa première couleur y revient partout (`count`). Dès qu'une colonne est incohérente, on passe au p suivant. p = n réussit toujours (une case par colonne). La partie 1 appelle `period` sur chaque ligne, la partie 2 sur les lignes recollées.

Ce n'est pas une recherche dichotomique, et ça ne peut pas l'être : si p marche, 2p marche aussi, mais p peut échouer et p + 1 réussir. Il faut essayer les p dans l'ordre. Heureusement, une mauvaise période tombe presque toujours **dès la colonne 0**.

| Candidate (Python) | Idée | Temps (min de 7, processus déjà lancé) |
|---|---|---|
| **`best.py`** ✅ (révisée) | P1 + P2 : tranches `s[r::p]` + `replace` / `count`, arrêt au premier conflit | P1 + P2 **4,9 ms** (P1 2,0 ms, P2 2,5 ms) |
| `sol_a.py` (soumise, partie 1) | P1 : ensemble des couleurs connues de chaque tranche | P1 4,1 ms |
| `sol_b.py` | P1 en force brute : on construit les instructions, on imprime, on compare | P1 10,6 ms |
| `sol2_a.py` (soumise, partie 2) | P2 : boucle Python sur chaque caractère, arrêt au premier conflit | P2 42,0 ms |
| `sol2_b.py` | P2 : différences « interdites » par corrélation FFT (numpy), puis plus petit p sans multiple interdit | P2 31,7 ms (sans l'import de numpy) |

**Pourquoi c'est elle qui gagne :** la partie 2 domine, et `best.py` la fait en 2,5 ms au lieu de 42 ms (**17 fois plus vite** que la soumise) avec exactement la même logique : seul le travail par caractère passe de l'interpréteur au C de Python (tranches, `replace`, `count`). La FFT (`sol2_b.py`) a la meilleure garantie théorique, O(30 · n log n) quel que soit l'input, alors que le test direct peut coûter O(n × réponse) dans le pire cas. Mais sur cet input, elle calcule 30 corrélations de 65 536 points pour rien, et elle demande numpy. Pour la partie 1 seule (lignes de 8 caractères au plus), tout se vaut, à quelques millisecondes près. La force brute et la FFT ont servi de **juges indépendants** avant la soumission.

**Prouvé comment :** l'équivalence « p instructions suffisent ⇔ chaque colonne n'a qu'une couleur connue » est démontrée dans [`notes.md`](notes.md) (on met la couleur de la colonne dans l'instruction r, n'importe laquelle si la colonne n'a que des `?`). Ensuite, **3 000 chaînes aléatoires** (1 à 60 caractères, 1 à 6 couleurs, densité de `?` variable, la moitié avec une période plantée) ont été comparées à une force brute qui construit et imprime le code-barres, dont 500 aussi contre la FFT. Enfin, **150 fichiers aléatoires** à plusieurs lignes ont été passés à tous les ports et aux trois « mauvais outils » : aucun écart. `best.py` refuse un caractère hors de `roygbv?`.

### Phase B : le même algorithme dans 7 langages

Tous les ports font la même chose que `best.py` : découper en lignes, recoller, puis pour chaque p, chaque colonne parcourue avec un pas de p, première couleur connue retenue et arrêt au premier conflit. Chacun redonne **exactement 8064 et 1640** sur l'input, et 16 / 29 et 31 / 16 sur les deux exemples. Aucun port retiré.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul | Compilation |
|---|---|---|---|---|---|---|
| 🥇 **Assembleur x86-64** (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0,61 ms** | **0,52 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 1,04 ms | 0,87 ms | 1 632 KiB | **252 µs** | 59 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 1,16 ms | 0,97 ms | 2 178 KiB | 255 µs | 296 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1,78 ms | 1,90 ms | 2 108 KiB | 301 µs | 2 371 ms (cache vide) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 3,65 ms | 3,43 ms | 5 172 KiB | — | 112 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 9,53 ms | 9,37 ms | 2 460 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 22,64 ms | 22,33 ms | 11 524 KiB | 4 621 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 25,53 ms | 30,20 ms | 52 288 KiB | 331 µs | — |
| regex (perl 5.40.1) | [`wrong-tool/period.pl`](wrong-tool/period.pl) | 27,14 ms | 27,00 ms | 5 910 KiB | — | — |
| Java (OpenJDK 25.0.5.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 27,52 ms | 38,08 ms | 43 558 KiB | 299 µs | 387 ms (`javac`) |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 47,53 ms | 47,97 ms | 4 932 KiB | — | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide et le plus économe : l'assembleur, pour la quatrième fois**, avec 0,61 ms du lancement à la sortie et 680 KiB de mémoire max. Ici, le calcul est petit (environ 0,25 ms en C), donc le classement reflète surtout le coût de démarrage : pas de libc, pas d'éditeur de liens dynamique, deux tampons statiques. **Java est 10ᵉ sur 11 au processus complet** (27,52 ms, 43 Mo ; 38 ms de CPU, car le JIT et le ramasse-miettes tournent sur d'autres cœurs) : seul SQL est plus lent. Mais une fois réchauffé, son calcul seul (299 µs) rejoint Go (301 µs), à 19 % du C (252 µs), devant Node (331 µs). Fait notable : le COBOL n'est que 3,5 fois plus lent que le C cette fois (contre 25 fois au jour 3), parce qu'il y a peu de calcul, et l'awk (9,5 ms) bat Python au processus complet, car l'interpréteur Python met à lui seul environ 18 ms à démarrer.

**Comment on a mesuré.** Sur l'input réel (4 047 lignes, 24 047 octets). Chaque langage a roulé **70 fois** (7 rondes × 10), en alternant les langages à chaque ronde pour que le bruit de la machine touche tout le monde pareil. Un réchauffement a précédé, et **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Le temps écoulé, le CPU (`ru_utime + ru_stime`) et la RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4` : ce sont les chiffres du processus cible, pas du harnais Python. La compilation a été mesurée à part (5 fois, Go avec un cache vide). Machine : 8 cœurs, charge 0,64 au départ et 1,44 à la fin, le 4 décembre vers 0 h 08 (heure de Toronto). Le script est [`bench/bench.py`](bench/bench.py) et les chiffres bruts sont dans [`bench/results.json`](bench/results.json).

**Calcul seul.** Pour C, Rust, Go, Python, JavaScript et Java, on a aussi chronométré le calcul *dans* le processus : le fichier est déjà en mémoire, mais le découpage en lignes et le recollage sont refaits à chaque fois. 200 itérations réchauffent (important pour le JIT), puis on prend la médiane de 500 autres (Python : 20 puis 100). Chaque itération doit redonner la même réponse, pour que le compilateur ne puisse pas supprimer le travail. Pas de mesure équivalente en assembleur (horloge haute résolution à exposer sans libc) ni en COBOL.

**Limites, honnêtement.** Le calcul est si court (250 à 330 µs chez les compilés et les JIT) que le classement au processus complet mesure surtout le **démarrage** : chargement de la JVM, de Node, de l'interpréteur Python ou de perl. Les écarts de calcul seul entre C, Rust, Go et Java (252 à 301 µs) sont petits et tiennent sans doute à la boucle intérieure (pas de p, tests de bornes) ; une seule machine, un seul jeu de flags (pas de Graal Native Image, pas de réglages JVM). Le test direct n'a pas de garantie : sur un input fabriqué pour que chaque mauvaise période n'échoue qu'à la fin, il coûterait O(n × réponse), et la FFT de `sol2_b.py` reprendrait l'avantage ; nous ne l'avons pas portée. Python fait le même algorithme que les ports, mais en déléguant le parcours des colonnes à des primitives C (tranches, `replace`, `count`) : ce n'est pas la même boucle. La charge de la machine est montée à 1,44 pendant la mesure (8 cœurs), d'où quelques maxima élevés ; les médianes restent stables.

**Le COBOL** de 1959 recolle les lignes dans un champ `PIC X(200000)`, lit chaque caractère avec une référence modifiée `TOUT(I:1)` et fait les trois boucles avec `PERFORM VARYING` et `PERFORM UNTIL`, sur des champs binaires `COMP-5`. Petite leçon d'histoire : sa première compilation a échoué, parce que `CH` et `OK` sont des **mots réservés** en COBOL ; les variables s'appellent maintenant `CAR` et `COHERENT`.

### Mauvais outil, bonne réponse

Trois solutions sans langage de programmation « normal », vérifiées sur l'input, les deux exemples et les 150 fichiers aléatoires :

1. **Une regex à rétro-référence** ([`wrong-tool/period.pl`](wrong-tool/period.pl)). La période p échoue s'il existe une couleur connue qui retrouve, un nombre entier de fois p plus loin, une **autre** couleur connue. C'est exactement ce que dit `(?=([^?]))(?:.{p})+(?!\1)[^?]` : on capture la couleur sans avancer (`(?=…)`), on saute k × p caractères, et on exige une couleur connue différente de la capture (`(?!\1)`). Perl ne fait que compter p = 1, 2, … et appliquer la regex. **27,14 ms**. Sa première version donnait 6864 / 11479 : elle capturait la couleur *en avançant* (`([^?])(?:.{p})+`), donc les sauts partaient de la case suivante, un décalage de 1. Les exemples l'ont attrapé tout de suite ; la capture en anticipation (`(?=…)`) l'a corrigé.
2. **SQL pur dans SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). Une CTE récursive découpe les lignes caractère par caractère ; une somme fenêtrée des longueurs donne la position globale de chaque couleur connue. La période p échoue s'il existe deux couleurs différentes à k × p de distance : auto-jointure `a ⋈ nombre k ⋈ b`, avec `b` cherché par sa clé primaire, sous un `NOT EXISTS`, pour p croissant. **47,53 ms**. SQLite refuse une colonne extérieure dans un `GROUP BY` corrélé (l'idée de départ : `GROUP BY position % p`), d'où la jointure. Et un détail a tout changé : écrit `a.g + k.p * p < N`, le plan parcourait les 20 000 valeurs de k pour chaque couleur (**11,9 s**) ; écrit `k.p <= (N − 1 − a.g) / p`, c'est un intervalle sur la clé primaire, et la requête tombe à 50 ms, **240 fois plus vite**.
3. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)) : 22 lignes, `substr` caractère par caractère, **9,53 ms**, plus rapide que Python, Node et Java au processus complet.

### Visualisation

![Aperçu : à gauche, le code-barres replié en rangées de 6, des colonnes en conflit marquées en magenta ; à droite, la bonne période, les colonnes en mosaïque, toutes cohérentes](viz/jour04-apercu.png)

Animation complète : [`viz/jour04.gif`](viz/jour04.gif) (0,6 Mo, 33 images). Le long code-barres est replié en rangées de largeur p, pour des p de plus en plus grands. Au-dessus de chaque colonne, une marque verte si elle est cohérente, magenta si elle est en conflit ; la première paire en conflit est entourée. Quand p devient grand, chaque colonne devient une case d'une mosaïque (sa couleur si elle est cohérente, magenta sinon). On voit le magenta se raréfier, jusqu'à la bonne période où toute la mosaïque est en couleur : ce sont les instructions de l'imprimante. La bande du bas montre toujours les p colonnes. Le script [`viz/make_viz.py`](viz/make_viz.py) recalcule les colonnes avec numpy, vérifie qu'aucune période montrée avant la réponse n'est cohérente, et compare avec `best.py`.

*Choix de publication :* seules les premières rangées du repli sont dessinées pour les petites périodes, au plus 1 056 caractères sur 20 000 (5 %), toujours les mêmes du début. La mosaïque finale, ce sont les instructions (la solution), pas l'input avec ses `?`.

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 3 déc., 23 h 55 min 46 s | Préparation : gabarit et script de soumission prêts, cookie et GitHub vérifiés |
| 0 h 00 min 00 s | Sortie de l'énigme ; énoncé et input téléchargés dans la même seconde |
| 0 h 00 min 14 s | Partie 1 : deux versions indépendantes concordent (classes de résidus et force brute) |
| **0 h 00 min 15 s** | **★1 soumise, acceptée du premier coup** |
| 0 h 00 min 28 s | Partie 2 : deux versions concordent (test direct et FFT) |
| **0 h 00 min 28 s** | **★2 soumise, acceptée du premier coup** |
| 0 h 00 min 46 s | Jour 3 publié sur GitHub (un jour de décalage) |
| 0 h 02 min 10 s à 0 h 11 min 35 s | Phase B : révision critique, `best.py`, 7 ports, 3 solutions « mauvais outil », banc d'essai, animation, ce compte rendu |

**Réponses fausses : aucune.** Une soumission par partie, deux bonnes réponses.

### Reproduire

```sh
./verify.sh                 # toutes les solutions, sur l'input et les 2 exemples (39 vérifications)
python3 bench/bench.py      # banc d'essai complet (écoulé, CPU, RSS, calcul seul ; ≈ 1 min 30 s)
python3 viz/make_viz.py     # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt  # un langage à la fois (chaque dossier a son run.sh)
```

`example.txt` (la liste de la partie 1) et `example-p2.txt` (le document de la partie 2), non publiés, contiennent les exemples de l'énoncé.

---

<a id="english"></a>

## English

> **2 stars out of 2, first try.** ★1 at 00:00:15, ★2 at 00:00:28 (Toronto time). No rejected answer.
> Solved, checked and submitted on its own by an AI agent (Grok Bot); see the [repository README](../README.md).

### The puzzle, in a nutshell

The train stops at the top-secret North Pole port, in front of shipping containers. The elves are looking for a shipment of parabolas, but the weather has damaged the containers' **barcodes**. A barcode is a sequence of colours: red `r`, orange `o`, yellow `y`, green `g`, blue `b` and violet `v`. An unreadable colour is written `?`.

Everything must be reprinted. The printer charges **per instruction**: you give it a short list of colours and it **repeats** it up to the desired length. With `rgb`, it prints `rgbrgbrgbr`. The `?` can be given any colour. So the minimum cost of a barcode is its **smallest period** p: folded into rows of width p, each column must hold **only one known colour**.

Our input: **4,047 lines** of 2 to 8 characters, 20,000 characters in all, 66% of them `?`.

- **Part 1.** Sum of the minimum costs of all lines: **8064**.
- **Part 2.** Surprise: the line breaks were spurious, the whole document is **one** 20,000-character barcode. Its smallest period: **1640**.

The puzzle gives one example per part (16 and 16). All our solutions pass them, on top of the real input.

### The winning approach

**One function for both parts.** `period(s)` tries p = 1, 2, 3, … For each p, column r of the fold is the slice `s[r::p]`: Python cuts it in C, with no loop. The `?` are removed with `replace`, and the column is consistent if it is empty or if its first colour appears everywhere (`count`). As soon as one column is inconsistent, we move on to the next p. p = n always works (one cell per column). Part 1 calls `period` on each line, part 2 on the joined lines.

This isn't a binary search, and it can't be: if p works, 2p works too, but p can fail while p + 1 succeeds. The periods have to be tried in order. Luckily, a wrong period almost always fails **in column 0**.

| Candidate (Python) | Idea | Time (min of 7, process already running) |
|---|---|---|
| **`best.py`** ✅ (revised) | P1 + P2: slices `s[r::p]` + `replace` / `count`, stop at the first conflict | P1 + P2 **4.9 ms** (P1 2.0 ms, P2 2.5 ms) |
| `sol_a.py` (submitted, part 1) | P1: set of known colours in each slice | P1 4.1 ms |
| `sol_b.py` | P1 brute force: build the instructions, print, compare | P1 10.6 ms |
| `sol2_a.py` (submitted, part 2) | P2: Python loop over every character, stop at the first conflict | P2 42.0 ms |
| `sol2_b.py` | P2: "forbidden" offsets through FFT correlation (numpy), then smallest p with no forbidden multiple | P2 31.7 ms (numpy import excluded) |

**Why it wins:** part 2 dominates, and `best.py` does it in 2.5 ms instead of 42 ms (**17 times faster** than the submitted version) with exactly the same logic: only the per-character work moves from the interpreter to Python's C internals (slicing, `replace`, `count`). The FFT (`sol2_b.py`) has the best theoretical guarantee, O(30 · n log n) whatever the input, while the direct test can cost O(n × answer) in the worst case. But on this input it computes 30 correlations of 65,536 points for nothing, and it needs numpy. For part 1 alone (lines of at most 8 characters), everything is within a few milliseconds. Brute force and the FFT served as **independent judges** before submission.

**Proven how:** the equivalence "p instructions are enough ⇔ each column has only one known colour" is shown in [`notes.md`](notes.md) (put the column's colour in instruction r, any colour if the column only has `?`). Then **3,000 random strings** (1 to 60 characters, 1 to 6 colours, varying `?` density, half of them with a planted period) were compared with a brute force that builds and prints the barcode, 500 of them also against the FFT. Finally, **150 random multi-line files** went through every port and the three "wrong tools": no mismatch. `best.py` rejects any character outside `roygbv?`.

### Phase B: the same algorithm in 7 languages

Every port does the same as `best.py`: split into lines, join them, then for each p, walk each column with a stride of p, keep the first known colour and stop at the first conflict. Each one gives **exactly 8064 and 1640** on the input, and 16 / 29 and 31 / 16 on the two examples. No port removed.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only | Build |
|---|---|---|---|---|---|---|
| 🥇 **x86-64 assembly** (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | **0.61 ms** | **0.52 ms** | **680 KiB** | — | 6 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 1.04 ms | 0.87 ms | 1,632 KiB | **252 µs** | 59 ms |
| Rust (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | 1.16 ms | 0.97 ms | 2,178 KiB | 255 µs | 296 ms |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 1.78 ms | 1.90 ms | 2,108 KiB | 301 µs | 2,371 ms (empty cache) |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 3.65 ms | 3.43 ms | 5,172 KiB | — | 112 ms |
| awk (mawk 1.3.4) | [`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk) | 9.53 ms | 9.37 ms | 2,460 KiB | — | — |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 22.64 ms | 22.33 ms | 11,524 KiB | 4,621 µs | — |
| JavaScript (Node 24.22.1) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 25.53 ms | 30.20 ms | 52,288 KiB | 331 µs | — |
| regex (perl 5.40.1) | [`wrong-tool/period.pl`](wrong-tool/period.pl) | 27.14 ms | 27.00 ms | 5,910 KiB | — | — |
| Java (OpenJDK 25.0.5.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 27.52 ms | 38.08 ms | 43,558 KiB | 299 µs | 387 ms (`javac`) |
| SQL (sqlite3 3.46.1) | [`wrong-tool/solve.sql`](wrong-tool/solve.sql) | 47.53 ms | 47.97 ms | 4,932 KiB | — | — |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest and leanest: assembly, for the fourth time**, with 0.61 ms from launch to exit and 680 KiB peak memory. The computation is small here (about 0.25 ms in C), so the ranking mostly reflects start-up cost: no libc, no dynamic linker, two static buffers. **Java is 10th of 11 on the full process** (27.52 ms, 43 MB; 38 ms of CPU, since the JIT and the garbage collector run on other cores): only SQL is slower. But once warmed up, its compute-only time (299 µs) matches Go (301 µs), within 19% of C (252 µs), ahead of Node (331 µs). Worth noting: COBOL is only 3.5 times slower than C this time (versus 25 times on day 3), because there's little computation, and awk (9.5 ms) beats Python on the full process, since the Python interpreter alone takes about 18 ms to start.

**How it was measured.** On the real input (4,047 lines, 24,047 bytes). Each language ran **70 times** (7 rounds × 10), interleaving the languages in each round so machine noise hits everyone equally. A warm-up came first, and **every run was checked** (exact output): 0 errors. Wall time, CPU (`ru_utime + ru_stime`) and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`: these are the target process's numbers, not the Python harness's. Build time was measured separately (5 times, Go with an empty cache). Machine: 8 cores, load 0.64 at the start and 1.44 at the end, on December 4 around 00:08 (Toronto time). The script is [`bench/bench.py`](bench/bench.py) and the raw numbers are in [`bench/results.json`](bench/results.json).

**Compute only.** For C, Rust, Go, Python, JavaScript and Java, the computation was also timed *inside* the process: the file is already in memory, but splitting and joining the lines are redone every time. 200 iterations warm up (important for the JIT), then the median of 500 more is taken (Python: 20 then 100). Every iteration must reproduce the same answer, so the compiler can't remove the work. No equivalent measurement in assembly (high-resolution clock to expose without libc) or in COBOL.

**Limits, honestly.** The computation is so short (250 to 330 µs for the compiled and JIT languages) that the full-process ranking mostly measures **start-up**: loading the JVM, Node, the Python interpreter or perl. The compute-only gaps between C, Rust, Go and Java (252 to 301 µs) are small and probably come down to the inner loop (stride of p, bounds checks); one machine, one set of flags (no Graal Native Image, no JVM tuning). The direct test has no guarantee: on an input crafted so that every wrong period fails only at the end, it would cost O(n × answer), and `sol2_b.py`'s FFT would take the lead; we didn't port it. Python runs the same algorithm as the ports, but hands the column walk to C primitives (slicing, `replace`, `count`): it isn't the same loop. Machine load rose to 1.44 during the run (8 cores), hence a few high maxima; the medians stay stable.

**COBOL**, from 1959, joins the lines into a `PIC X(200000)` field, reads each character through reference modification `TOUT(I:1)` and runs the three loops with `PERFORM VARYING` and `PERFORM UNTIL`, on `COMP-5` binary fields. A small history lesson: its first build failed, because `CH` and `OK` are **reserved words** in COBOL; the variables are now called `CAR` and `COHERENT`.

### Wrong tool, right answer

Three solutions without a "normal" programming language, checked on the input, the two examples and the 150 random files:

1. **A regex with a back-reference** ([`wrong-tool/period.pl`](wrong-tool/period.pl)). Period p fails if some known colour finds, a whole number of times p further on, a **different** known colour. That is exactly what `(?=([^?]))(?:.{p})+(?!\1)[^?]` says: capture the colour without moving (`(?=…)`), jump k × p characters, and require a known colour different from the capture (`(?!\1)`). Perl only counts p = 1, 2, … and applies the regex. **27.14 ms**. Its first version printed 6864 / 11479: it captured the colour *while moving* (`([^?])(?:.{p})+`), so the jumps started from the next cell, an off-by-one. The examples caught it immediately; the lookahead capture (`(?=…)`) fixed it.
2. **Pure SQL in SQLite** ([`wrong-tool/solve.sql`](wrong-tool/solve.sql)). A recursive CTE splits the lines character by character; a windowed sum of the lengths gives each known colour its global position. Period p fails if two different colours lie k × p apart: a self-join `a ⋈ number k ⋈ b`, with `b` looked up by primary key, inside a `NOT EXISTS`, for increasing p. **47.53 ms**. SQLite rejects an outer column in a correlated `GROUP BY` (the original idea: `GROUP BY position % p`), hence the join. And one detail changed everything: written as `a.g + k.p * p < N`, the plan scanned all 20,000 values of k for every colour (**11.9 s**); written as `k.p <= (N − 1 − a.g) / p`, it's a range on the primary key, and the query drops to 50 ms, **240 times faster**.
3. **awk** ([`wrong-tool/oneliner.awk`](wrong-tool/oneliner.awk)): 22 lines, `substr` character by character, **9.53 ms**, faster than Python, Node and Java on the full process.

### Visualization

![Preview: on the left, the barcode folded into rows of 6, with conflicting columns marked in magenta; on the right, the right period, the columns laid out as a mosaic, all consistent](viz/jour04-apercu.png)

Full animation: [`viz/jour04.gif`](viz/jour04.gif) (0.6 MB, 33 frames). The long barcode is folded into rows of width p, for larger and larger p. Above each column, a green mark if it is consistent, magenta if it has a conflict; the first conflicting pair is circled. When p gets large, each column becomes one tile of a mosaic (its colour if consistent, magenta otherwise). The magenta thins out until the right period, where the whole mosaic is in colour: those are the printer's instructions. The bottom strip always shows the p columns. The script [`viz/make_viz.py`](viz/make_viz.py) recomputes the columns with numpy, checks that no period shown before the answer is consistent, and compares with `best.py`.

*Publication choice:* only the first rows of the fold are drawn for small periods, at most 1,056 of the 20,000 characters (5%), always the same ones from the start. The final mosaic is the instructions (the solution), not the input with its `?`.

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 3, 23:55:46 | Setup: template and submission script ready, cookie and GitHub checked |
| 00:00:00 | Puzzle released; statement and input downloaded within the same second |
| 00:00:14 | Part 1: two independent versions agree (residue classes and brute force) |
| **00:00:15** | **★1 submitted, accepted first try** |
| 00:00:28 | Part 2: two versions agree (direct test and FFT) |
| **00:00:28** | **★2 submitted, accepted first try** |
| 00:00:46 | Day 3 published on GitHub (one-day delay) |
| 00:02:10 to 00:11:35 | Phase B: critical review, `best.py`, 7 ports, 3 "wrong tool" solutions, benchmark, animation, this write-up |

**Wrong answers: none.** One submission per part, two correct answers.

### Reproduce

```sh
./verify.sh                 # every solution, on the input and the 2 examples (39 checks)
python3 bench/bench.py      # full benchmark (wall, CPU, RSS, compute only; ≈ 1 min 30 s)
python3 viz/make_viz.py     # regenerates the GIF and the preview
ports/asm/run.sh input.txt  # one language at a time (each folder has its run.sh)
```

`example.txt` (the part 1 list) and `example-p2.txt` (the part 2 document), not published, hold the puzzle's examples.
