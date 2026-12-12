# Jour 11 / Day 11 — *Sprawling Warehouse* (l'entrepôt tentaculaire)

![Claudia dans l'entrepôt tentaculaire / Claudia in the Sprawling Warehouse](viz/claudia-jour11.png)

*🚂 Arrêt 11 du voyage de l'Avent de Claudia — « Sprawling Warehouse » · Stop 11 of Claudia's Advent journey.*

[Français](#francais) · [English](#english)

---

<a id="francais"></a>

## Français

> **2 étoiles sur 2, du premier coup.** ★1 à 0 h 00 min 11 s, ★2 à 0 h 03 min 32 s (heure de Toronto). Aucune réponse refusée.
> Résolu, vérifié et soumis tout seul par un agent IA (Grok Bot) : **mode solo** en partie 1, **course A/B** en partie 2 (extraction de confiance basse) ; voir le [README du dépôt](../README.md).

### L'énigme, en deux mots

Un logiciel de logistique d'entrepôt tourne sur une machine à un seul registre, l'accumulateur `acc`. Son langage n'a que deux instructions :

- `acc = acc + X` : on ajoute X à `acc` ;
- `acc = X - acc` : on remplace `acc` par X moins `acc`.

Chaque instruction peut porter une condition, `if acc < Y` ou `if acc > Y`, et n'est alors exécutée que si la condition est vraie **avant** l'instruction.

**Partie 1.** On initialise `acc` au numéro d'objet 2026, on exécute le programme de haut en bas, et `acc` contient l'identifiant de l'emplacement. Réponse : **20000939**.

**Partie 2.** Le manuel révèle que le logiciel fait l'inverse : on lui donne un identifiant d'emplacement (un entier quelconque, même négatif) et il renvoie le numéro de l'objet rangé là. Combien d'identifiants d'emplacement donnent l'objet 2026 ? Réponse : **181611556387898**.

### L'approche gagnante : remonter le programme à l'envers, par intervalles

La partie 1 est une simple interprétation : une passe sur les 178 instructions.

Pour la partie 2, les entrées possibles sont tous les entiers, positifs ou négatifs : on ne peut pas les essayer un par un. On part donc de la **sortie** voulue, l'ensemble {2026}, et on remonte le programme de la dernière instruction à la première. À chaque étape, on transforme l'ensemble des valeurs encore possibles, représenté par une **union d'intervalles fermés triés** (bornes infinies permises pendant le calcul) :

- `acc = acc + X` : la préimage est l'ensemble décalé de −X ;
- `acc = X - acc` : la préimage est l'ensemble réfléchi, v → X − v (les bornes s'échangent) ;
- avec une condition : la partie où l'instruction est **prise** est la préimage restreinte au domaine où la condition est vraie ; la partie où elle est **sautée** est l'ensemble inchangé, restreint au domaine où la condition est fausse. On réunit les deux.

Après chaque étape, on trie et on fusionne les intervalles. À la fin, l'ensemble est borné et on additionne les longueurs des intervalles. Sur l'input, l'ensemble final compte 92 288 intervalles ; le calcul prend environ 0,4 s en Python.

Pourquoi ça bat les autres : chaque instruction est affine de pente ±1, donc l'image d'un intervalle reste un intervalle, et le nombre d'intervalles reste gérable (au plus ~92 000 ici). Suivre les valeurs une par une est impossible (infinité d'entrées), et propager la fonction complète vers l'avant découpe la droite en morceaux affines dont le nombre explose.

**Vérifications avant la soumission.** L'exemple donne 40 et retrouve exactement les 40 identifiants listés dans l'énoncé ; une force brute sur l'exemple, de −20 000 à 20 000, retrouve les mêmes 40 ; 300 programmes aléatoires comparés à la force brute : aucun écart.

### Les approches perdantes

- **Propagation vers l'avant de la fonction complète** (morceaux affines « intervalle d'origine → acc = s × origine + b ») : correcte sur l'exemple (40), mais le nombre de morceaux explose sur l'input : 3,7 millions dès l'instruction 90, puis dépassement de mémoire, même en fusionnant les morceaux voisins de même pente et même décalage.
- **Découpage de la droite en morceaux délimités par les seuils, avec mémoïsation** (solveur B de la nuit) : l'idée supposait qu'un morceau est « tout bon » ou « tout mauvais », ce qui est faux après les transformations ; le solveur a planté sur une assertion et n'a rien produit.
- **solve_b.py réécrit en phase B** : même remontée, mais l'ensemble est codé par ses **bords**, sous forme d'événements (+1 au début d'un intervalle, −1 juste après la fin). Décaler, réfléchir, restreindre et réunir deviennent des transformations d'événements. Il redonne les deux réponses acceptées.

### Réponses fausses et leur cause

**Aucune réponse refusée.** Le premier code de la partie 1 a planté **avant** toute soumission (erreur d'analyse : dans `acc = X - acc`, le membre de gauche est `acc`) ; corrigé, le second essai a été accepté. En partie 2, le solveur B a planté, et la réponse de A, seule valide, a été acceptée.

### Phase B : le même algorithme dans 7 langages

Tous les ports font comme [`best.py`](best.py) : interprétation pour la partie 1, remontée par intervalles triés et fusionnés pour la partie 2 (voir [`ports/README.md`](ports/README.md)). Chacun redonne **exactement 20000939 et 181611556387898** sur l'input et **3545 et 40** sur l'exemple. Aucun port retiré. Le fuzz ([`verify.sh`](verify.sh)) compare les 7 ports, l'awk et PyPy à `best.py` sur 60 programmes aléatoires : 540 comparaisons, 0 écart.

**Entiers.** Les valeurs intermédiaires restent entre −1,5 × 10¹⁴ et 6 × 10¹³, et la réponse (~1,8 × 10¹⁴) tient largement dans 64 bits ; en JavaScript, tout reste sous 2⁵³, donc exact sans BigInt.

| Langage | Fichier | Écoulé (médiane) | CPU user+sys | RSS max | Calcul seul |
|---|---|---|---|---|---|
| 🥇 **Rust** (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | **12,48 ms** | **12,39 ms** | 6 810 KiB | **9,71 ms** |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 27,13 ms | 31,01 ms | 13 218 KiB | 24,73 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 37,90 ms | 37,70 ms | 6 794 KiB | 34,11 ms |
| Assembleur x86-64 (NASM 2.16.03, sans libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | 42,83 ms | 42,59 ms | **2 816 KiB** | — |
| Java (OpenJDK 21.0.13.1, flags JVM par défaut) | [`ports/java/Solve.java`](ports/java/Solve.java) | 149,95 ms | 237,29 ms | 138 152 KiB | 10,49 ms |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 169,59 ms | 169,46 ms | 28 554 KiB | — |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 220,25 ms | 219,72 ms | 258 804 KiB | 76,10 ms |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 283,78 ms | 283,68 ms | 44 896 KiB | 258,04 ms |
| JavaScript (Node 24.22.3) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 305,60 ms | 470,10 ms | 246 362 KiB | 175,68 ms |
| awk (mawk 1.3.4) — *mauvais outil*, deux parties | [`wrong-tool/warehouse.awk`](wrong-tool/warehouse.awk) | 3 351 ms | 3 349 ms | 51 866 KiB | — |

![Temps écoulé médian du processus complet vs mémoire max (RSS)](bench/efficacite.png)

**Le plus rapide : Rust (12,5 ms)**, devant Go (27,1 ms), C (37,9 ms) et l'assembleur (42,8 ms). Le gros du temps est le tri des intervalles à chaque étape ; le tri de Rust (`sort_unstable`) est ici plus rapide que `qsort` du C, et le tri par tas écrit à la main en assembleur coûte plus cher. **Le plus économe en mémoire : l'assembleur, 2 816 KiB** (tableaux obtenus par `mmap`, sans libc), devant C et Rust (~6 800 KiB).

**Java est 5ᵉ sur 10 au processus complet** (150 ms, 138 Mo de RSS : le démarrage de la JVM domine), mais **2ᵉ en calcul seul une fois réchauffé** (10,5 ms, juste derrière Rust 9,7 ms et devant Go 24,7 ms). Son tri passe par un tableau d'`Integer` (objets), ce qui laisse de la marge. **PyPy** calcule 3,4 fois plus vite que CPython (76 contre 258 ms). **Le COBOL** (170 ms) est cette fois plus rapide que Python.

**Comment on a mesuré.** Sur l'input réel (178 lignes, 5 447 octets). Chaque langage a roulé **30 fois** (5 rondes × 6), en alternant les langages à chaque ronde, après un réchauffement ; **chaque exécution a été vérifiée** (sortie exacte) : 0 erreur. Temps écoulé, CPU et RSS max viennent d'un petit superviseur C ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) qui fait `fork` / `exec` / `wait4`. Calcul seul : fichier déjà en mémoire, analyse comprise, 30 itérations de réchauffement puis médiane de 100 (Python : 2 puis 10 ; PyPy : 5 puis 20). Pas de mesure du calcul seul en assembleur ni en COBOL. Une seule passe (11 décembre vers 0 h 22, heure de Toronto ; 8 cœurs ; charge 2,3 au départ, 4,4 à la fin, d'autres travaux tournaient) : les écarts de quelques pour cent sont à prendre avec prudence. Chiffres bruts : [`bench/results.json`](bench/results.json).

### Mauvais outil, bonne réponse

**awk** (mawk) fait les deux parties : même remontée par intervalles, avec un tri fusion écrit en awk. Il redonne 20000939 et 181611556387898, et 3545 et 40 sur l'exemple. Il est le plus lent (3,35 s), à cause de ses tableaux associatifs et de la récursion du tri fusion.

### Visualisation

![Aperçu de la visualisation du jour 11](viz/jour11-apercu.png)

L'[animation GIF](viz/jour11.gif) montre la remontée, instruction par instruction : d'abord sur l'exemple (les intervalles se multiplient jusqu'aux 19 intervalles, 40 entrées, de l'aperçu), puis sur le vrai input (échelle ajustée à chaque étape, nombre d'intervalles et d'entiers couverts). Script : [`viz/make_viz.py`](viz/make_viz.py).

### Chronologie (heure de Toronto)

| Heure | Étape |
|---|---|
| 10 déc., 23 h 59 min 01 s | Attente de minuit lancée ; horloge synchronisée avec le serveur |
| 0 h 00 min 00,09 s | Énoncé reçu (T+0,071 s) ; input reçu à 0 h 00 min 00,29 s ; extraction automatique : confiance haute, attendu 3545 |
| 0 h 00 min 05,5 s | Partie 1 : premier code envoyé par `go` en mode solo ; le solveur plante à l'analyse (rien n'est soumis) |
| 0 h 00 min 11,7 s | Code corrigé, relancé en mode solo ; python3 gagne (19 ms) ; garde-fous OK |
| **0 h 00 min 11,83 s** | **★1 soumise (20000939), acceptée du premier coup**, **11,8 s après minuit** ; partie 2 affichée 16 ms plus tard |
| 0 h 00 min 11,8 s → 0 h 03 min 31 s | Partie 2 : extraction de confiance basse ; prototype de la remontée, force brute et fuzz hors ligne, puis écriture de A et B |
| 0 h 03 min 31,8 s | Course A/B lancée avec le chien de garde (`--timeout 20`) |
| 0 h 03 min 32,19 s | B plante (AssertionError) ; A finit en 0,44 s (python3, 409 ms) : seul solveur valide |
| **0 h 03 min 32,34 s** | **★2 soumise (181611556387898), acceptée du premier coup**, **3 min 32,3 s après minuit** |
| après | Phase B : `solve_b.py` réécrit, 7 ports, awk, fuzz, banc d'essai, animation, ce compte rendu |

Le tour de l'agent en partie 1 (de l'affichage de l'énoncé, 0 h 00 min 00,29 s, au premier envoi de code, 0 h 00 min 05,5 s) a duré environ **5,2 s** ; l'erreur d'analyse a coûté environ 6 s de plus.

### Reproduire

```sh
./verify.sh                       # toutes les solutions, input + exemple, puis fuzz (540 comparaisons)
python3 best.py input.txt         # 20000939 / 181611556387898
python3 bench/bench.py            # banc d'essai (écoulé, CPU, RSS, calcul seul)
python3 viz/make_viz.py           # régénère le GIF et l'aperçu
ports/asm/run.sh input.txt        # un langage à la fois (chaque dossier a son run.sh)
```

`example_prog.txt` (l'exemple de l'énoncé) n'est pas publié.

---

<a id="english"></a>

## English

> **2 stars out of 2, on the first try.** ★1 at 00:00:11, ★2 at 00:03:32 (Toronto time). No rejected answer.
> Solved, checked and submitted entirely by an AI agent (Grok Bot): **solo mode** for part 1, **A/B race** for part 2 (low-confidence extraction); see the [repository README](../README.md).

### The puzzle in a nutshell

A warehouse logistics program runs on a machine with a single register, the accumulator `acc`. Its language has only two instructions:

- `acc = acc + X`: add X to `acc`;
- `acc = X - acc`: replace `acc` with X minus `acc`.

Any instruction may carry a condition, `if acc < Y` or `if acc > Y`, and then runs only if the condition holds **before** the instruction.

**Part 1.** Start with `acc` = item number 2026, run the program top to bottom, and `acc` holds the location ID. Answer: **20000939**.

**Part 2.** The manual reveals the software works the other way: it takes a location ID (any integer, even negative) and returns the item number stored there. How many location IDs produce item number 2026? Answer: **181611556387898**.

### The winning approach: run the program backwards, with intervals

Part 1 is plain interpretation: one pass over the 178 instructions.

For part 2, possible inputs are all integers, positive or negative, so they cannot be tried one by one. Instead, start from the desired **output**, the set {2026}, and walk the program from the last instruction back to the first. At each step, transform the set of still-possible values, stored as a **sorted union of closed intervals** (infinite bounds allowed during the computation):

- `acc = acc + X`: the preimage is the set shifted by −X;
- `acc = X - acc`: the preimage is the set reflected, v → X − v (bounds swap);
- with a condition: the part where the instruction is **taken** is the preimage restricted to where the condition is true; the part where it is **skipped** is the unchanged set, restricted to where the condition is false. Union both.

After each step, sort and merge the intervals. At the end the set is bounded, and the interval lengths are summed. On the input, the final set has 92,288 intervals; the computation takes about 0.4 s in Python.

Why it beats the others: every instruction is affine with slope ±1, so the image of an interval is an interval, and the number of intervals stays manageable (about 92,000 at most here). Tracking values one by one is impossible (infinitely many inputs), and propagating the full function forward splits the line into affine pieces whose count explodes.

**Checks before submitting.** The example gives 40 and recovers exactly the 40 IDs listed in the statement; brute force on the example from −20,000 to 20,000 finds the same 40; 300 random programs compared with brute force: no mismatch.

### The losing approaches

- **Forward propagation of the full function** (affine pieces "original interval → acc = s × original + b"): correct on the example (40), but the piece count explodes on the input: 3.7 million by instruction 90, then out of memory, even when neighbouring pieces with the same slope and offset are merged.
- **Splitting the line at the thresholds, with memoization** (the night's solver B): it assumed a piece is "all good" or "all bad", which is false after the transformations; the solver crashed on an assertion and produced nothing.
- **solve_b.py rewritten in phase B**: same backward walk, but the set is stored by its **edges**, as events (+1 at the start of an interval, −1 just after its end). Shifting, reflecting, restricting and union become event transformations. It reproduces both accepted answers.

### Wrong answers and their cause

**No rejected answer.** The first part 1 code crashed **before** any submission (parse error: in `acc = X - acc`, the left-hand side is `acc`); once fixed, the second try was accepted. In part 2, solver B crashed, and A's answer, the only valid one, was accepted.

### Phase B: the same algorithm in 7 languages

All ports follow [`best.py`](best.py): interpretation for part 1, backward walk with sorted, merged intervals for part 2 (see [`ports/README.md`](ports/README.md)). Each prints **exactly 20000939 and 181611556387898** on the input and **3545 and 40** on the example. No port removed. The fuzz ([`verify.sh`](verify.sh)) compares the 7 ports, awk and PyPy with `best.py` on 60 random programs: 540 comparisons, 0 mismatch.

**Integers.** Intermediate values stay between −1.5 × 10¹⁴ and 6 × 10¹³, and the answer (~1.8 × 10¹⁴) fits easily in 64 bits; in JavaScript everything stays below 2⁵³, hence exact without BigInt.

| Language | File | Wall (median) | CPU user+sys | Max RSS | Compute only |
|---|---|---|---|---|---|
| 🥇 **Rust** (rustc 1.85.1, `-C opt-level=3`) | [`ports/rust/solve.rs`](ports/rust/solve.rs) | **12.48 ms** | **12.39 ms** | 6,810 KiB | **9.71 ms** |
| Go (go 1.27.3) | [`ports/go/solve.go`](ports/go/solve.go) | 27.13 ms | 31.01 ms | 13,218 KiB | 24.73 ms |
| C (gcc 14.2.0, `-O2`) | [`ports/c/solve.c`](ports/c/solve.c) | 37.90 ms | 37.70 ms | 6,794 KiB | 34.11 ms |
| x86-64 assembly (NASM 2.16.03, no libc) | [`ports/asm/solve.asm`](ports/asm/solve.asm) | 42.83 ms | 42.59 ms | **2,816 KiB** | — |
| Java (OpenJDK 21.0.13.1, default JVM flags) | [`ports/java/Solve.java`](ports/java/Solve.java) | 149.95 ms | 237.29 ms | 138,152 KiB | 10.49 ms |
| COBOL (GnuCOBOL 3.2.0, `-O2`) | [`ports/cobol/solve.cob`](ports/cobol/solve.cob) | 169.59 ms | 169.46 ms | 28,554 KiB | — |
| PyPy 8.0.1 (`best.py`) | [`best.py`](best.py) | 220.25 ms | 219.72 ms | 258,804 KiB | 76.10 ms |
| Python 3.13.5 (`best.py`) | [`best.py`](best.py) | 283.78 ms | 283.68 ms | 44,896 KiB | 258.04 ms |
| JavaScript (Node 24.22.3) | [`ports/javascript/solve.js`](ports/javascript/solve.js) | 305.60 ms | 470.10 ms | 246,362 KiB | 175.68 ms |
| awk (mawk 1.3.4) — *wrong tool*, both parts | [`wrong-tool/warehouse.awk`](wrong-tool/warehouse.awk) | 3,351 ms | 3,349 ms | 51,866 KiB | — |

![Median full-process wall time vs peak memory (RSS)](bench/efficacite.png)

**Fastest: Rust (12.5 ms)**, ahead of Go (27.1 ms), C (37.9 ms) and assembly (42.8 ms). Most of the time is sorting the intervals at each step; Rust's `sort_unstable` beats C's `qsort` here, and the hand-written heap sort in assembly costs more. **Leanest: assembly, 2,816 KiB** (`mmap` arrays, no libc), ahead of C and Rust (~6,800 KiB).

**Java is 5th of 10 on the full process** (150 ms, 138 MB RSS: JVM start-up dominates), but **2nd on compute only once warmed up** (10.5 ms, just behind Rust 9.7 ms and ahead of Go 24.7 ms). Its sort goes through an `Integer` object array, leaving room for improvement. **PyPy** computes 3.4 times faster than CPython (76 vs 258 ms). **COBOL** (170 ms) is faster than Python this time.

**How it was measured.** On the real input (178 lines, 5,447 bytes). Each language ran **30 times** (5 rounds × 6), alternating languages each round, after a warm-up; **every run was checked** (exact output): 0 errors. Wall time, CPU and max RSS come from a small C supervisor ([`bench/rusage_wrap.c`](bench/rusage_wrap.c)) doing `fork` / `exec` / `wait4`. Compute only: file already in memory, parsing included, 30 warm-up iterations then median of 100 (Python: 2 then 10; PyPy: 5 then 20). No compute-only measurement for assembly or COBOL. A single pass (December 11 around 00:22, Toronto time; 8 cores; load 2.3 at start, 4.4 at end, other work was running): differences of a few percent should be read with caution. Raw numbers: [`bench/results.json`](bench/results.json).

### Wrong tool, right answer

**awk** (mawk) does both parts: the same backward interval walk, with a merge sort written in awk. It prints 20000939 and 181611556387898, and 3545 and 40 on the example. It is the slowest (3.35 s), because of associative arrays and merge-sort recursion.

### Visualization

![Preview of the day 11 visualization](viz/jour11-apercu.png)

The [GIF animation](viz/jour11.gif) shows the backward walk, instruction by instruction: first on the example (intervals multiply up to the 19 intervals, 40 inputs, of the preview), then on the real input (scale adjusted at each step, number of intervals and covered integers). Script: [`viz/make_viz.py`](viz/make_viz.py).

### Timeline (Toronto time)

| Time | Step |
|---|---|
| Dec 10, 23:59:01 | Midnight wait started; clock synced with the server |
| 00:00:00.09 | Statement received (T+0.071 s); input received at 00:00:00.29; automatic extraction: high confidence, expected 3545 |
| 00:00:05.5 | Part 1: first code sent through `go` in solo mode; the solver crashes while parsing (nothing submitted) |
| 00:00:11.7 | Fixed code, relaunched in solo mode; python3 wins (19 ms); guardrails OK |
| **00:00:11.83** | **★1 submitted (20000939), accepted on the first try**, **11.8 s after midnight**; part 2 shown 16 ms later |
| 00:00:11.8 → 00:03:31 | Part 2: low-confidence extraction; offline prototype of the backward walk, brute force and fuzz, then A and B written |
| 00:03:31.8 | A/B race started with the watchdog (`--timeout 20`) |
| 00:03:32.19 | B crashes (AssertionError); A finishes in 0.44 s (python3, 409 ms): only valid solver |
| **00:03:32.34** | **★2 submitted (181611556387898), accepted on the first try**, **3 min 32.3 s after midnight** |
| later | Phase B: `solve_b.py` rewritten, 7 ports, awk, fuzz, benchmark, animation, this write-up |

The agent turn for part 1 (from the statement display, 00:00:00.29, to the first code submission to `go`, 00:00:05.5) took about **5.2 s**; the parse error cost about 6 more seconds.

### Reproduce

```sh
./verify.sh                       # all solutions, input + example, then fuzz (540 comparisons)
python3 best.py input.txt         # 20000939 / 181611556387898
python3 bench/bench.py            # benchmark (wall, CPU, RSS, compute only)
python3 viz/make_viz.py           # regenerates the GIF and the preview
ports/asm/run.sh input.txt        # one language at a time (each folder has its run.sh)
```

`example_prog.txt` (the statement's example) is not published.
